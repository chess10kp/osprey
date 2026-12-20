impl run_counter {
    (cols, rows) = read_terminal_size(46, 5);
    handle = create_session();
    session = handle.session;
    shell = build_main_shell(session);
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
    set_node_content(renderer, shell.status, ["k +1   j -1   r reset   d detail   q quit"]);
    set_node_content(renderer, shell.prompt, []);
    mark_semantic_dirty(renderer, shell.status);
    mark_semantic_dirty(renderer, shell.prompt);
    mark_layout_dirty(renderer, shell.screen);
    norm = InputNormalizer();
    count: int = 0;
    detail: bool = False;
    running: bool = True;
    dirty: bool = True;
    toggled: bool = False;
    term.start();
    try {
        while running {
            if dirty {
                set_node_content(renderer, shell.header, ["Count: " + str(count)]);
                mark_semantic_dirty(renderer, shell.header);
                if detail or toggled {
                    second: list[str] = [];
                    if detail {
                        second = ["Double: " + str(count * 2)];
                    }
                    set_node_content(renderer, shell.transcript, second);
                    mark_semantic_dirty(renderer, shell.transcript);
                    toggled = False;
                }
                render_frame(renderer, shell.screen, term);
                dirty = False;
            }
            raw = term.poll_input(0.5);
            if term.eof {
                running = False;
            }
            if raw {
                for event in coalesce_events(norm.feed(raw)) {
                    if isinstance(event, TextEvent) {
                        for ch in event.text {
                            if ch == "k" {
                                count += 1;
                                dirty = True;
                            } elif ch == "j" {
                                count -= 1;
                                dirty = True;
                            } elif ch == "r" {
                                count = 0;
                                dirty = True;
                            } elif ch == "d" {
                                detail = not detail;
                                toggled = True;
                                dirty = True;
                            } elif ch == "q" {
                                running = False;
                            }
                        }
                    } elif isinstance(event, KeyEvent) {
                        if event.key == "ctrl+c" {
                            running = False;
                        }
                    }
                }
            }
        }
    } finally {
        term.stop();
        dispose_session(session);
    }
}
