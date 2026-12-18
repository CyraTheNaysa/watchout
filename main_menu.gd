extends Control
func _ready():
	title()
func title():
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property($Logo, "position:y",$Logo. position.y - 8,1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($Logo, "position:y",$Logo.position.y,1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func playbutton(button: Control):
	var tween = create_tween()
	tween.tween_property(button,"position:y", button.position.y - 5,0.15)
func playbutton2(button: Control):
	var tween = create_tween()
	tween.tween_property(button, "position:y",button.position.y + 5,0.15)
func _on_playbutton_mouse_entered():
	playbutton($Playbutton)

func _on_playbutton_mouse_exited():
	playbutton2($Playbutton)
