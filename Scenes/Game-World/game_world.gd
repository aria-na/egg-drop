extends Node2D

var score = 0
var high_score = 0
var tracked_egg = null
var original_camera_y = 0

var save_path = "user://highscore.save"

func _ready():
	load_high_score()
	
	if has_node("CanvasLayer/HUD/Score"):
		$CanvasLayer/HUD/Score.text = "CURRENT SCORE: " + str(score)
	if has_node("CanvasLayer/HUD/HighScoreHUD"):
		$CanvasLayer/HUD/HighScoreHUD.text = "HIGHEST SCORE: " + str(high_score)
		
	if has_node("CanvasLayer/GameOverScreen"):
		$CanvasLayer/GameOverScreen.visible = false
		
	if has_node("Camera2D"):
		original_camera_y = $Camera2D.position.y
		
	# --- START THE BACKGROUND MUSIC ---
	if has_node("MusicLoop"):
		$MusicLoop.play()

func _process(_delta):
	if tracked_egg != null and is_instance_valid(tracked_egg):
		if has_node("Camera2D"):
			var target_y = tracked_egg.position.y
			
			if target_y > original_camera_y:
				target_y = original_camera_y
				
			if $Camera2D.position.y < target_y:
				var distance_to_move = target_y - $Camera2D.position.y
				$Camera2D.position.y += distance_to_move
				
				if has_node("Bird"):
					$Bird.position.y += distance_to_move

func egg_stacked(_egg_y_position):
	score += 1
	
	if score > high_score:
		high_score = score
		save_high_score() 
		
	if has_node("CanvasLayer/HUD/Score"):
		$CanvasLayer/HUD/Score.text = "CURRENT SCORE: " + str(score)
	if has_node("CanvasLayer/HUD/HighScoreHUD"):
		$CanvasLayer/HUD/HighScoreHUD.text = "HIGHEST SCORE: " + str(high_score)
	
	var move_up_amount = 40 
	
	if has_node("Camera2D"):
		$Camera2D.position.y -= move_up_amount
	if has_node("Bird"):
		$Bird.position.y -= move_up_amount
		
	if has_node("StackSound"):
		$StackSound.play()

func follow_missed_egg(egg_node):
	tracked_egg = egg_node

func game_over():
	if has_node("CanvasLayer/GameOverScreen"):
		$CanvasLayer/GameOverScreen.visible = true
		
		if has_node("CanvasLayer/GameOverScreen/FinalHighScoreText"):
			$CanvasLayer/GameOverScreen/FinalHighScoreText.text = "Highest Score: " + str(high_score)
			
	if has_node("Bird"):
		$Bird.set_process(false)       
		$Bird.set_process_input(false) 
		
	# --- STOP MUSIC & PLAY GAME OVER SOUND ---
	if has_node("MusicLoop"):
		$MusicLoop.stop()
		
	if has_node("GameOverSound"):
		$GameOverSound.play()

func _on_restart_button_pressed():
	get_tree().reload_current_scene()

func save_high_score():
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_32(high_score)
		file.close()

func load_high_score():
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			high_score = file.get_32()
			file.close()
	else:
		high_score = 0
