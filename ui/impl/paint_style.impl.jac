impl set_line_paints(id_str: str, paints: list[LinePaint]) {
    if not paints {
        _LINE_PAINTS.pop(id_str, None);
        return;
    }
    _LINE_PAINTS[id_str] = list(paints);
}

impl clear_line_paints(id_str: str) {
    _LINE_PAINTS.pop(id_str, None);
}

impl line_paints(id_str: str) -> list[LinePaint] | None {
    stored: any = _LINE_PAINTS.get(id_str);
    if isinstance(stored, list) {
        out: list[LinePaint] = [];
        for item in stored {
            out.append(item);
        }
        return out;
    }
    return None;
}

impl paint_at(paints: list[LinePaint], idx: int) -> LinePaint | None {
    if idx < 0 or idx >= len(paints) {
        return None;
    }
    return paints[idx];
}

impl paint_line_spans(paint: LinePaint, line: str) -> list[TextSpan] {
    if not line {
        return [];
    }
    spans: list[TextSpan] = [];
    marker = int(paint.marker);
    if marker > 0 and marker <= len(line) {
        spans.append(TextSpan(text=line[:marker], attrs=paint.marker_attrs));
        rest = line[marker:];
        if rest {
            body = paint.body_attrs if paint.body_attrs is not None else paint.attrs;
            spans.append(TextSpan(text=rest, attrs=body));
        }
        return spans;
    }
    spans.append(TextSpan(text=line, attrs=paint.attrs));
    return spans;
}
