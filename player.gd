extends CharacterBody2D
@export var speed: float = 500.0
var colors = ["red","blue","yellow", "green","purple"]
var current_color_index = 0


func _physics_process(delta):
	var direction = Input.get_axis("ui_left","ui_right")
	velocity.x = direction * speed
	velocity.y = 0
	move_and_slide()
	position.x = clamp(position.x,50,1102)
	if Input.is_action_just_pressed("ui_accept"):
		switch_color()

func switch_color():
	current_color_index = (current_color_index + 1) % colors.size()
	var new_color = colors[current_color_index]
	match new_color:
		"red":
			$Sprite2D.modulate = Color.RED
		"blue":
			$Sprite2D.modulate = Color.BLUE
		"yellow":
			$Sprite2D.modulate = Color.YELLOW
		"green":
			$Sprite2D.modulate = Color.GREEN
		"purple":
			$Sprite2D.modulate = Color.PURPLE
	get_tree().current_scene.update_color(new_color)
	
