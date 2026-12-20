"""Emits layout constraints that size and position overlay nodes relative to their owner and the root."""

def _emit_overlay(
    result: CompileResult,
    owner: _Entry,
    root_edges: NodeEdges,
    natural_sizes: dict[str, Size],
    phase: str,
) -> bool;
