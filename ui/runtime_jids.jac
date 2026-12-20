"""Finds the UI node ids reachable from the persistent root, for session persistence checks."""

def ui_persistent_root_seeds -> list[any];
def ui_jids_reachable_from_persistent_root(ui_jids: set[str]) -> list[str];
