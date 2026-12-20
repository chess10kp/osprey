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
| `bench/` | Benchmark harness (paths are hard-coded to the VM it was run on) |

## Building

Osprey is written for [NeoJac](https://github.com/jaseci-labs) 0.6.x. The counter benchmark is the
smallest app:

```bash
neojac build          # builds dist/gallery-linux-x86_64
./dist/gallery-linux-x86_64 todo   # or: counter, stopwatch, bars
neojac check ui/demo_entry.jac
```

Tests run with `neojac test` using `archwire.with-tests.jac.txt` as the archwire (copy it over
`archwire.jac`); the test-only wires crash the native build, so builds use the plain archwire.
See [docs/NEOJAC-PORT.md](docs/NEOJAC-PORT.md) for the port notes, benchmark numbers and known gaps.

## Acknowledgements

- [Pi](https://pi.dev), whose TUI inspired this one.
