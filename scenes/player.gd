extends CharacterBody2D

class_name Player

signal state_changed(old_state: State, new_state: State)

enum State {
	WALKING,
	BEAM,
	DRILL
}

@export var speed: float = 300
@export var gravity: float = 2000
@export var jump_impulse: float = 200000
@export var beam_speed: float = 900
@export var drill_starting_speed: float = 450
@export var drill_gravity: float = 4000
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
@export var _prev_state: State = State.WALKING


@onready var sprite: Sprite2D = $Sprite

# func _ready() -> void:
# 	add_to_group("player")

	
func _physics_process(delta: float) -> void:
	if self._grounded and Input.is_action_just_pressed("game_gravity_flip"):
		self._forward_to_down_angle *= -1
		self._grounded = false

	if not self._grounded and Input.is_action_just_pressed("game_gravity_beam"):
		self._state = State.DRILL
		velocity = self._down * self.drill_starting_speed
		self._grounded = false

	# if Input.is_action_just_pressed("game_gravity_beam"):
	# 	self._forward_to_down_angle *= -1
	# 	self._state = State.BEAM
	# 	self._grounded = false


	if self._state == State.WALKING:
		var down_speed := 0.
		down_speed = self.velocity.dot(self._down)
		down_speed += self.gravity * delta
		self.velocity = self._forward * self.speed + self._down * down_speed
		if self._prev_state != State.WALKING:
			self._prev_state = self._state
		
		if self._grounded and Input.is_action_just_pressed("game_jump"):
			self.velocity += -self._down * self.jump_impulse

	elif self._state == State.BEAM:
		if self._grounded:
			self._state = State.WALKING
		self.velocity = -self._down * self.beam_speed

	elif self._state == State.DRILL:
		# Accellerating downwards, stop moving forward.
		# Note: ground collision and bounce is resolved immediately post-slide below.
		var down_speed := 0.
		down_speed = self.velocity.dot(self._down)
		down_speed += self.gravity * delta * 2
		self.velocity = self._down * down_speed

	else:
		push_error(":(")
		

	# Capture velocity before it gets projected/zeroed out by the slide solver
	var pre_slide_velocity := self.velocity

	move_and_slide()
	
	var collision := get_last_slide_collision()
	self._grounded = true if collision else false
		
	# Check for ground collision immediately and bounce using pre-slide velocity
	if self._state == State.DRILL and self._grounded:
		self._prev_state = self._state
		self._state = State.WALKING
		self.velocity = -pre_slide_velocity
		
	if collision:
		self._forward = collision.get_normal().rotated(self._forward_to_down_angle).normalized()

	self.sprite.rotation = self._forward.angle()
	self.sprite.scale.y = abs(self.sprite.scale.y) * sign(self._forward_to_down_angle)

	
	queue_redraw()


func _draw() -> void:
	draw_line(Vector2.ZERO, self._down * 50, Color.GREEN, 2.0)
	var gizmo_length: float = .25;
	draw_line(Vector2.ZERO, velocity * gizmo_length, Color.BLUE, 2.0)
	draw_circle(Vector2.ZERO, 200, Color.BLUE, false)
