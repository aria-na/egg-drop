extends RigidBody2D

var is_broken = false
var has_missed = false
var center_tolerance = 30.0 

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if is_broken: return

	if body.is_in_group("floor"):
		break_egg()
		return

	if body.is_in_group("stack_target") and not has_missed:
		var distance_x = abs(global_position.x - body.global_position.x)
		
		if distance_x <= center_tolerance:
			body.remove_from_group("stack_target")
			linear_velocity = Vector2.ZERO 
			global_position.x = body.global_position.x 

			if body.is_in_group("eggs"):
				global_position.y = body.global_position.y - 60 
			else:
				global_position.y = body.global_position.y - -20 
				
			land_safely()
		else:
			has_missed = true
			var push_dir = sign(global_position.x - body.global_position.x)
			if push_dir == 0: push_dir = 1 
			apply_central_impulse(Vector2(push_dir * 150, -100))

			var game_world = get_parent()
			if game_world.has_method("follow_missed_egg"):
				game_world.follow_missed_egg(self)

	elif body.is_in_group("eggs") and not body.is_in_group("stack_target"):
		if not has_missed:
			has_missed = true

			var game_world = get_parent()
			if game_world.has_method("follow_missed_egg"):
				game_world.follow_missed_egg(self)

func break_egg():
	is_broken = true
	
	set_deferred("freeze", true)
	linear_velocity = Vector2.ZERO
	angular_velocity = 0
	rotation = 0 
	
	$Sprite2D.visible = false
	$BrokenEggSprite.visible = true

	var game_world = get_parent()
	if game_world.has_method("game_over"):
		game_world.game_over()

func land_safely():
	if freeze: return 
	
	set_deferred("freeze", true)
	linear_velocity = Vector2.ZERO
	angular_velocity = 0
	rotation = 0 
	
	add_to_group("stack_target")
	add_to_group("eggs")
	
	var game_world = get_parent()
	if game_world.has_method("egg_stacked"):
		game_world.egg_stacked(global_position.y)
