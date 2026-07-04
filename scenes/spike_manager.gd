extends Node

@onready var _timer: Timer = $Timer

var _spikes: Array[Spike] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_load_spikes.call_deferred()
	_timer.timeout.connect(self._spikes_tick)

func _load_spikes() -> void:
	self._spikes.assign(get_tree().get_nodes_in_group("trap"))
	print(self._spikes)

func _get_player() -> Node2D:
	return get_tree().get_first_node_in_group("player")

func _spikes_tick() -> void:
	var player := self._get_player()
	if not player:
		return

	var chosen: Variant = self._spikes.filter(
		func (spike: Spike) -> bool: return spike.global_position.distance_to(player.global_position) > 200
	).pick_random()
	if chosen:
		assert(chosen is Spike)
		chosen.activate()
	else:
		push_error("Somehow no spikes out of range :(")
	# print("Chosen distance: ", chosen.global_position.distance_to(player.global_position))
	# get_tree().paused = true
	
	
