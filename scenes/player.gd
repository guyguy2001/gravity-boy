extends CharacterBody2D

@export var speed: float = 50
@export var gravity: float = 50
@export var jump_impulse: float = 100000
@export var _forward: Vector2 = Vector2.RIGHT
@export var _down: Vector2:
	get():
		return _forward.rotated(PI / 2)
@export var _grounded: bool = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
# func _process(delta: float) -> void:
# 	pass

	
func _physics_process(delta: float) -> void:
	var down_speed := 0.
	if not self._grounded:
		down_speed = self.velocity.dot(self._down)
		down_speed += self.gravity * delta
	self.velocity = self._forward * self.speed + self._down * down_speed
	
	if self._grounded and Input.is_action_just_pressed("game_jump"):
		self.velocity += -self._down * self.jump_impulse

	move_and_slide()
	
	var collision := get_last_slide_collision()
	self._grounded = true if collision else false
	if collision:
		self._forward = collision.get_normal().rotated(PI / 2).normalized()
#		print(collision.get_collider(), " ", collision.get_normal(), " ", self._forward/)
