extends Control
func _ready():
	title()
func title():
	$Logo.visible = true
	$Logo.modulate = Color.WHITE
	$Logo.scale = Vector2.ONE
	
