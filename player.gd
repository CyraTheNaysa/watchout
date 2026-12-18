extends CharacterBody2D
@export var speed: float = 500.0
var colors = ["red","blue","yellow", "green","purple"]
var current_color_index = 0

func _ready():
	bucket_color()
func _physics_process(delta):
	var direction = Input.get_axis("ui_left","ui_right")
	velocity.x = direction * speed
	velocity.y = 0
	move_and_slide()
	position.x = clamp(position.x,50,1102)
	if Input.is_key_pressed(KEY_1):
		select_color(0)
	if Input.is_key_pressed(KEY_2):
		select_color(1)
	if Input.is_key_pressed(KEY_3):
		select_color(2)
	if Input.is_key_pressed(KEY_4):
		select_color(3)
	if Input.is_key_pressed(KEY_5):
		select_color(4)
func bucket_color():
	var new_color = colors[current_color_index]
	var target_color = Color.WHITE
	match new_color:
		"red":
			target_color = Color.RED
		"blue":
			target_color = Color.BLUE
		"yellow":
			target_color = Color.YELLOW
		"green":
			target_color = Color.GREEN
		"purple":
			target_color = Color.PURPLE
	var tween = create_tween()
	tween.tween_property($Sprite2D, "modulate",target_color,0.15)
func select_color(index: int):
	if current_color_index == index:
		return
	current_color_index = index
	bucket_color()
	bouncefx()
	var new_color = colors[current_color_index]
	get_tree().current_scene.update_color(new_color)
	
func bouncefx():
	var tween = create_tween()
	tween.tween_property($Sprite2D,"scale", Vector2(1.2,0.85),0.07)
	tween.tween_property($Sprite2D, "scale", Vector2(0.9,1.1),0.08)
	tween.tween_property($Sprite2D, "scale", Vector2.ONE,0.12)
			
