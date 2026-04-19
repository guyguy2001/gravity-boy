extends Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(_event: InputEvent) -> void:
	if Input.is_action_pressed("debug_pause_resume"):
		get_tree().paused = not get_tree().paused


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_next_frame"):
		if get_tree().paused:
			get_tree().paused = false
		await get_tree().process_frame
		get_tree().paused = true
