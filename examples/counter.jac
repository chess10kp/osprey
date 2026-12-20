"""The Osprey counter benchmark: a count, an optional double line and a key help line."""

import from osprey.ui.input { InputNormalizer, coalesce_events }
import from osprey.ui.input_events { KeyEvent, TextEvent }
import from osprey.ui.layout_types { fill_axis, fixed_axis, grow_axis }
import from osprey.ui.layout_types_core { LayoutSpec }
import from osprey.ui.renderer { create_renderer, mark_layout_dirty, mark_semantic_dirty, render_frame, set_node_content, set_node_contract }
import from osprey.ui.terminal { ProcessTerminal, read_terminal_size }
import from osprey.ui.runtime_core { create_session, dispose_session }
import from osprey.ui.screen { build_main_shell }

def run_counter;
