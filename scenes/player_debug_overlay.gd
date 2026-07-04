@warning_ignore("unsafe_call_argument")
@warning_ignore("unsafe_cast")
@warning_ignore("unsafe_method_access")
@warning_ignore("unsafe_property_access")
@warning_ignore("unsafe_void_return")
extends CanvasLayer

class_name PlayerDebugOverlay

class StateHistoryEntry:
	var state: int
	var start_frame: int
	var duration: int = -1

	func _init(p_state: int, p_start_frame: int) -> void:
		self.state = p_state
		self.start_frame = p_start_frame

var _player: CharacterBody2D = null
var _history: Array[StateHistoryEntry] = []
var _panel_container: PanelContainer = null
var _rich_text_label: RichTextLabel = null
var _state_names: Dictionary = {}

func _ready() -> void:
	# Create the UI layout dynamically
	_panel_container = PanelContainer.new()
	_rich_text_label = RichTextLabel.new()
	
	# premium look with StyleBoxFlat (slightly lighter grey for contrast)
	var style_box: StyleBoxFlat = StyleBoxFlat.new()
	style_box.bg_color = Color(0.22, 0.22, 0.22, 0.8)
	style_box.corner_radius_top_left = 6
	style_box.corner_radius_top_right = 6
	style_box.corner_radius_bottom_left = 6
	style_box.corner_radius_bottom_right = 6
	style_box.content_margin_left = 10
	style_box.content_margin_top = 10
	style_box.content_margin_right = 10
	style_box.content_margin_bottom = 10
	style_box.border_width_left = 1
	style_box.border_width_top = 1
	style_box.border_width_right = 1
	style_box.border_width_bottom = 1
	style_box.border_color = Color(0.4, 0.4, 0.4, 0.5)
	
	_panel_container.add_theme_stylebox_override("panel", style_box)
	
	_rich_text_label.bbcode_enabled = true
	_rich_text_label.fit_content = true
	_rich_text_label.custom_minimum_size = Vector2(200, 120)
	_rich_text_label.selection_enabled = false
	
	_panel_container.add_child(_rich_text_label)
	add_child(_panel_container)
	
	# Set anchors and offsets
	_panel_container.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, 0, 16)
	
	_find_player()
	_update_label()

func _physics_process(_delta: float) -> void:
	if not _player:
		_find_player()
	_update_label()

func _find_player() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		var player := players[0] as CharacterBody2D
		if player:
			_setup(player)

func _setup(player: CharacterBody2D) -> void:
	_player = player
	if not _player.is_connected("state_changed", _on_player_state_changed):
		_player.connect("state_changed", _on_player_state_changed)
	
	# Dynamically discover enum keys from the Player script constants
	var player_script := _player.get_script() as Script
	if player_script:
		var constants := player_script.get_script_constant_map()
		if constants.has("State"):
			var state_dict: Dictionary = constants["State"]
			for key in state_dict.keys():
				_state_names[state_dict[key]] = str(key)
	
	# Seed the initial state if history is empty
	if _history.is_empty():
		var current_frame: int = Engine.get_physics_frames()
		var player_state: int = _player.get("_state") as int
		var initial_entry: StateHistoryEntry = StateHistoryEntry.new(player_state, current_frame)
		_history.append(initial_entry)
		_update_label()

func _on_player_state_changed(old_state: int, new_state: int) -> void:
	var current_frame: int = Engine.get_physics_frames()
	if not _history.is_empty():
		var last_entry: StateHistoryEntry = _history[_history.size() - 1]
		if last_entry.state == old_state:
			last_entry.duration = current_frame - last_entry.start_frame
			
	var new_entry: StateHistoryEntry = StateHistoryEntry.new(new_state, current_frame)
	_history.append(new_entry)
	
	# Bounded history size to prevent memory leaks (maximum 6 entries)
	if _history.size() > 6:
		_history.remove_at(0)
		
	_update_label()

func _get_state_name(state: int) -> String:
	return _state_names.get(state, "UNKNOWN")

func _get_state_color(state: int) -> String:
	match state:
		0:
			return "#4ade80" # light green for WALKING
		1:
			return "#60a5fa"    # light blue for BEAM
		2:
			return "#f87171"    # light red for DRILL
		_:
			return "#fcd34d"    # light amber for custom future states

func _update_label() -> void:
	if not _rich_text_label:
		return
		
	var lines: PackedStringArray = PackedStringArray()
	# Print newest to oldest (current state first)
	for i in range(_history.size() - 1, -1, -1):
		var entry: StateHistoryEntry = _history[i]
		var state_name: String = _get_state_name(entry.state)
		var state_color: String = _get_state_color(entry.state)
		var gray_color := "#808080"
		
		# Calculate the distance from the newest item
		var pos_from_newest := (_history.size() - 1) - i
		
		if pos_from_newest == 0:
			lines.append("[color=%s]%s ...[/color]" % [state_color, state_name])
		else:
			if pos_from_newest == 4: # 5th item
				state_color += "80" # 50% opacity
				gray_color += "80"
			elif pos_from_newest == 5: # 6th item
				state_color += "40" # 25% opacity
				gray_color += "40"
				
			lines.append("[color=%s]%s[/color] [color=%s]%d[/color]" % [state_color, state_name, gray_color, entry.duration])
			
	_rich_text_label.text = "\n".join(lines)
