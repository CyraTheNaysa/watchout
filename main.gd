extends Node2D
const BOMB_SCENE = preload("res://bomb.tscn")
var score = 0
var misses = 0
var combo = 0
var best_combo = 0
var last_spawn = -100
const ORB_SCENE = preload("res://orb.tscn")
var spawn_timer: float = 0.0
var spawn_interval: float = 1.5
var base_fall_speed = 250
var max_fall_speed = 600
func _ready():
	randomize()
func spawn_orb():
	var random_x = randf_range(40,1112)
	var attempt = 0
	while abs(random_x - last_spawn) < 100 and attempt < 10:
		random_x = randf_range(40,1112)
		attempt += 1
	last_spawn = random_x
	if randf() < 0.15:
		var bomb = BOMB_SCENE.instantiate()
		bomb.position = Vector2(random_x, -40)
		add_child(bomb)
	else:
		var orb = ORB_SCENE.instantiate()
		orb.position = Vector2(random_x, -40)
		add_child(orb)
	
func _process(delta):
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0
		spawn_orb()
		
func victory():
	if get_tree().paused:
		return
	get_tree().paused = true
	$VictoryLabel.visible = true
	$RestartButton.visible = true
func game_over():
	if get_tree().paused:
		return
	get_tree().paused = true
	$GameOverLabel.visible = true
	$RestartButton.visible = true
	
func add_miss():
	misses += 1
	$MissLabel.text = "Misses: " + str(misses)
	if misses >= 5:
		game_over()
	combo = 0
	$ComboLabel.text = "Combo : 0"
	
func add_score():
	if get_tree().paused:
		return
	combo += 1
	best_combo = max(best_combo, combo)
	var points = 1
	if combo >= 5:
		points = 3
	elif combo >= 3:
		points = 2
	score += points
	$ScoreLabel.text = "Score : " + str(score)
	$ComboLabel.text = "Combo : " + str(combo)
	if score >= 50:
		victory()
	spawn_interval = max(0.5,1.5 - (score * 0.02))
	var new_speed = min(base_fall_speed + score *5, max_fall_speed)
	get_tree().set_meta("orb_fall_speed", new_speed)
	if score >= 50:
		victory()
func _on_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func update_color(color: String):
	$ColorLabel.text = color.to_upper()

func _on_pause_button_pressed():
	get_tree().paused = true
	$PauseMenu.visible = true
func _on_resumebutton_pressed():
	get_tree().paused = false
	$PauseMenu.visible = false

func score_popup():
	$Player/popup.visible = true
	
