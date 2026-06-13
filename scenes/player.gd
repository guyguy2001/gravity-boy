extends CharacterBody2D

class_name Player

signal state_changed(old_state: State, new_state: State)

enum State {
	WALKING,
	BEAM,
	DRILL
}

@export var speed: float = 50
@export var gravity: float = 50
@export var jump_impulse: float = 100000
@export var beam_speed: float = 900
@export var _forward: Vector2 = Vector2.RIGHT
@export var _down: Vector2:
	get():
		return self._forward.rotated(self._forward_to_down_angle)
@export var _grounded: bool = false
@export var _forward_to_down_angle: float = PI / 2
@export var _state: State = State.WALKING:
	set(value):
		if _state != value:
			var old_state := _state
			_state = value
			state_changed.emit(old_state, value)


@onready var sprite: Sprite2D = $Sprite

func _ready() -> void:
	add_to_group("player")

	
func _physics_process(delta: float) -> void:
	if self._grounded and Input.is_action_just_pressed("game_gravity_flip"):
		self._forward_to_down_angle *= -1
		self._grounded = false

	if Input.is_action_just_pressed("game_gravity_beam"):
		self._state = State.DRILL
		self._grounded = false

	# if Input.is_action_just_pressed("game_gravity_beam"):
	# 	self._forward_to_down_angle *= -1
	# 	self._state = State.BEAM
	# 	self._grounded = false


	if self._state == State.WALKING:
		var down_speed := 0.
		if not self._grounded:
			down_speed = self.velocity.dot(self._down)
			down_speed += self.gravity * delta
		self.velocity = self._forward * self.speed + self._down * down_speed
		
		if self._grounded and Input.is_action_just_pressed("game_jump"):
			self.velocity += -self._down * self.jump_impulse

	elif self._state == State.BEAM:
		if self._grounded:
			self._state = State.WALKING
		self.velocity = -self._down * self.beam_speed

	elif self._state == State.DRILL:
		self.velocity = self._down * self.beam_speed
		if self._grounded:
			self._state = State.WALKING
			self.velocity *= -1

	else:
		push_error(":(")
		


	move_and_slide()
	
	var collision := get_last_slide_collision()
	self._grounded = true if collision else false
	if collision:
		self._forward = collision.get_normal().rotated(self._forward_to_down_angle).normalized()
#		print(collision.get_collider(), " ", collision.get_normal(), " ", self._forward)

	self.sprite.rotation = self._forward.angle()
	self.sprite.scale.y = abs(self.sprite.scale.y) * sign(self._forward_to_down_angle)

	
	queue_redraw()


func _draw() -> void:
	draw_line(Vector2.ZERO, self._down * 50, Color.GREEN, 2.0)
	var gizmo_length: float = .25;
	draw_line(Vector2.ZERO, velocity * gizmo_length, Color.BLUE, 2.0)
