extends Area2D
@export var fall_speed: float = 250.0
@export var red_texture: Texture2D
@export var blue_texture: Texture2D
@export var yellow_texture: Texture2D
@export var green_texture: Texture2D
@export var purple_texture: Texture2D
var orb_color: String = "red"
var is_catching = false
func _ready():
	var colors = ["red", "blue","yellow", "green","purple"]
	orb_color = colors.pick_random()
	update_orb_texture()
	fall_speed = get_tree().get_meta("orb_fall_speed",250)
	scale = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(self, "scale",Vector2.ONE,0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _process(delta):
	if is_catching:
		return
	position.y += fall_speed*delta
	if position.y > 700:
		catchfx()
		get_tree().current_scene.add_miss()

func _on_body_entered(body):
	if body is CharacterBody2D:
		if orb_color == body.colors[body.current_color_index]:
			get_tree().current_scene.add_score()
			get_tree().current_scene.score_popup()
		else:
			get_tree().current_scene.add_miss()
		body.bouncefx()
		catchfx()

func update_orb_texture():
	match orb_color:
		"red":
			$Sprite2D.texture = red_texture
		"blue":
			$Sprite2D.texture = blue_texture
		"yellow":
			$Sprite2D.texture = yellow_texture
		"green":
			$Sprite2D.texture = green_texture
		"purple":
			$Sprite2D.texture = purple_texture
	
func catchfx():
	if is_catching:
		return
	is_catching = true
	set_deferred("monitoring",false)
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self,"scale",Vector2.ZERO,0.18)
	tween.parallel().tween_property(self,"modulate:a",0.0,0.18)
	tween.tween_property(self, "rotation",rotation + TAU, 0.18)
	tween.tween_property(self,"modulate",Color.WHITE,0.05)
	await tween.finished
	queue_free()
