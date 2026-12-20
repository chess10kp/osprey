# Osprey

A retained, semantic terminal UI framework for Jac.

The live UI is an OSP graph: semantic regions are nodes, and containment,
focus, data feeds, ownership and layers are typed edges. Geometry, cell
buffers, damage and cursor state live in process-local side tables. Osprey
ships a constraint layout solver, a damage-tracked renderer, process and
in-memory terminal hosts, an input normalizer, markdown projection, and an
editor and transcript stack.

## Layout

| Path | Role |
|------|------|
| `ui/` | The framework: model, mutation, bindings, events, terminals, renderer, editor, transcript, layout, markup, focus, gates, widgets |
| `constraints/` | The constraint layout solver |
| `cordis/` | Composition core: revertible effects and reactive coeffects |
| `core/` | Edit and diff kernel |
| `gallery.jac`, `counter.jac`, `todo.jac`, `stopwatch.jac`, `bars.jac`, `kit.jac`, `impl/` | The example apps, their shared shell (`kit`) and the launcher |

## Using Osprey

Osprey is a NeoJac library (`kind = "library"`). Declare it in your project's `jac.toml` and import its modules by name:

```toml
[packages]
osprey = { git = "git@github.com:chess10kp/osprey.git", rev = "main" }
```

```jac
import from osprey.ui.terminal { ProcessTerminal }
```

A library can't declare apps, so the example apps live in [`examples/`](examples/), a project of their own:

```bash
cd examples && neojac build           # dist/gallery-linux-x86_64
./dist/gallery-linux-x86_64 todo      # or: counter, stopwatch, bars
```

Tests run with `neojac test` at the repo root using `archwire.with-tests.jac.txt` as the archwire (copy it over `archwire.jac`); the test-only wires don't build as an app. See [docs/NEOJAC-PORT.md](docs/NEOJAC-PORT.md) for the port notes, benchmark numbers and known gaps.

## Acknowledgements

- [Pi](https://pi.dev), whose TUI inspired this one.
