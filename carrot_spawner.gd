extends Node

@export var spawn_paths: Array[Path2D] = []
@export var carrot_thing: PackedScene

func _init() -> void:
	for i in range(3):
		self._spawn_carrot()

func _spawn_carrot() -> void:
	print("In carrot ", self, self.spawn_paths)
	var curve: Curve2D = spawn_paths.pick_random().curve
	var length := curve.get_baked_length()
	var target := randf_range(0, length)
	var pos := curve.sample_baked(target)
	var carrot: Carrot = carrot_thing.instantiate()
	get_tree().root.add_child(carrot)
	carrot.position = pos
