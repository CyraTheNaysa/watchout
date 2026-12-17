extends Area2D
@export var fall_speed: float = 280.0
func _process(delta):
	position.y += fall_speed * delta
	if position.y > 700:
		queue_free()

func _on_body_entered(body):
	if body is CharacterBody2D:
		get_tree().current_scene.game_over()
		queue_free()
