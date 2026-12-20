"""Shared shell for the example apps: open a terminal screen, draw header/body/status lines, read keys."""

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
