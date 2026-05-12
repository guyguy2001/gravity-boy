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


func _spikes_tick() -> void:
	self._spikes.pick_random().activate()
