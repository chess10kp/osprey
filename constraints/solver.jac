"""The incremental Cassowary-style constraint solver: manages variables, constraints, edits, and rollback."""

def _new_solver -> Solver;

obj Solver {
    has rows: dict[int, Row] = {},
        kinds: dict[int, SymbolKind] = {},
        var_symbols: dict[int, int] = {},
        cns: dict[str, Tag] = {},
        handle_keys: dict[int, str] = {},
        provenance: dict[int, str] = {},
        next_handle_id: int = 1,
        objective: CostRow = CostRow(),
        id_tick: int = 1,
        next_var_id: int = 1,
        history: list[StoredConstraint] = [],
        edits: dict[int, EditInfo] = {},
        infeasible_rows: list[int] = [],
        generation: int = 0;

    def new_variable -> Variable;
    def add_constraint(c_raw: Constraint, provenance: str = "") -> SolveResult;
    def has_constraint(handle: ConstraintHandle) -> bool;
    def provenance_of(handle: ConstraintHandle) -> str;
    def _replay_all(order: list[StoredConstraint]) -> Solver | None;
    def _adopt(bundle: Solver);
    def remove_constraint(handle: ConstraintHandle) -> SolveResult;
    def add_edit_variable(v: Variable, strength: StrengthTier) -> SolveResult;
    def remove_edit_variable(v: Variable) -> SolveResult;
    def has_edit_variable(v: Variable) -> bool;
    def suggest_value(v: Variable, value: float) -> SolveResult;
    def snapshot -> SolverSnapshot;
    def reset;
}

def solver_strength_for_key(s: Solver, key: str) -> StrengthTier;

def _solver_remove_core(
    s: Solver, tag: Tag, strength: StrengthTier, jnl: MutationJournal
) -> SolveResult;

def _solver_remove_constraint_effects(
    s: Solver, tag: Tag, strength: StrengthTier, jnl: MutationJournal,
);

def _solver_remove_marker_effects(
    s: Solver, marker: int, weight: LexWeight, jnl: MutationJournal,
);

def _solver_get_marker_leaving_row(s: Solver, marker: int) -> int;

def _solver_dual_optimize(s: Solver, jnl: MutationJournal) -> SolveResult;

def _solver_get_dual_entering_symbol(s: Solver, row: Row) -> int;

def _solver_objective_weight(s: Solver, symbol: int) -> LexWeight;

def _solver_dual_ratio_less(
    s: Solver, w1: LexWeight, c1: float, w2: LexWeight, c2: float,
) -> bool;

def _solver_apply_suggestion(
    s: Solver, info: EditInfo, delta: float, jnl: MutationJournal,
);

def _journal_expression_is_finite(s: Solver, e: Expression) -> bool;

def _journal_kind_of(s: Solver, symbol: int) -> SymbolKind;

def _journal_begin(s: Solver) -> MutationJournal;

def _journal_witness_for_key(s: Solver, key: str) -> list[str];

def _journal_witness_extra(s: Solver, extra: str) -> list[str];

def _journal_new_symbol(s: Solver, kind: SymbolKind) -> int;

def _journal_new_symbol_journaled(
    s: Solver, kind: SymbolKind, jnl: MutationJournal
) -> int;

def _journal_get_var_symbol(
    s: Solver, v: Variable, jnl: MutationJournal | None = None
) -> int;

def _journal_insert_row(s: Solver, symbol: int, row: Row, jnl: MutationJournal);

def _journal_touch_row(s: Solver, symbol: int, jnl: MutationJournal);

def _journal_touch_objective(s: Solver, jnl: MutationJournal);

def _journal_pop_row(s: Solver, symbol: int, jnl: MutationJournal) -> Row;

def _journal_rollback(s: Solver, jnl: MutationJournal);

def _solver_add_core(
    s: Solver, c: Constraint, tag: Tag, jnl: MutationJournal
) -> SolveResult;

def _solver_rebuild_admitting(
    s: Solver, candidate: Constraint, factory: Callable[[], Solver]
) -> Solver | None;

def _solver_terms_reversed(s: Solver, st: StoredConstraint) -> StoredConstraint;

def _solver_replay_all(
    s: Solver, order: list[StoredConstraint], factory: Callable[[], Solver]
) -> Solver | None;

def _solver_pivot(
    s: Solver,
    entering: int,
    leaving: int,
    jnl: MutationJournal,
    extra: Row | None = None,
    reinsert: bool = True,
);

def _solver_adopt(s: Solver, bundle: Solver);

def _solver_create_row(
    s: Solver, c: Constraint, tag: Tag, jnl: MutationJournal
) -> Row;

def _solver_choose_subject(s: Solver, row: Row, tag: Tag) -> int;

def _solver_all_dummies(s: Solver, row: Row) -> bool;

def _solver_any_pivotable_symbol(s: Solver, row: Row) -> int;

def _solver_add_with_artificial_variable(
    s: Solver, row: Row, jnl: MutationJournal
) -> bool;

def _solver_substitute(
    s: Solver, symbol: int, row: Row, jnl: MutationJournal, extra: Row | None = None,
);

def _solver_add_objective(
    s: Solver, symbol: int, weight: LexWeight, jnl: MutationJournal,
);

def _solver_optimize_cost(s: Solver, jnl: MutationJournal) -> SolveResult;

def _solver_optimize_toward(
    s: Solver, target: Row, jnl: MutationJournal, extra: Row | None = None,
) -> SolveResult;

def _solver_get_entering_symbol(s: Solver, objective: Row) -> int;

def _solver_get_entering_cost_symbol(s: Solver) -> int;

def _solver_get_leaving_row(s: Solver, entering: int) -> int;

