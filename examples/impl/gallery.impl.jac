impl main {
    which = sys.argv[1] if len(sys.argv) > 1 else "";
    if which == "counter" {
        run_counter();
    } elif which == "todo" {
        run_todo();
    } elif which == "stopwatch" {
        run_stopwatch();
    } elif which == "bars" {
        run_bars();
    } else {
        print("usage: gallery counter|todo|stopwatch|bars");
    }
}
