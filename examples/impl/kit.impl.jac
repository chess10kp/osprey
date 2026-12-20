impl open_app(status: str, min_cols: int = 46, min_rows: int = 12) -> App {
    (cols, rows) = read_terminal_size(min_cols, min_rows);
    handle = create_session();
    shell = build_main_shell(handle.session);
    term = ProcessTerminal();
    term.columns = cols;
    term.rows = rows;
    renderer = create_renderer(cols, rows);
    set_node_contract(
        renderer, shell.screen, LayoutSpec(width=fill_axis(), height=fill_axis())
    );
    set_node_contract(
        renderer, shell.header, LayoutSpec(width=fill_axis(), height=fixed_axis(1))
    );
    set_node_contract(
        renderer, shell.transcript, LayoutSpec(width=fill_axis(), height=grow_axis(1.0))
    );
    set_node_contract(
        renderer, shell.status, LayoutSpec(width=fill_axis(), height=fixed_axis(1))
    );
    set_node_contract(
        renderer, shell.prompt, LayoutSpec(width=fill_axis(), height=fixed_axis(0))
    );
    set_node_content(renderer, shell.status, [status]);
    set_node_content(renderer, shell.prompt, []);
    mark_semantic_dirty(renderer, shell.status);
    mark_semantic_dirty(renderer, shell.prompt);
    mark_layout_dirty(renderer, shell.screen);
    term.start();
    return App(renderer=renderer, shell=shell, term=term, session=handle.session);
}

impl show(app: App, header: str, body: list[str]) {
    set_node_content(app.renderer, app.shell.header, [header]);
    mark_semantic_dirty(app.renderer, app.shell.header);
    set_node_content(app.renderer, app.shell.transcript, body);
    mark_semantic_dirty(app.renderer, app.shell.transcript);
    render_frame(app.renderer, app.shell.screen, app.term);
}

impl read_keys(app: App, timeout_s: float) -> list[str] {
    keys: list[str] = [];
    raw = app.term.poll_input(timeout_s);
    if app.term.eof {
        return ["q"];
    }
    if raw {
        norm = InputNormalizer();
        for event in coalesce_events(norm.feed(raw)) {
            if isinstance(event, TextEvent) {
                for ch in event.text {
                    keys.append(ch);
                }
            } elif isinstance(event, KeyEvent) {
                if event.key == "ctrl+c" {
                    keys.append("q");
                } else {
                    keys.append(event.key);
                }
            }
        }
    }
    return keys;
}

impl close_app(app: App) {
    app.term.stop();
    dispose_session(app.session);
}
