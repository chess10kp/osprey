"""Per-line paint styles: style attributes and markers the renderer applies to cells."""

obj LinePaint {
    has attrs: StyleAttrs | None = None,
        marker: int = 0,
        marker_attrs: StyleAttrs | None = None,
        body_attrs: StyleAttrs | None = None;
}

glob _LINE_PAINTS: dict[str, any] = {};

def set_line_paints(id_str: str, paints: list[LinePaint]);
def clear_line_paints(id_str: str);
def line_paints(id_str: str) -> list[LinePaint] | None;
def paint_at(paints: list[LinePaint], idx: int) -> LinePaint | None;
def paint_line_spans(paint: LinePaint, line: str) -> list[TextSpan];
