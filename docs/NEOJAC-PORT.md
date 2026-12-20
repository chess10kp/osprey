# Osprey on NeoJac

Osprey's framework (`ui/`, `constraints/`, `cordis/`, `core/`) is now the copy jackal developed and ran natively under NeoJac,
moved here so jackal can depend on Osprey as a package. Seven jackal-only modules stayed in jackal (the demo shells,
`keybinding_probe`, `n1_acceptance`), because they import jackal's agent and TUI code. `archwire.jac` places the 56 modules
in 8 layers by dependency depth, and `neojac test` runs all 33 suites (320 tests) from the plain archwire.

The notes below are from the earlier, separate port and its benchmark. Its layout cache and solver tuning are not in
this tree.

# Osprey on NeoJac (0.6.16): port, layout cache and benchmark

A port of Osprey to NeoJac 0.6.16. It builds natively (`neojac build`) and `neojac check` is clean.
The port is the repo root on branch `neojac-root`; branch `neojac-port` keeps it under `neojac/`.

## What changed from the Jac 0.38 source
- Merged `solver_dual`, `solver_journal`, `solver_simplex` into `constraints/solver` (they formed an import cycle with `Solver`).
- `archwire.jac` rebuilt: 8 layers grouped by dependency depth (valid, not a semantic architecture), edge rules, `include` wires for names only tests use, one native space for the counter. Generated once by a script that is not kept in this tree (see branch `neojac-port`, `neojac/port-tools/`).
- One-line module docstrings on all 54 modules (model-written, unreviewed).
- `EffectContext.set` renamed `put` (`set` is a keyword); `edge` loop variables renamed; enum trailing commas; `-> tuple[..]`; lint fixes; `shell_submit` returns `list[Effect]`.
- `layout_quantize._floor` clamps the +-1e308 "no bound" sentinels (native int overflow).
- **Layout cache** (`ui/impl/layout.impl.jac`, `LayoutState.version/cache_key/cache_diags`): `compute_layout` reuses the last frame when the viewport, tree, specs, relations and per-line content widths are unchanged, re-wrapping text at cached widths.
- `counter.jac`: the benchmark app (same screen as neojac-tui's counter).

## Results (instabox VM, 5 interleaved trials, 300 k/j + 100 d each)
| | neojac-tui (OpenTUI) | Osprey (no cache) | Osprey (final) |
|---|---:|---:|---:|
| k/j median / p95 / p99 | 0.034 / 0.040 / 0.060 ms | 0.567 / 0.835 / 1.065 ms | 0.054 / 0.060 / 0.186 ms |
| d median / p95 | 0.040 / 0.049 ms | 0.569 / 0.9 ms | 0.065 / 0.070 ms |
| bytes per update (k/j; d) | 69; 617 | 31; 44 | 31; 44 |

Final is 1.6x OpenTUI on the k/j and d medians (p99 about 3x). The VM is noisy: one run had both
counters ~5x slower, so rerun when `uptime` shows idle and compare only within a run.

Where the time went: without the cache 0.47 of ~0.51 ms per frame was `compute_layout` (a constraint
solve per frame). Three changes got to the final numbers:
1. Layout cache (`ui/impl/layout.impl.jac`): reuse the last frame when the viewport, tree, specs,
   relations and (for content-sensitive nodes only) line widths are unchanged; re-wrap text at cached widths.
   A node is content-sensitive if a size axis is INTRINSIC, BOUNDED or weight-0 GROW, or an ancestor is.
2. `set_node_content` is a no-op when the lines are unchanged; the cache hit path refreshes only nodes
   whose content revision changed.
3. The counter updates and marks dirty only what changed (as the OpenTUI counter does), which also
   shrinks the diff to the changed rows.
Remaining per-frame cost (~0.05 ms): scope walk ~0.006, whole-buffer repaint ~0.015, diff ~0.005-0.015, write ~0.008.

## Solver tuning
Profiling `add_constraint` (cache off, ~10.5 us/add, ~31 adds per layout) found `_solver_substitute` cloning every row into the
rollback journal on each add. It now touches only rows containing the substituted symbol (same for the objective and the
artificial-variable cleanup), and `add_constraint` no longer normalizes the expression twice (`constraint_key_normalized`).
Uncached end-to-end latency went from ~0.58 to ~0.46 ms (about 20%). The rest of the per-add cost is spread over many small
operations (key string ~2.4 us, row creation ~1.1 us, solve_for/insert), with no single hotspot left. The cache is still needed.
`constraints/solver.test.jac` does not build in this port (its test wires form cycles), so the solver change is covered only
by the layout/layout_compile/layout_relations suites and the counter output.

## Tests (`neojac test`, with `archwire.with-tests.jac.txt` as the archwire)
240 passed, 23 of 30 modules; no assertion failures. Not built: `constraints/solver`, `constraints/roundtrip`
(test-only wires dropped, they would form cycles), `ui/screen` (needs a type annotation), `ui/persistence_probe`,
`ui/gates`, `ui/host`, `ui/markup` (not investigated). Test-only `include` wires crash the native build
(internal compiler error), so builds use `archwire.jac` and tests use the `.txt` variant.

## Caveats
- No test yet exercises cache invalidation directly (spec mutated in place, relation changes, content-sensitive nodes); add some before relying on the cache.
- The cache is a prototype: specs mutated in place elsewhere would not bump `version`; word-wrap is keyed on widths unless a line exceeds the viewport.
- Not checked against the Jac 0.38 dev compiler; this tree is NeoJac-only.
- `bench/` scripts have the VM's paths hard-coded (`/data/home/ospbench`), and `bench/` is excluded from the project in `jac.toml`.
