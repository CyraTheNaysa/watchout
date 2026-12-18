extends Area2D
@export var fall_speed: float = 280.0
var rotation_speed: float = 0.5
var rotation_direction: float = 1.0
var flashing = 0
var interval= 0.6
func _ready():
	rotation_direction = [-1.0,1.0].pick_random()
	
func _process(delta):
	position.y += fall_speed * delta
	rotation += rotation_speed * rotation_direction * delta
	flashing += delta
	if flashing >= interval:
		flashing = 0
		flash()
	if position.y > 700:
		queue_free()

func _on_body_entered(body):
	if body is CharacterBody2D:
		set_deferred("monitoring", false)
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property($Sprite2D,"modulate", Color.WHITE, 0.05)
		tween.tween_property(self, "scale",Vector2(1.4,1.4),0.1)
		await tween.finished
		get_tree().current_scene.game_over()
		queue_free()
		
func flash():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "modulate", Color.WHITE,0.08)
	tween.tween_property($Sprite2D,"modulate",Color(1,0.4,0.4),0.15)
