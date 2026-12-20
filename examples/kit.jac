"""Shared shell for the example apps: open a terminal screen, draw header/body/status lines, read keys."""

import from osprey.ui.input { InputNormalizer, coalesce_events }
import from osprey.ui.input_events { KeyEvent, TextEvent }
import from osprey.ui.layout_types { fill_axis, fixed_axis, grow_axis }
import from osprey.ui.layout_types_core { LayoutSpec }
import from osprey.ui.renderer { create_renderer, mark_layout_dirty, mark_semantic_dirty, render_frame, set_node_content, set_node_contract }
import from osprey.ui.terminal { ProcessTerminal, read_terminal_size }
import from osprey.ui.renderer_types { Renderer }
import from osprey.ui.runtime_core { UiSession, create_session, dispose_session }
import from osprey.ui.screen { ShellScreen, build_main_shell }

obj App {
    has renderer: Renderer,
        shell: ShellScreen,
        term: ProcessTerminal,
        session: UiSession;
}

def open_app(status: str, min_cols: int = 46, min_rows: int = 12) -> App;

def show(app: App, header: str, body: list[str]);

def read_keys(app: App, timeout_s: float) -> list[str];

def close_app(app: App);
