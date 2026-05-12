extends Area2D

class_name Spike


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.body_entered.connect(self._on_body_entered)
	self.deactivate()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_body_entered(node: Node2D) -> void:
	if node is Player:
		node.queue_free()

func activate() -> void:
	self.visible = true
	self.monitoring = true

func deactivate() -> void:
	self.visible = false
	self.monitoring = false
