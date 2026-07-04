extends Control

@onready var score_label: Label = %Score

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameState.score_updated.connect(self._foo)


func _foo(value: int) -> void:
	score_label.text = "score: {0}".format([value])