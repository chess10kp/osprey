impl _is_fuzzy_boundary(ch: str) -> bool {
    return FUZZY_BOUNDARIES.find(ch) >= 0;
}

impl _char_bonus(text: str, i: int) -> int {
    if i <= 0 {
        return 10;
    }
    prev = text[i - 1];
    if _is_fuzzy_boundary(prev) {
        return 8;
    }
    if prev.islower() and text[i].isupper() {
        return 6;
    }
    return 0;
}

impl _match_from(query: str, text: str, start: int) -> FuzzyMatch | None {
    q = query.lower();
    t = text.lower();
    n = len(t);
    i = start;
    score = 0;
    positions: list[int] = [];
    prev = -2;
    for qi in range(len(q)) {
        want = q[qi];
        found = -1;
        while i < n {
            if t[i] == want {
                found = i;
                break;
            }
            i += 1;
        }
        if found < 0 {
            return None;
        }
        score += 1;
        score += _char_bonus(text, found);
        if found == prev + 1 {
            score += 6;
        } elif prev >= 0 {
            gap = found - prev - 1;
            score -= min(gap, 8) * 2;
        }
        if qi == 0 and start > 0 {
            score -= min(start, 6);
        }
        positions.append(found);
        prev = found;
        i = found + 1;
    }
    if text[start:start + len(q)].lower() == q {
        score += 6;
    }
    return FuzzyMatch(score=score, positions=positions);
}

impl fuzzy_match(query: str, text: str) -> FuzzyMatch | None {
    if not query {
        return FuzzyMatch(score=0, positions=[]);
    }
    if len(query) > len(text) {
        return None;
    }
    t = text.lower();
    q0 = query[0].lower();
    best: FuzzyMatch | None = None;
    for start in range(len(t)) {
        if t[start] != q0 {
            continue;
        }
        cand = _match_from(query, text, start);
        if cand is None {
            continue;
        }
        if best is None or cand.score > best.score {
            best = cand;
        }
    }
    return best;
}

impl fuzzy_score(query: str, text: str) -> int {
    m = fuzzy_match(query, text);
    if m is None {
        return FUZZY_SCORE_NONE;
    }
    return m.score;
}

impl fuzzy_rank(query: str, rows: list[str], limit: int = 0) -> list[int] {
    scored: list[list[int]] = [];
    needle = query.strip();
    for i in range(len(rows)) {
        if not needle {
            scored.append([0, i]);
            continue;
        }
        s = fuzzy_score(needle, str(rows[i]));
        if s < 0 {
            continue;
        }
        scored.append([s, i]);
    }
    for i in range(1, len(scored)) {
        cur = scored[i];
        j = i - 1;
        while j >= 0
            and (scored[j][0] < cur[0] or (scored[j][0] == cur[0] and scored[j][1] > cur[1]))
        {
            scored[j + 1] = scored[j];
            j -= 1;
        }
        scored[j + 1] = cur;
    }
    out: list[int] = [];
    for pair in scored {
        if limit > 0 and len(out) >= limit {
            break;
        }
        out.append(pair[1]);
    }
    return out;
}

impl fuzzy_filter(query: str, rows: list[str], limit: int = 0) -> list[str] {
    out: list[str] = [];
    for idx in fuzzy_rank(query, rows, limit) {
        out.append(str(rows[idx]));
    }
    return out;
}
