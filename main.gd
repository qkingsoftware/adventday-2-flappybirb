extends Node2D

@export var pipe_scene: PackedScene
@export var min_y: float = 150.0
@export var max_y: float = 420.0
@export var spawn_interval: float = 1.6

var score: int = 0
var game_started: bool = false
var game_over: bool = false
var spawn_timer: float = 0.0
var _restarting: bool = false

@onready var player: CharacterBody2D = $Birb

const SAVE_PATH := "user://save.cfg"

@export var score_label: Label
@export var highscore_label: Label

var highscore: int = 0

func _ready() -> void:
	_load_highscore()
	_update_labels()
	if player and not player.died.is_connected(_on_player_died):
		player.died.connect(_on_player_died)
	for child in get_children():
		if child.has_signal("scored") and not child.scored.is_connected(_on_pipe_scored):
			child.scored.connect(_on_pipe_scored)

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
	if score > highscore:
		highscore = score
		_save_highscore()
	_update_labels()

	if score % 10 == 0 and player:
		player.invert_gravity()

func _on_player_died() -> void:
	if _restarting:
		return
	_restarting = true
	game_over = true

	for child in get_children():
		if child != player and child.has_method("set_physics_process"):
			child.set_physics_process(false)

	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
	
func _update_labels() -> void:
	if score_label:
		score_label.text = "Score: %d" % score
	if highscore_label:
		highscore_label.text = "Best: %d" % highscore

func _load_highscore() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		highscore = int(config.get_value("stats", "highscore", 0))

func _save_highscore() -> void:
	var config := ConfigFile.new()
	config.set_value("stats", "highscore", highscore)
	config.save(SAVE_PATH)
