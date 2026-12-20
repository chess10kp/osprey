impl run_todo {
    app = open_app("j/k move   space toggle   x clear done   q quit");
    items: list[str] = ["Write the layout cache", "Tune the solver", "Port Osprey to NeoJac", "Make example apps", "Ship it"];
    done: list[bool] = [False, False, True, False, False];
    cur: int = 0;
    running: bool = True;
    try {
        while running {
            lines: list[str] = [];
            for i in range(len(items)) {
                mark = "x" if done[i] else " ";
                pointer = ">" if i == cur else " ";
                lines.append(f"{pointer} [{mark}] {items[i]}");
            }
            n_done = sum([1 for d in done if d]);
            show(app, f"To-do  {n_done}/{len(items)} done", lines);
            for k in read_keys(app, 0.5) {
                if k == "q" {
                    running = False;
                } elif k == "j" and cur < len(items) - 1 {
                    cur += 1;
                } elif k == "k" and cur > 0 {
                    cur -= 1;
                } elif k == " " and len(items) > 0 {
                    done[cur] = not done[cur];
                } elif k == "x" {
                    keep = [i for i in range(len(items)) if not done[i]];
                    items = [items[i] for i in keep];
                    done = [False for i in keep];
                    cur = 0;
                }
            }
        }
    } finally {
        close_app(app);
    }
}
