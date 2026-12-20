graph layers {
    kit;
    """The example apps."""
    layer apps { counter | todo | stopwatch | bars; }
    gallery;
}

graph import {
    """The kit feeds the apps."""
    edge Kit: kit --> apps;
    """The apps feed the gallery."""
    edge Apps: apps --> gallery;

    kit ++> todo | stopwatch | bars { close_app, open_app, read_keys, show }
    counter ++> gallery { run_counter }
    todo ++> gallery { run_todo }
    stopwatch ++> gallery { run_stopwatch }
    bars ++> gallery { run_bars }
}

graph spaces {
    space gallery: native { entry gallery; kit | counter | todo | stopwatch | bars; }
    app gallery { run gallery; }
}
