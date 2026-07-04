extends Node

@export var score: int = 0:
	set(value):
		score = value
		score_updated.emit(value)

signal score_updated(value: int)
