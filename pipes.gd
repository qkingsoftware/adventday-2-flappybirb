extends Node2D

signal scored

@export var speed: float = 200.0

func _physics_process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -150.0:
		queue_free()

func _on_score_zone_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		scored.emit()
		$ScoreZone.set_deferred("monitoring", false)
