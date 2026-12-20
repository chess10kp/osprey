graph layers {
    """Base constraint algebra and result types, UI tree model, bindings, progress bar, and edit helpers."""
    layer primitives { constraints.algebra | constraints.results | constraints.roundtrip | ui.progress_bar | ui.bindings | ui.model | ui.persistence_probe | cordis.core | core.edit; }

    """Terminal I/O, input event types, text width measurement, and layout size quantization."""
    layer terminal { ui.layout_quantize | ui.input_events | ui.terminal | ui.width; }

    """Layout relations, solver data types, tree mutation, layout types, input parsing, and virtual terminal."""
    layer foundations { constraints.layout_relations | constraints.solver_types | ui.mutation | ui.layout_measure | ui.layout_types_core | ui.input_sequences | ui.virtual_terminal; }

    """Constraint solver, markup parser, session runtime core, layout scope, cell buffer, and input normalization."""
    layer engine { constraints.solver | ui.markup | ui.runtime_core | ui.layout_scope | ui.layout_types | ui.cells | ui.input; }

    """Event dispatch, overlay layering, host loop, markdown projection, layout compile model, renderer types."""
    layer dispatch { ui.markdown_proj | ui.events | ui.runtime | ui.layout_compile_model | ui.renderer_types | ui.host; }

    """Editor, transcript, focus, inspection, layout compile scope and emit, and renderer painting."""
    layer components { ui.editor | ui.transcript | ui.focus | ui.inspect | ui.layout_compile_emit | ui.layout_compile_scope | ui.renderer_paint; }

    """Layout compile flow, overlays, relations, layout computation, screen, damage renderer, live shell model."""
    layer assembly { ui.layout_compile_flow | ui.layout_compile_overlays | ui.layout_compile_relations | ui.screen | ui.demo_live_shell_model | ui.layout_compile | ui.demo_live_shell_messages | ui.layout | ui.renderer_damage; }

    """Top-level renderer, live demo shell rendering and runtime, acceptance gates, and demo entry point."""
    layer application { ui.renderer | ui.demo_live_shell_render | ui.gates | ui.demo_live_shell | ui.demo_entry | kit; }
    """The example apps and the gallery entry that launches them."""
    layer examples { counter | todo | stopwatch | bars | gallery; }
}

