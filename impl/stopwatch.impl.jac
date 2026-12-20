impl run_stopwatch {
    app = open_app("space start/stop   l lap   r reset   q quit");
    elapsed: float = 0.0;
    last: float = time.monotonic();
    run: bool = False;
    laps: list[str] = [];
    running: bool = True;
    try {
        while running {
            now = time.monotonic();
            if run {
                elapsed += now - last;
            }
            last = now;
            mins = int(elapsed // 60);
            secs = elapsed - mins * 60;
            body: list[str] = [];
            for i in range(len(laps)) {
                body.append(f"Lap {i + 1}: {laps[i]}");
            }
            state = "running" if run else "stopped";
            show(app, f"{mins:02d}:{secs:05.2f}  ({state})", body[-8:]);
            for k in read_keys(app, 0.05) {
                if k == "q" {
                    running = False;
                } elif k == " " {
                    run = not run;
                } elif k == "l" and run {
                    laps.append(f"{mins:02d}:{secs:05.2f}");
                } elif k == "r" {
                    elapsed = 0.0;
                    laps = [];
                }
            }
        }
    } finally {
        close_app(app);
    }
}
