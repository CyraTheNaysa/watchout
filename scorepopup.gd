extends Label
func _ready():
	var tween = create_tween()
	tween.tween_property(self,"position:y",position.y - 60,0.6)
	tween.parallel().tween_property(self,"modulate:a",0.0,0.6)
	await tween.finished
	queue_free()