graph import {
    """Primitives may feed foundations, engine, dispatch, components, assembly, application."""
    edge From_primitives: primitives --> foundations | engine | dispatch | components | assembly | application;
    """Terminal may feed foundations, engine, dispatch, components, assembly, application."""
    edge From_terminal: terminal --> foundations | engine | dispatch | components | assembly | application | examples;
    """Foundations may feed engine, dispatch, components, assembly, application."""
    edge From_foundations: foundations --> engine | dispatch | components | assembly | application | examples;
    """Engine may feed dispatch, components, assembly, application."""
    edge From_engine: engine --> dispatch | components | assembly | application | examples;
    """Dispatch may feed components, assembly, application."""
    edge From_dispatch: dispatch --> components | assembly | application;
    """Components may feed assembly, application."""
    edge From_components: components --> assembly | application;
    """Assembly may feed application."""
    edge From_assembly: assembly --> application | examples;
    """Application may feed examples, launcher."""
    edge From_application: application --> examples;

    constraints.algebra ++> constraints.layout_relations { Constraint, Expression, Relation, StrengthTier, Term, Variable, normalize_expression }
    constraints.algebra ++> constraints.solver { Constraint, Expression, LexWeight, Relation, StrengthTier, Term, Variable, constraint_key, constraint_key_normalized, is_finite, lex_compare, lex_is_negative, lex_is_zero, lex_neg, lex_scale, lex_zero, near_zero, normalize_expression, strength_weight, term }
    constraints.algebra ++> constraints.solver_types { Expression, LexWeight, Relation, StrengthTier, lex_add, lex_is_zero, lex_scale, lex_zero, near_zero }
    constraints.algebra ++> ui.layout_compile_emit { Constraint, Expression, Relation, StrengthTier, Term, Variable, is_finite, normalize_expression }
    constraints.algebra ++> ui.layout_compile_flow { Relation, StrengthTier }
    constraints.algebra ++> ui.layout_compile_model { Variable }
    constraints.algebra ++> ui.layout_compile_overlays { Relation, StrengthTier }
    constraints.algebra ++> ui.layout_compile_relations { Relation, Term }
    constraints.algebra ++> ui.layout_types { is_finite }
    constraints.algebra ++> ui.layout_types_core { StrengthTier }
    constraints.results ++> constraints.solver { ConstraintHandle, SolveError, SolveResult, SolverSnapshot }
    constraints.results ++> constraints.solver_types { ConstraintHandle }
    constraints.results ++> ui.layout_compile_emit { SolveError }
    constraints.solver ++> ui.layout_compile { Solver }
    constraints.solver ++> ui.layout_compile_model { Solver }
    constraints.solver_types ++> constraints.solver { CostRow, EditInfo, MutationJournal, Row, StoredConstraint, SymbolKind, Tag }
    ui.bindings ++> ui.gates { is_empty }
    ui.bindings ++> ui.inspect { Binding }
    include ui.bindings ++> ui.runtime { is_empty }
    ui.bindings ++> ui.runtime_core { BindingRegistry, clear_bindings, find_orphan_bindings }
    ui.bindings ++> ui.screen { subscribe }
    ui.cells ++> ui.markdown_proj { StyleAttrs }
    ui.cells ++> ui.renderer { StyleAttrs, TextSpan, buffer_to_plain_rows }
    ui.cells ++> ui.renderer_damage { CellBuffer, diff_buffers_ansi }
    ui.cells ++> ui.renderer_paint { CellBuffer, StyleAttrs, TextSpan, buffer_blit_spans, buffer_blit_text, buffer_clear_rect, create_buffer }
    ui.cells ++> ui.renderer_types { CellBuffer, StyleAttrs, TextSpan }
    ui.demo_live_shell ++> ui.demo_entry { run_live_shell_demo }
    ui.demo_live_shell_messages ++> ui.demo_live_shell { _push_turn, _rewrite_turn }
    ui.demo_live_shell_model ++> ui.demo_live_shell { LiveShell }
    ui.demo_live_shell_model ++> ui.demo_live_shell_messages { LiveShell }
    ui.demo_live_shell_model ++> ui.demo_live_shell_render { LiveShell }
    ui.demo_live_shell_render ++> ui.demo_live_shell { _install_layout, _render }
    ui.editor ++> ui.demo_live_shell { editor_backspace, editor_history_next, editor_history_prev }
    ui.editor ++> ui.screen { AblePrompt, editor_insert, editor_submit }
    ui.events ++> ui.editor { Cancel, InsertText, SendPrompt, Submit }
    ui.events ++> ui.gates { InsertText, dispatch_event }
    ui.events ++> ui.inspect { UiEvent, containment_path, resolve_target }
    ui.events ++> ui.screen { Cancel, Effect, InsertText, SendPrompt, Submit, dispatch_event }
    counter ++> gallery { run_counter }
    todo ++> gallery { run_todo }
    stopwatch ++> gallery { run_stopwatch }
    bars ++> gallery { run_bars }
    ui.input ++> kit { InputNormalizer, coalesce_events }
    ui.input_events ++> kit { KeyEvent, TextEvent }
    ui.layout_types ++> kit { fill_axis, fixed_axis, grow_axis }
    ui.layout_types_core ++> kit { LayoutSpec }
    ui.renderer ++> kit { create_renderer, mark_layout_dirty, mark_semantic_dirty, render_frame, set_node_content, set_node_contract }
    ui.renderer_types ++> kit { Renderer }
    ui.runtime_core ++> kit { UiSession, create_session, dispose_session }
    ui.screen ++> kit { ShellScreen, build_main_shell }
    ui.terminal ++> kit { ProcessTerminal, read_terminal_size }
    kit ++> todo | stopwatch | bars { close_app, open_app, read_keys, show }
    ui.input ++> counter { InputNormalizer, coalesce_events }
    ui.input ++> ui.demo_live_shell { InputNormalizer, coalesce_events }
    ui.input ++> ui.demo_live_shell_model { InputNormalizer }
    ui.input ++> ui.host { InputNormalizer, coalesce_events }
    ui.input_events ++> counter { KeyEvent, TextEvent }
    ui.input_events ++> ui.demo_live_shell { HostEvent, KeyEvent, PasteEvent, TextEvent }
    ui.input_events ++> ui.host { EofEvent, HostEvent, InterruptEvent, KeyEvent }
    ui.input_events ++> ui.input { BRACKETED_PASTE_END, BRACKETED_PASTE_START, ESC, HostEvent, KeyEvent, MouseEvent, PasteEvent, ResizeEvent, StreamChunkEvent }
    include ui.input_events ++> ui.input { TextEvent }
    ui.input_events ++> ui.input_sequences { ESC, HostEvent, KeyEvent, MouseEvent, TextEvent }
    ui.input_sequences ++> ui.input { decode_sequence, extract_sequences }
    ui.inspect ++> ui.gates { validate_invariants }
    ui.layout ++> ui.renderer_damage { compute_layout }
    ui.layout_compile ++> ui.layout { compile_layout }
    ui.layout_compile_emit ++> ui.layout_compile { _emit_invariants, _emit_root, _req }
    ui.layout_compile_emit ++> ui.layout_compile_flow { _axis_end, _axis_start, _emit, _emit_cross_axis, _emit_sized_axis, _expr, _prov, _req, _t }
    ui.layout_compile_emit ++> ui.layout_compile_overlays { _emit, _emit_sized_axis, _expr, _prov, _t }
    ui.layout_compile_emit ++> ui.layout_compile_relations { _emit, _expr, _t }
    ui.layout_compile_flow ++> ui.layout_compile { _emit_partition }
    ui.layout_compile_model ++> ui.layout { CompileResult, PartitionInfo }
    ui.layout_compile_model ++> ui.layout_compile { CompileResult, NodeEdges, _Entry, _Scope }
    ui.layout_compile_model ++> ui.layout_compile_emit { CompileResult, NodeEdges, _Entry, _wants }
    ui.layout_compile_model ++> ui.layout_compile_flow { CompileResult, PartitionInfo, _Allocation, _Entry, _FlowChild, _wants }
    ui.layout_compile_model ++> ui.layout_compile_overlays { CompileResult, NodeEdges, _Entry, _wants }
    ui.layout_compile_model ++> ui.layout_compile_relations { CompileResult, NodeEdges, _wants }
    ui.layout_compile_model ++> ui.layout_compile_scope { _Scope, _ScopedNode }
    ui.layout_compile_overlays ++> ui.layout_compile { _emit_overlay }
    ui.layout_compile_relations ++> ui.layout_compile { _emit_relation }
    ui.layout_compile_scope ++> ui.layout_compile { _collect_scope }
    ui.layout_measure ++> ui.layout { natural_width, wrapped_lines_at }
    ui.layout_measure ++> ui.layout_types { invalidate_measurement_cache }
    ui.layout_quantize ++> ui.layout { PartitionRequest, quantize_partition, snap_edge }
    ui.layout_scope ++> ui.layout { _ScopedNode, _collect_scope }
    ui.layout_types ++> counter { fill_axis, fixed_axis, grow_axis }
    ui.layout_types ++> ui.demo_live_shell_render { fill_axis, fixed_axis, grow_axis }
    ui.layout_types ++> ui.layout { _copy_rect }
    include ui.layout_types ++> ui.layout { add_relation, clear_node, create_layout_state, frame_entry_of, rect_of, remove_relation, set_content, set_scroll_offset, set_spec, validate_spec }
    ui.layout_types ++> ui.renderer { clear_node, create_layout_state, frame_entry_of, set_content, set_spec }
    ui.layout_types ++> ui.screen { fixed_axis, set_spec }
    ui.layout_types_core ++> counter { LayoutSpec }
    ui.layout_types_core ++> ui.cells { Rect }
    ui.layout_types_core ++> ui.demo_live_shell_render { LayoutSpec }
    ui.layout_types_core ++> ui.layout { Axis, FrameEntry, LayoutDiagnostic, LayoutError, LayoutFrame, LayoutResult, LayoutSeverity, LayoutState, Rect, Size, SizeMode, Viewport }
    include ui.layout_types_core ++> ui.layout { AxisSize, LayoutRelation, LayoutRelationKind, LayoutSpec, MutationResult, RelationHandle }
    ui.layout_types_core ++> ui.layout_compile { LayoutDiagnostic, LayoutError, LayoutSeverity, LayoutState, Size, SizeMode, Viewport }
    ui.layout_types_core ++> ui.layout_compile_emit { Align, AxisSize, LayoutDiagnostic, LayoutError, LayoutSeverity, LayoutSpec, Size, SizeMode, Viewport }
    ui.layout_types_core ++> ui.layout_compile_flow { AxisSize, LayoutDiagnostic, LayoutError, LayoutSeverity, Size, SizeMode }
    ui.layout_types_core ++> ui.layout_compile_model { AxisSize, LayoutDiagnostic, LayoutSpec }
    ui.layout_types_core ++> ui.layout_compile_overlays { OverlayAnchor, Size, SizeMode }
    ui.layout_types_core ++> ui.layout_compile_relations { LayoutRelation, LayoutRelationKind }
    ui.layout_types_core ++> ui.layout_compile_scope { LayoutDiagnostic, LayoutError, LayoutSeverity }
    ui.layout_types_core ++> ui.layout_scope { LayoutDiagnostic, LayoutError, LayoutSeverity }
    ui.layout_types_core ++> ui.layout_types { Axis, AxisSize, ContentEntry, FrameEntry, LayoutDiagnostic, LayoutError, LayoutRelation, LayoutRelationKind, LayoutSeverity, LayoutSpec, LayoutState, MutationResult, Rect, RelationHandle, Size, SizeMode, Viewport }
    ui.layout_types_core ++> ui.renderer { LayoutResult, LayoutSpec, Rect }
    include ui.layout_types_core ++> ui.renderer { LayoutState }
    ui.layout_types_core ++> ui.renderer_damage { LayoutResult, Rect, Viewport, rect_union }
    ui.layout_types_core ++> ui.renderer_paint { FrameEntry, LayoutState }
    ui.layout_types_core ++> ui.renderer_types { LayoutState, Rect }
    ui.layout_types_core ++> ui.screen { AxisSize, LayoutDiagnostic, LayoutSpec, LayoutState, SizeMode }
    ui.markdown_proj ++> ui.transcript { looks_like_markdown, proj_lines_to_span_dicts, project_markdown }
    ui.markup ++> ui.gates { create_tag_registry, default_shell_registry, lower_markup, register_tag }
    ui.model ++> ui.editor { Prompt }
    ui.model ++> ui.events { Child, Layer, Overlay, Screen, UiNode, find_node_by_jid, node_id, ordered_children }
    include ui.model ++> ui.events { UiContainer }
    ui.model ++> ui.gates { MainScreen, ordered_child_keys }
    ui.model ++> ui.inspect { Child, Feeds, FocusNext, Layer, Owns, Screen, UiContainer, UiNode, child_rank, duplicate_sibling_keys, node_id, ordered_child_keys, ordered_children }
    ui.model ++> ui.layout { UiNode, node_id }
    ui.model ++> ui.layout_compile { UiContainer, UiNode, node_id }
    ui.model ++> ui.layout_compile_flow { UiContainer, node_id, ordered_children }
    ui.model ++> ui.layout_compile_model { UiNode }
    ui.model ++> ui.layout_compile_scope { Child, Layer, Overlay, Screen, UiContainer, UiNode, node_id, ordered_children }
    ui.model ++> ui.layout_scope { Child, Layer, Overlay, Screen, UiContainer, UiNode, node_id, ordered_children }
    ui.model ++> ui.layout_types { UiNode, node_id }
    ui.model ++> ui.markup { ApprovalOverlay, Header, MainScreen, Prompt, Status, TranscriptView, UiContainer, UiNode }
    ui.model ++> ui.mutation { Child, Feeds, FocusNext, Layer, Owns, UiContainer, UiNode, child_parent, is_child_ancestor, ordered_children }
    include ui.model ++> ui.mutation { Header, MainScreen, Prompt, Status, TranscriptView, UiSessionRoot, child_rank, node_id, ordered_child_keys }
    ui.model ++> ui.renderer { UiNode, node_id }
    ui.model ++> ui.renderer_damage { Screen, UiContainer, UiNode, node_id, ordered_children }
    ui.model ++> ui.renderer_paint { Layer, Overlay, Screen, UiContainer, UiNode, node_id, ordered_children }
    ui.model ++> ui.renderer_types { UiNode }
    ui.model ++> ui.runtime { FocusNext, Layer, Overlay, Screen, UiContainer, UiNode, node_id, ordered_children }
    include ui.model ++> ui.runtime { Feeds }
    ui.model ++> ui.runtime_core { Child, Feeds, FocusNext, Layer, Owns, Screen, UiContainer, UiNode, UiSessionRoot, find_node_by_jid, node_id, ordered_children }
    ui.model ++> ui.screen { ApprovalOverlay, Header, MainScreen, Prompt, Status, TranscriptView, UiNode, node_id }
    ui.model ++> ui.transcript { TranscriptView }
    ui.mutation ++> ui.markup { append_child }
    ui.mutation ++> ui.runtime { dispose_subtree }
    ui.mutation ++> ui.runtime_core { MutationResult, append_child, dispose_subtree }
    ui.persistence_probe ++> ui.gates { ui_jids_reachable_from_persistent_root }
    ui.progress_bar ++> ui.demo_live_shell { ProgressBar, SetProgress }
    ui.progress_bar ++> ui.demo_live_shell_model { ProgressBar }
    ui.progress_bar ++> ui.gates { ProgressBar, SetProgress, register_progress_markup, render_progress }
    ui.renderer ++> counter { create_renderer, mark_layout_dirty, mark_semantic_dirty, render_frame, set_node_content, set_node_contract }
    ui.renderer ++> ui.demo_live_shell { create_renderer }
    ui.renderer ++> ui.demo_live_shell_render { mark_layout_dirty, mark_semantic_dirty, render_frame, request_cursor, set_node_content, set_node_contract }
    ui.renderer ++> ui.gates { create_renderer, render_frame, set_node_content }
    ui.renderer_damage ++> ui.renderer { _diff_ansi, _merge_damage, _resolve_cursor, _run_layout, _snapshot_rects, compute_damage }
    ui.renderer_paint ++> ui.renderer { _paint_frame_buffer }
    ui.renderer_paint ++> ui.renderer_damage { _layered_overlays }
    ui.renderer_types ++> ui.demo_live_shell_model { Renderer }
    ui.renderer_types ++> ui.renderer { DamageRect, FrameResult, Renderer }
    ui.renderer_types ++> ui.renderer_damage { AnsiDiff, CursorPos, DamageRect, Renderer }
    ui.renderer_types ++> ui.renderer_paint { Renderer, _OverlayHit }
    include ui.runtime ++> ui.focus { OverlayBounds, OverlayCloseResult, OverlayOpenResult, advance_focus, close_overlay, focus_order, layers_input_order, layers_paint_order, open_modal_overlay }
    ui.runtime ++> ui.screen { OverlayBounds, OverlayCloseResult, OverlayOpenResult, close_overlay, open_modal_overlay }
    ui.runtime_core ++> counter { create_session, dispose_session }
    ui.runtime_core ++> ui.demo_live_shell { create_session, dispose_session }
    ui.runtime_core ++> ui.demo_live_shell_model { UiSession }
    ui.runtime_core ++> ui.events { UiSession }
    ui.runtime_core ++> ui.gates { create_session, dispose_session }
    ui.runtime_core ++> ui.inspect { UiSession, validate_session }
    ui.runtime_core ++> ui.runtime { UiSession, get_focus_node, release_capabilities, set_focus, track_node }
    include ui.runtime_core ++> ui.runtime { append_child_session, create_session, dispose_session, register_capability, validate_session }
    ui.runtime_core ++> ui.screen { SessionEventRecord, UiSession, append_child_session, register_capability, set_current_screen, set_focus, track_node }
    ui.screen ++> counter { build_main_shell }
    ui.screen ++> ui.demo_live_shell { build_main_shell, install_shell_contracts, shell_cancel, shell_close_approval, shell_insert_text, shell_open_approval, shell_resize, shell_submit }
    ui.screen ++> ui.demo_live_shell_model { ShellScreen }
    ui.screen ++> ui.gates { build_main_shell, configure_main_shell_layout, install_shell_contracts, shell_close_approval, shell_insert_text, shell_open_approval, shell_resize }
    ui.terminal ++> counter { ProcessTerminal, read_terminal_size }
    ui.terminal ++> ui.demo_live_shell { ProcessTerminal, read_terminal_size }
    ui.terminal ++> ui.demo_live_shell_model { ProcessTerminal }
    ui.terminal ++> ui.host { Terminal }
    ui.terminal ++> ui.renderer { Terminal, synchronized_write }
    ui.terminal ++> ui.virtual_terminal { CLEAR_SCREEN, DISABLE_BRACKETED_PASTE, ENABLE_BRACKETED_PASTE, ENTER_ALT_SCREEN, HIDE_CURSOR, LEAVE_ALT_SCREEN, SHOW_CURSOR, SYNC_BEGIN, SYNC_END, Terminal }
    ui.transcript ++> ui.demo_live_shell { bind_transcript, set_follow_tail }
    ui.transcript ++> ui.demo_live_shell_messages { TranscriptMessage, apply_transcript_revision }
    ui.transcript ++> ui.demo_live_shell_model { TranscriptMessage, TranscriptProjection }
    ui.transcript ++> ui.demo_live_shell_render { materialize_visible }
    ui.virtual_terminal ++> ui.gates { VirtualTerminal }
    ui.width ++> ui.cells { display_width, grapheme_width, segment_graphemes }
    ui.width ++> ui.demo_live_shell_render { display_width, truncate_text }
    ui.width ++> ui.editor { display_width }
    ui.width ++> ui.layout { display_width, wrap_text_joined }
    ui.width ++> ui.layout_measure { display_width, wrap_text_joined }
    ui.width ++> ui.markdown_proj { display_width, wrap_text }
    ui.width ++> ui.transcript { wrap_words }
}

graph spaces {
    space bench: native { entry gallery; kit | counter | todo | stopwatch | bars | constraints.algebra | constraints.results | constraints.solver | constraints.solver_types | ui.bindings | ui.cells | ui.editor | ui.events | ui.input | ui.input_events | ui.input_sequences | ui.layout | ui.layout_compile | ui.layout_compile_emit | ui.layout_compile_flow | ui.layout_compile_model | ui.layout_compile_overlays | ui.layout_compile_relations | ui.layout_compile_scope | ui.layout_measure | ui.layout_quantize | ui.layout_scope | ui.layout_types | ui.layout_types_core | ui.model | ui.mutation | ui.renderer | ui.renderer_damage | ui.renderer_paint | ui.renderer_types | ui.runtime | ui.runtime_core | ui.screen | ui.terminal | ui.width; }
    app gallery { run bench; }
}
