extends Node2D
const BOMB_SCENE = preload("res://bomb.tscn")
var score = 0
var misses = 0
var combo = 0
var best_combo = 0
var last_spawn = -100
var gameended = false
const ORB_SCENE = preload("res://orb.tscn")
var spawn_timer: float = 0.0
var spawn_interval: float = 1.5
var base_fall_speed = 250
var max_fall_speed = 600
var best_score = 0
var total_catches = 0
var total_miss = 0
var save_path = "user://save.cfg"
var background =[
	Color("#ffd6d6"),
	Color("#d6e5ff"),
	Color("#d6ffdf"),
	Color("#fff0c9"),
	Color("#ead6ff"),
	Color("#d6f5f5"),
	Color("#c9e4de"),
	Color("#ffe5ec"),
	Color("#e0c3fc"),
	Color("#fef9c3"),
	Color("#dbeafe"),
	Color("#fce7f3"),
	Color("#dcfce7"),
	Color("#ffedd5"),
	Color("#ede9fe")
]
func randomizebg():
	var chosenbg = background.pick_random()
	$TextureRect.modulate = chosenbg
func _ready():
	randomize()
	randomizebg()
	updateheart()
	animatebg()
	loadbestscore()
	difficulty()
	get_tree().paused = true
	await fadein()
	countdown()
func spawn_orb():
	var random_x = randf_range(40,1112)
	var attempt = 0
	while abs(random_x - last_spawn) < 100 and attempt < 10:
		random_x = randf_range(40,1112)
		attempt += 1
	last_spawn = random_x
	var bomb_chance = 0.15
	if score >= 35:
		bomb_chance = 0.25
	elif score >= 15:
		bomb_chance = 0.20
	if randf() < bomb_chance:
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
	if gameended:
		return
	gameended = true
	if get_tree().paused:
		return
	$Player.set_physics_process(false)
	$Player.set_process(false)
	screenshake()
	get_tree().paused = true
	await endanimation($Stats/VictoryLabel)
	$Stats/RestartButton.visible = true
	$Stats/WinBg.visible = true
	$Stats/RestartButton.modulate.a = 0.0
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($Stats/RestartButton,"modulate:a",1.0,0.3)
	$Stats/TextureButton.visible = true
	$Stats/TextureButton.modulate.a = 0.0
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($Stats/TextureButton, "modulate:a",1.0,0.3)
	stats()
func game_over():
	if gameended:
		return
	gameended = true
	if get_tree().paused:
		return
	$Player.set_physics_process(false)
	$Player.set_process(false)
	await screenshake(12.0,0.3)
	get_tree().paused = true
	await endanimation($Stats/GameOverLabel)
	$Stats/RestartButton.visible = true
	$Stats/RestartButton.modulate.a = 0.0
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($Stats/RestartButton, "modulate:a",1.0,0.3)
	$Stats/TextureButton.visible = true
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($Stats/TextureButton, "modulate:a",1.0,0.3)
	
	stats()
	
func add_miss():
	misses += 1
	updateheart()
	total_miss += 1
	if misses >= 5:
		game_over()
		stats()
	combo = 0
	$ComboLabel.text = "Combo : 0"
	
func add_score():
	total_catches += 1
	if get_tree().paused:
		return
	combo += 1
	match combo:
		3:
			show_milestone("NICEEEE!!! :D")
		5:
			show_milestone("bro is cooking")
		10:
			show_milestone("YOOOOO!!!")
		15:
			show_milestone("UNSTOPPABLE")
		20:
			show_milestone("absolute cinema")
	best_combo = max(best_combo, combo)
	var points = 1
	if combo >= 5:
		points = 3
	elif combo >= 3:
		points = 2
	score += points
	$ScoreLabel.text = "Score : " + str(score)
	$ComboLabel.text = "Combo : " + str(combo)
	animatelabel($ScoreLabel)
	animatelabel($ComboLabel)
	difficulty()
	if score >= 50:
		victory()
		stats()
	if score > best_score:
		best_score = score
		savebestscore()
		$Stats/bestscoreLabel.text = "Best : " + str(best_score)
		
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
	print("Popup: ", $Player/popup)
	print("Label: ", $Player/popup/scorepopup)
	var popup = $Player/popup
	var label = $Player/popup/scorepopup
	popup.visible = true
	label.visible = true
	label.text = "+" + str(1)
	label.modulate.a = 1.0
	label.scale = Vector2.ONE
	var start_pos = label.position
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label,"position:y",start_pos.y - 40,0.4)
	tween.tween_property(label, "modulate:a",0.0,0.4)
	tween.tween_property(label,"scale", Vector2(1.3,1.3),0.2)
	await tween.finished
	label.visible = false
	label.position = start_pos
	label.scale = Vector2.ONE
	label.modulate.a = 1.0
