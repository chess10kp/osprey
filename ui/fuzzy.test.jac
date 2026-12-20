test "empty query matches everything at score zero" {
    m = fuzzy_match("", "anything");
    assert m is not None;
    assert m.score == 0;
    assert m.positions == [];
    assert fuzzy_rank("", ["b", "a"]) == [0, 1];
}

test "subsequence matching is case insensitive and reports positions" {
    m = fuzzy_match("mdl", "/model");
    assert m is not None;
    assert m.positions == [1, 3, 5], str(m.positions);
    m2 = fuzzy_match("MODEL", "/model");
    assert m2 is not None;
    assert m2.positions == [1, 2, 3, 4, 5], str(m2.positions);
}

test "non-subsequence text does not match" {
    assert fuzzy_match("xyz", "/model") is None;
    assert fuzzy_score("xyz", "/model") == -1;
    assert fuzzy_match("modelz", "/model") is None;
    assert fuzzy_rank("xyz", ["/model", "read"]) == [];
}

test "word starts outrank interior matches" {
    rows: list[str] = ["unrelated", "open model dialog", "/model", "muddle"];
    ranked = fuzzy_rank("model", rows);
    assert ranked[0] == 2, str(ranked);
    assert 0 not in ranked, str(ranked);
    assert 1 in ranked, str(ranked);
    assert 3 not in ranked, str(ranked);
}

test "consecutive characters beat scattered ones" {
    rows: list[str] = ["m-o-d-e-l", "model"];
    ranked = fuzzy_rank("model", rows);
    assert ranked[0] == 1, str(ranked);
    assert ranked[1] == 0, str(ranked);
}

test "ties keep row order and limit truncates" {
    rows: list[str] = ["ab", "ab", "ab", "zz"];
    assert fuzzy_rank("ab", rows) == [0, 1, 2], str(fuzzy_rank("ab", rows));
    assert fuzzy_rank("ab", rows, 2) == [0, 1];
}

test "fuzzy_filter returns labels in rank order" {
    rows: list[str] = ["beta", "alpha", "gamma"];
    assert fuzzy_filter("al", rows) == ["alpha"], str(fuzzy_filter("al", rows));
    assert fuzzy_filter("a", rows)[0] == "alpha", str(fuzzy_filter("a", rows));
    assert fuzzy_filter("mm", rows) == ["gamma"], str(fuzzy_filter("mm", rows));
}
