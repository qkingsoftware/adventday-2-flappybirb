extends CharacterBody2D

signal died

const GRAVITY: float = 1500.0
const FLAP_STRENGTH: float = -500.0
const MAX_FALL_SPEED: float = 900.0

var started: bool = false
var alive: bool = true
var gravity_dir: float = 1.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	anim.play("default")

	for child in find_children("*", "PhysicsBody2D", true, false):
		add_collision_exception_with(child)

func _physics_process(delta: float) -> void:
	if not alive:
		return

	if Input.is_action_just_pressed("jump"):
		velocity.y = FLAP_STRENGTH * gravity_dir
		started = true
		anim.play("flap")
		anim.flip_h = not anim.flip_h
		$AudioStreamPlayer.play()

	if not started:
		return

	velocity.y = minf(velocity.y + GRAVITY * gravity_dir * delta, MAX_FALL_SPEED)
	move_and_slide()

	anim.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8) * gravity_dir

	if anim.animation == "flap" and not anim.is_playing():
		anim.play("default")

	if get_slide_collision_count() > 0:
		die()

func invert_gravity() -> void:
	gravity_dir *= -1.0
	anim.flip_v = not anim.flip_v
	velocity.y = 0.0

func die() -> void:
	alive = false
	anim.stop()
	died.emit()
