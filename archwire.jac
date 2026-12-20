graph layers {
    """Solver algebra and results, the effect core, the edit kernel, and the semantic UI graph model."""
    layer base { constraints.algebra | constraints.results | constraints.roundtrip | cordis.core | core.edit | ui.bindings | ui.model | ui.osp_walk; }

    """Terminal I/O, input event types, cell width, layout quantizing and fuzzy matching."""
    layer io { ui.fuzzy | ui.input_events | ui.layout_quantize | ui.terminal | ui.width; }

    """Solver types and relations, input decoding, layout measures, mutation, virtual terminals."""
    layer foundations { constraints.layout_relations | constraints.solver_types | ui.input_sequences | ui.layout_measure | ui.layout_types_core | ui.mutation | ui.progress_bar | ui.runtime_jids | ui.virtual_terminal | ui.vt_screen; }

    """The constraint solver, input normalizing, layout types, markup and the session runtime core."""
    layer engine { constraints.solver | ui.emulated_terminal | ui.input | ui.layout_types | ui.markup | ui.runtime_core; }

    """Cells, hosts, layout compile model and scope, and the runtime."""
    layer dispatch { constraints.oracle_driver | ui.cells | ui.host | ui.layout_compile_model | ui.layout_scope | ui.runtime; }

    """Events, focus, markdown projection, paint styles, renderer types and layout emitting."""
    layer components { ui.events | ui.focus | ui.layout_compile_emit | ui.layout_compile_scope | ui.markdown_proj | ui.paint_style | ui.renderer_types; }

    """Editor, transcript, inspection, painting, layout compile passes and the shell screen."""
    layer assembly { ui.editor | ui.inspect | ui.layout_compile_flow | ui.layout_compile_overlays | ui.layout_compile_relations | ui.renderer_paint | ui.transcript | ui.layout_compile | ui.screen; }

    """Layout, damage tracking, the renderer, gates and the demo shell model."""
    layer application { ui.layout | ui.renderer_damage | ui.renderer | ui.demo_live_shell_model | ui.gates; }
}

