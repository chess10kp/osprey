"""Walks the OSP graph to find which UI node ids are reachable from a set of seed nodes."""

node OspAny {}

def ui_jids_reachable_from_nodes(seeds: list[any], ui_jids: set[str]) -> list[str];
