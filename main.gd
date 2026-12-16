extends Node2D

@export var pipe_scene: PackedScene
@export var min_y: float = 150.0
@export var max_y: float = 420.0
@export var spawn_interval: float = 1.6

var score: int = 0
var game_started: bool = false
var game_over: bool = false
var spawn_timer: float = 0.0

@onready var player: CharacterBody2D = $Birb

func _ready() -> void:
	if player and not player.died.is_connected(_on_player_died):
		player.died.connect(_on_player_died)

func _process(delta: float) -> void:
	if game_over:
		if Input.is_action_just_pressed("jump"):
			get_tree().reload_current_scene()
		return

	if not game_started:
		if Input.is_action_just_pressed("jump"):
			game_started = true
			_spawn_pipe()
		return

	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		_spawn_pipe()

func _spawn_pipe() -> void:
	if pipe_scene == null:
		return

	var pipes := pipe_scene.instantiate()
	var screen_width := get_viewport_rect().size.x
	pipes.position = Vector2(screen_width + 80.0, randf_range(min_y, max_y))

	if pipes.has_signal("scored"):
		pipes.scored.connect(_on_pipe_scored)

	add_child(pipes)

func _on_pipe_scored() -> void:
	score += 1
	print("Score: ", score)

func _on_player_died() -> void:
	game_over = true

	for child in get_children():
		if child != player and child.has_method("set_physics_process"):
			child.set_physics_process(false)
