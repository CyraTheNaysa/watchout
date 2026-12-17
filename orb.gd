extends Area2D
@export var fall_speed: float = 250.0
var orb_color: String = "red"
func _process(delta):
	position.y += fall_speed*delta
	if position.y > 700:
		queue_free()

func _on_body_entered(body):
	if body is CharacterBody2D:
		if orb_color == body.colors[body.current_color_index]:
			print("color cocok")
		else:
			print("Wrong ones")
		queue_free()
