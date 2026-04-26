extends Node2D

var speed = 300.0
var direction = 1 
var screen_width = 720

@onready var egg_scene = preload("res://Scenes/Egg/egg.tscn")

func _process(delta):
	position.x += speed * direction * delta
	
	if position.x >= screen_width:
		direction = -1
		$Sprite2D.flip_h = true 
	elif position.x <= 0:
		direction = 1
		$Sprite2D.flip_h = false 

func _input(event):
	if event.is_action_pressed("ui_select"):
		spawn_egg()

func spawn_egg():
	var new_egg = egg_scene.instantiate()
	get_parent().add_child(new_egg)
	
	if has_node("DropPoint"):
		new_egg.global_position = $DropPoint.global_position
	else:
		new_egg.global_position = global_position