graph import {
    """Base may feed foundations, engine, dispatch, components, assembly, application."""
    edge From_base: base --> foundations | engine | dispatch | components | assembly | application;
    """Io may feed foundations, engine, dispatch, components, assembly, application."""
    edge From_io: io --> foundations | engine | dispatch | components | assembly | application;
    """Foundations may feed engine, dispatch, application."""
    edge From_foundations: foundations --> engine | dispatch | application;
    """Engine may feed dispatch, components, assembly, application."""
    edge From_engine: engine --> dispatch | components | assembly | application;
    """Dispatch may feed components, assembly, application."""
    edge From_dispatch: dispatch --> components | assembly | application;
    """Components may feed assembly, application."""
    edge From_components: components --> assembly | application;
    """Assembly may feed application."""
    edge From_assembly: assembly --> application;

    constraints.algebra ++> constraints.layout_relations { Constraint, Expression, Relation, StrengthTier, Term, Variable, normalize_expression }
    constraints.algebra ++> constraints.oracle_driver { Constraint, Expression, Relation, StrengthTier, Term, Variable, add_expressions }
    include constraints.algebra ++> constraints.solver { EPSILON, Constraint, Expression, LexWeight, Relation, StrengthTier, Term, Variable, constraint_key, is_finite, lex_add, lex_compare, lex_is_negative, lex_is_zero, lex_neg, lex_scale, lex_zero, near_zero, normalize_expression, strength_weight, term }
    include constraints.algebra ++> constraints.solver_types { EPSILON, Constraint, Expression, LexWeight, Relation, StrengthTier, Term, Variable, constraint_key, is_finite, lex_add, lex_compare, lex_is_negative, lex_is_zero, lex_neg, lex_scale, lex_zero, near_zero, normalize_expression, strength_weight, term }
    constraints.algebra ++> ui.layout_compile_emit { Constraint, Expression, Relation, StrengthTier, Term, Variable, is_finite, normalize_expression }
    constraints.algebra ++> ui.layout_compile_flow { Relation, StrengthTier }
    constraints.algebra ++> ui.layout_compile_model { Variable }
    constraints.algebra ++> ui.layout_compile_overlays { Relation, StrengthTier }
    constraints.algebra ++> ui.layout_compile_relations { Relation, Term }
    include constraints.algebra ++> ui.layout_types { StrengthTier, is_finite }
    include constraints.algebra ++> ui.layout_types_core { StrengthTier, is_finite }
    include constraints.results ++> constraints.oracle_driver { SolveError }
    constraints.results ++> constraints.solver { ConstraintHandle, SolveError, SolveResult, SolverSnapshot }
    include constraints.results ++> constraints.solver_types { ConstraintHandle, SolveError, SolveResult, SolverSnapshot }
    constraints.solver ++> constraints.oracle_driver { Solver }
    constraints.solver ++> ui.layout_compile { Solver }
    constraints.solver ++> ui.layout_compile_emit { SolveError }
    constraints.solver ++> ui.layout_compile_model { Solver }
    constraints.solver_types ++> constraints.solver { SymbolKind, MutationJournal, Tag, Row, CostRow, StoredConstraint, EditInfo }
    ui.bindings ++> ui.gates { is_empty }
    ui.bindings ++> ui.inspect { Binding }
    include ui.bindings ++> ui.runtime { BindingRegistry, clear_bindings, find_orphan_bindings, is_empty }
    include ui.bindings ++> ui.runtime_core { BindingRegistry, clear_bindings, find_orphan_bindings, is_empty }
    ui.bindings ++> ui.screen { subscribe }
    ui.cells ++> ui.markdown_proj { StyleAttrs }
    ui.cells ++> ui.paint_style { StyleAttrs, TextSpan }
    include ui.cells ++> ui.renderer { CellBuffer, StyleAttrs, StyledCell, create_buffer, buffer_clear_rect, buffer_blit_text, buffer_to_plain_rows, diff_buffers_ansi }
    ui.cells ++> ui.renderer_damage { CellBuffer, diff_buffers_ansi }
    ui.cells ++> ui.renderer_paint { CellBuffer, StyleAttrs, create_buffer, buffer_clear_rect, buffer_blit_text, buffer_blit_spans }
    ui.cells ++> ui.renderer_types { CellBuffer }
    ui.editor ++> ui.screen { editor_insert, editor_submit, AblePrompt }
    ui.events ++> ui.editor { InsertText, Submit, Cancel, SendPrompt }
    ui.events ++> ui.gates { InsertText, dispatch_event }
    ui.events ++> ui.inspect { UiEvent, containment_path, resolve_target }
    ui.events ++> ui.screen { SendPrompt, InsertText, Submit, Cancel, dispatch_event }
    ui.input ++> ui.host { HostEvent, InputNormalizer, KeyEvent, EofEvent, InterruptEvent, coalesce_events }
    include ui.input_events ++> ui.input { ESC, BRACKETED_PASTE_START, BRACKETED_PASTE_END, HostEvent, TextEvent, KeyEvent, PasteEvent, ResizeEvent, MouseEvent, StreamChunkEvent, EofEvent, InterruptEvent }
    ui.input_events ++> ui.input_sequences { ESC, HostEvent, TextEvent, KeyEvent, MouseEvent }
    include ui.input_sequences ++> ui.input { sequence_status, extract_sequences, decode_sequence, LEGACY_KEYS, MODIFIER_NAMES, CSI_LETTER_KEYS }
    ui.inspect ++> ui.gates { validate_invariants }
    include ui.layout ++> ui.renderer { compute_layout }
    ui.layout ++> ui.renderer_damage { compute_layout }
    ui.layout_compile ++> ui.layout { CompileResult, PartitionInfo, collect_scope_for_engine, compile_scoped_layout }
    ui.layout_compile_emit ++> ui.layout_compile { _emit_invariants, _emit_root, _req }
    ui.layout_compile_emit ++> ui.layout_compile_flow { _axis_end, _axis_start, _emit, _emit_cross_axis, _emit_sized_axis, _expr, _prov, _req, _t }
    include ui.layout_compile_emit ++> ui.layout_compile_overlays { _emit, _emit_sized_axis, _expr, _prov, _req, _t }
    ui.layout_compile_emit ++> ui.layout_compile_relations { _emit, _expr, _t }
    ui.layout_compile_flow ++> ui.layout_compile { _emit_partition }
    ui.layout_compile_model ++> ui.layout { _ScopedNode }
    include ui.layout_compile_model ++> ui.layout_compile { CompileResult, NodeEdges, PartitionInfo, _Entry, _Scope }
    ui.layout_compile_model ++> ui.layout_compile_emit { CompileResult, NodeEdges, _Entry, _wants }
    include ui.layout_compile_model ++> ui.layout_compile_flow { CompileResult, NodeEdges, PartitionInfo, _Allocation, _Entry, _FlowChild, _wants }
    ui.layout_compile_model ++> ui.layout_compile_overlays { CompileResult, NodeEdges, _Entry, _wants }
    ui.layout_compile_model ++> ui.layout_compile_relations { CompileResult, NodeEdges, _wants }
    ui.layout_compile_model ++> ui.layout_compile_scope { _Scope, _ScopedNode }
    ui.layout_compile_overlays ++> ui.layout_compile { _emit_overlay }
    ui.layout_compile_relations ++> ui.layout_compile { _emit_relation }
    ui.layout_compile_scope ++> ui.layout_compile { _collect_scope }
    include ui.layout_measure ++> ui.layout { natural_width, wrapped_lines_at, wrapped_src_at, invalidate_measurement_cache }
    ui.layout_measure ++> ui.layout_types { invalidate_measurement_cache }
    ui.layout_quantize ++> ui.layout { PartitionRequest, quantize_partition, snap_edge }
    ui.layout_types ++> ui.cells { Rect }
    include ui.layout_types ++> ui.layout { Align, Axis, AxisSize, ContentEntry, FrameEntry, LayoutDiagnostic, LayoutError, LayoutFrame, LayoutRelation, LayoutRelationKind, LayoutResult, LayoutSeverity, LayoutSpec, LayoutState, MeasureEntry, MutationResult, OverlayAnchor, Rect, RelationHandle, Size, SizeMode, Viewport, rect_union, fill_axis, fixed_axis, grow_axis, intrinsic_axis, create_layout_state, validate_spec, set_spec, add_relation, remove_relation, set_content, set_scroll_offset, clear_node, frame_entry_of, rect_of, _copy_rect }
    ui.layout_types ++> ui.layout_compile { LayoutDiagnostic, LayoutError, LayoutSeverity, LayoutState, Size, SizeMode, Viewport }
    include ui.layout_types ++> ui.layout_compile_emit { Align, AxisSize, LayoutDiagnostic, LayoutError, LayoutRelation, LayoutSeverity, LayoutSpec, OverlayAnchor, Size, SizeMode, Viewport }
    ui.layout_types ++> ui.layout_compile_flow { AxisSize, LayoutDiagnostic, LayoutError, LayoutSeverity, Size, SizeMode }
    include ui.layout_types ++> ui.layout_compile_model { AxisSize, LayoutDiagnostic, LayoutSpec, Size }
    include ui.layout_types ++> ui.layout_compile_overlays { LayoutDiagnostic, LayoutSpec, OverlayAnchor, Size, SizeMode }
    ui.layout_types ++> ui.layout_compile_relations { LayoutRelation, LayoutRelationKind }
    ui.layout_types ++> ui.layout_compile_scope { LayoutDiagnostic, LayoutError, LayoutSeverity }
    ui.layout_types ++> ui.layout_scope { LayoutDiagnostic, LayoutError, LayoutSeverity }
    include ui.layout_types ++> ui.renderer { FrameEntry, LayoutResult, LayoutSpec, LayoutState, Rect, Viewport, clear_node, create_layout_state, frame_entry_of, rect_union, set_content, set_spec }
    include ui.layout_types ++> ui.renderer_damage { LayoutResult, LayoutState, Rect, Viewport, rect_union }
    ui.layout_types ++> ui.renderer_paint { FrameEntry, LayoutState }
    ui.layout_types ++> ui.renderer_types { LayoutState, Rect }
    ui.layout_types ++> ui.screen { AxisSize, SizeMode, LayoutSpec, LayoutDiagnostic, LayoutState, fixed_axis, set_spec }
    include ui.layout_types_core ++> ui.layout_types { Rect, Size, rect_union, Axis, SizeMode, Align, OverlayAnchor, AxisSize, LayoutSpec, LayoutSeverity, LayoutError, Viewport, RelationHandle, LayoutDiagnostic, FrameEntry, LayoutFrame, MutationResult, LayoutResult, LayoutRelationKind, LayoutRelation, ContentEntry, MeasureEntry, LayoutState }
    ui.markdown_proj ++> ui.transcript { looks_like_markdown, project_markdown, proj_lines_to_span_dicts }
    ui.markup ++> ui.gates { lower_markup, default_shell_registry, register_tag, create_tag_registry }
    ui.model ++> ui.editor { Prompt }
    ui.model ++> ui.events { UiNode, UiContainer, Screen, Overlay, Child, Layer, node_id, ordered_children }
    ui.model ++> ui.gates { MainScreen, ordered_child_keys }
    ui.model ++> ui.inspect { UiNode, UiContainer, Screen, Child, Owns, Feeds, FocusNext, Layer, node_id, ordered_children, ordered_child_keys, duplicate_sibling_keys, child_rank }
    include ui.model ++> ui.layout { UiNode, UiContainer, Screen, Overlay, node_id, ordered_children }
    ui.model ++> ui.layout_compile { UiContainer, UiNode, node_id }
    include ui.model ++> ui.layout_compile_emit { UiNode }
    ui.model ++> ui.layout_compile_flow { UiContainer, node_id, ordered_children }
    ui.model ++> ui.layout_compile_model { UiNode }
    include ui.model ++> ui.layout_compile_overlays { UiNode }
    ui.model ++> ui.layout_compile_scope { Child, Layer, Overlay, Screen, UiContainer, UiNode, node_id, ordered_children }
    ui.model ++> ui.layout_scope { UiNode, UiContainer, Screen, Overlay, Child, Layer, node_id, ordered_children }
    ui.model ++> ui.layout_types { UiNode, node_id }
    include ui.model ++> ui.layout_types_core { UiNode, node_id }
    ui.model ++> ui.markup { UiNode, UiContainer, MainScreen, Header, TranscriptView, Status, Prompt, ApprovalOverlay }
    include ui.model ++> ui.mutation { UiNode, UiContainer, UiSessionRoot, MainScreen, Header, TranscriptView, Status, Prompt, Child, Owns, Feeds, FocusNext, Layer, child_parent, child_rank, duplicate_sibling_keys, is_child_ancestor, node_id, ordered_child_keys, ordered_children }
    ui.model ++> ui.progress_bar { UiNode }
    include ui.model ++> ui.renderer { UiNode, UiContainer, Screen, Overlay, ordered_children, node_id }
    ui.model ++> ui.renderer_damage { UiNode, UiContainer, Screen, ordered_children, node_id }
    ui.model ++> ui.renderer_paint { UiNode, UiContainer, Screen, Overlay, Layer, ordered_children, node_id }
    ui.model ++> ui.renderer_types { UiNode }
    include ui.model ++> ui.runtime { UiNode, UiContainer, UiSessionRoot, Screen, Overlay, Child, Feeds, FocusNext, Layer, Owns, node_id, ordered_children }
    include ui.model ++> ui.runtime_core { UiNode, UiContainer, UiSessionRoot, Screen, Overlay, Child, Feeds, FocusNext, Layer, Owns, node_id, ordered_children }
    ui.model ++> ui.screen { MainScreen, Header, TranscriptView, Status, Prompt, ApprovalOverlay, UiNode, node_id }
    ui.model ++> ui.transcript { TranscriptView }
    ui.mutation ++> ui.markup { append_child }
    include ui.mutation ++> ui.runtime { append_child, dispose_subtree, MutationResult }
    ui.mutation ++> ui.runtime_core { append_child, dispose_subtree, MutationResult }
    ui.osp_walk ++> ui.runtime_jids { ui_jids_reachable_from_nodes }
    ui.paint_style ++> ui.renderer_paint { LinePaint, line_paints, paint_at, paint_line_spans }
    ui.progress_bar ++> ui.demo_live_shell_model { ProgressBar }
    ui.progress_bar ++> ui.gates { ProgressBar, SetProgress, render_progress, register_progress_markup }
    ui.renderer ++> ui.demo_live_shell_model { Renderer }
    ui.renderer ++> ui.gates { create_renderer, render_frame, set_node_content }
    ui.renderer_damage ++> ui.renderer { compute_damage, _diff_ansi, _merge_damage, _resolve_cursor, _run_layout, _snapshot_rects }
    ui.renderer_paint ++> ui.renderer { _paint_frame_buffer }
    ui.renderer_paint ++> ui.renderer_damage { _layered_overlays }
    ui.renderer_types ++> ui.renderer { DamageRect, FrameResult, Renderer }
    ui.renderer_types ++> ui.renderer_damage { AnsiDiff, CursorPos, DamageRect, Renderer }
    ui.renderer_types ++> ui.renderer_paint { Renderer, _OverlayHit }
    ui.runtime ++> ui.demo_live_shell_model { UiSession }
    include ui.runtime ++> ui.editor { UiSession }
    ui.runtime ++> ui.events { UiSession }
    include ui.runtime ++> ui.focus { OverlayBounds, OverlayOpenResult, OverlayCloseResult, layers_paint_order, layers_input_order, focus_order, advance_focus, open_modal_overlay, close_overlay }
    ui.runtime ++> ui.gates { create_session, dispose_session }
    ui.runtime ++> ui.inspect { UiSession, validate_session }
    ui.runtime ++> ui.screen { UiSession, make_session_event, OverlayOpenResult, OverlayCloseResult, OverlayBounds, append_child_session, set_current_screen, set_focus, open_modal_overlay, close_overlay, track_node, register_capability }
    include ui.runtime_core ++> ui.runtime { RendererState, CapabilityRegistry, InvalidationRecord, SessionEventRecord, make_session_event, UiSession, SessionLeak, UiSessionHandle, create_session, track_node, is_reachable_from_root, assert_mutation_parent, append_child_session, set_current_screen, set_focus, register_capability, release_capabilities, record_invalidation, validate_session, dispose_session, get_focus_node }
    ui.runtime_jids ++> ui.gates { ui_jids_reachable_from_persistent_root }
    ui.screen ++> ui.gates { build_main_shell, configure_main_shell_layout, install_shell_contracts, shell_insert_text, shell_open_approval, shell_close_approval, shell_resize }
    ui.terminal ++> ui.demo_live_shell_model { ProcessTerminal }
    ui.terminal ++> ui.emulated_terminal { Terminal, ENTER_ALT_SCREEN, LEAVE_ALT_SCREEN, ENABLE_BRACKETED_PASTE, DISABLE_BRACKETED_PASTE, SYNC_BEGIN, SYNC_END, HIDE_CURSOR, SHOW_CURSOR }
    ui.terminal ++> ui.host { Terminal }
    ui.terminal ++> ui.renderer { Terminal, synchronized_write }
    ui.terminal ++> ui.virtual_terminal { Terminal, ENTER_ALT_SCREEN, LEAVE_ALT_SCREEN, ENABLE_BRACKETED_PASTE, DISABLE_BRACKETED_PASTE, SYNC_BEGIN, SYNC_END, HIDE_CURSOR, SHOW_CURSOR, CLEAR_SCREEN }
    ui.transcript ++> ui.demo_live_shell_model { TranscriptMessage, TranscriptProjection }
    ui.virtual_terminal ++> ui.gates { VirtualTerminal }
    ui.vt_screen ++> ui.emulated_terminal { VtScreen, VtCell }
    ui.width ++> ui.cells { display_width, segment_graphemes, grapheme_width }
    ui.width ++> ui.editor { display_width }
    ui.width ++> ui.layout { wrap_text_joined }
    ui.width ++> ui.layout_measure { display_width, wrap_text_joined }
    ui.width ++> ui.markdown_proj { wrap_text, display_width }
    ui.width ++> ui.transcript { wrap_text }
    ui.width ++> ui.vt_screen { grapheme_width }
}
