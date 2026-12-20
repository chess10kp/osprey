impl run_bars {
    app = open_app("+/- speed   p pause   r restart   q quit");
    names: list[str] = ["build", "test ", "lint ", "deploy"];
    rates: list[float] = [0.31, 0.17, 0.52, 0.09];
    vals: list[float] = [0.0, 0.0, 0.0, 0.0];
    speed: float = 1.0;
    paused: bool = False;
    last: float = time.monotonic();
    running: bool = True;
    try {
        while running {
            now = time.monotonic();
            dt = now - last;
            last = now;
            lines: list[str] = [];
            for i in range(len(names)) {
                if not paused {
                    vals[i] = min(1.0, vals[i] + rates[i] * speed * dt);
                }
                filled = int(vals[i] * 30);
                bar = "#" * filled + "." * (30 - filled);
                lines.append(f"{names[i]} [{bar}] {int(vals[i] * 100):3d}%");
            }
            tag = "paused" if paused else f"speed x{speed:.1f}";
            show(app, f"Progress  {tag}", lines);
            for k in read_keys(app, 0.05) {
                if k == "q" {
                    running = False;
                } elif k == "+" or k == "=" {
                    speed = min(8.0, speed * 2.0);
                } elif k == "-" {
                    speed = max(0.25, speed / 2.0);
                } elif k == "p" {
                    paused = not paused;
                } elif k == "r" {
                    vals = [0.0 for n in names];
                }
            }
        }
    } finally {
        close_app(app);
    }
}
