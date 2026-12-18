extends Area2D
@export var fall_speed: float = 280.0
var rotation_speed: float = 0.5
var rotation_direction: float = 1.0

func _ready():
	rotation_direction = [-1.0,1.0].pick_random()
	
func _process(delta):
	position.y += fall_speed * delta
	rotation += rotation_speed * rotation_direction * delta
	if position.y > 700:
		queue_free()

func _on_body_entered(body):
	if body is CharacterBody2D:
		get_tree().current_scene.game_over()
		queue_free()