func loadbestscore():
	var config = ConfigFile.new()
	var error = config.load(save_path)
	if error == OK:
		best_score = config.get_value("game","best_score",0)
	
	$Stats/bestscoreLabel.text = "Best : " + str(best_score)
	
func savebestscore():
	var config = ConfigFile.new()
	config.set_value("game", "best_score",best_score)
	config.save(save_path)

func stats():
	$Stats/finalscore.text = "Final Score : " + str(score)
	$Stats/catch.text = "Orbs Collected : " + str(total_catches)
	$Stats/miss.text = "Orbs Missed : " + str(total_miss)
	$ComboLabel.text = "Combo : " + str(best_combo)
	$Stats/finalscore.visible = true
	$Stats/catch.visible = true
	$Stats/miss.visible = true
	$Stats/bestcombo.visible = true
	$Stats/bestscoreLabel.visible = true
	$Stats/BG.visible = true
	$Stats/GameoverBg.visible = true
func show_milestone(message: String):
	$MilestoneLabel.text = message
	$MilestoneLabel.visible =true
	$MilestoneLabel.modulate.a = 1.0
	$MilestoneLabel.scale = Vector2.ONE
	var tween = create_tween()
	tween.tween_property($MilestoneLabel, "scale", Vector2(1.4,1.4),0.2)
	tween.tween_interval(0.7)
	tween.tween_property($MilestoneLabel,"modulate:a",0.0,0.3)
	await tween.finished
	$MilestoneLabel.visible = false
	$MilestoneLabel.modulate.a = 1.0
	$MilestoneLabel.scale = Vector2.ONE
	
func screenshake(intensity: float = 8.0, duration: float = 0.25):
	var originalposition = position
	var elapsed = 0.0
	while elapsed < duration:
		position = originalposition + Vector2(randf_range(-intensity,intensity),randf_range(-intensity,intensity))
		await get_tree().create_timer(0.03).timeout
		elapsed += 0.03
func animatelabel(label: Control):
	label.scale = Vector2.ONE
	var tween = create_tween()
	tween.tween_property(label, "scale",Vector2(1.25,1.25),0.1)
	tween.tween_property(label, "scale",Vector2.ONE,0.15)
func difficulty():
	if score < 15:
		spawn_interval = 1.5
		get_tree().set_meta("orb_fall_speed",250)
	elif score < 35:
		spawn_interval = 1.1
		get_tree().set_meta("orb_fall_speed",350)
	else:
		spawn_interval = 0.7
		get_tree().set_meta("orb_fall_speed",500)

func countdown():
	get_tree().paused = true
	$countdown.visible= true
	for number in["3","2","1","GO!"]:
		$countdown.text = number
		$countdown.scale = Vector2.ONE
		var tween = create_tween()
		tween.tween_property($countdown,"scale",Vector2(1.5,1.5),0.4)
		await get_tree().create_timer(0.8, true).timeout
	$countdown.visible = false
	get_tree().paused = false

func endanimation(label : Sprite2D):
	label.visible = true
	label.scale = Vector2(0.3,0.3)
	label.modulate.a = 0.0
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_parallel(true)
	tween.tween_property(label, "scale", Vector2.ONE,0.4)
	tween.tween_property(label, "modulate:a",1.0,0.4)
	await tween.finished
func fadein():
	$fadeoverlay.visible = true
	$fadeoverlay.color = Color.BLACK
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($fadeoverlay, "modulate:a",0.0,0.5)
	await tween.finished
	$fadeoverlay.visible = false
	$fadeoverlay.modulate.a = 1.0
func _on_texture_button_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")

func animatebg():
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property($TextureRect,"modulate",$TextureRect.modulate.lightened(0.08),2.5)
	tween.tween_property($TextureRect,"modulate",$TextureRect.modulate,2.5)
func updateheart():
	var hearts = $Heartcontainer.get_children()
	for i in range(hearts.size()):
		hearts[i].visible = i >= misses
