extends Node2D

var is_ready : bool = false

var stuck : bool = false
var number_inside_solid : int = 0
var number_reposition_attempt : int = 0

@onready var scan: RayCast2D = $scan

@export var on_spawn_delete_if_stuck : bool = false # ISSUES MAY BE CAUSED BY THIS

var master_node : Node

func _ready() -> void:
	Globals.refreshed2_0.connect(on_refreshed2_0)
	
	master_node = get_parent()
	
	await Globals.await_timer(1.0)
	
	is_ready = true

func _physics_process(delta: float) -> void:
	if not is_ready : return
	if not is_instance_valid(master_node) : return
	
	if scan.is_colliding():
		number_reposition_attempt += 1
		
		master_node.modulate = Color.GREEN
		if "sprite" in master_node : master_node.sprite.modulate = Color.GREEN
		
		if number_reposition_attempt % 2 == 0: # If it's an even number.
			master_node.position.x += 2 * randf_range(0.01, 1) * number_reposition_attempt * number_reposition_attempt / 1000
			master_node.position.y += 1 * randf_range(0.01, 1) * number_reposition_attempt * number_reposition_attempt / 1000
		else:
			master_node.position.x -= 2 * randf_range(0.01, 1) * number_reposition_attempt * number_reposition_attempt / 1000
			master_node.position.y -= 1 * randf_range(0.01, 1) * number_reposition_attempt * number_reposition_attempt / 1000
		
		if "velocity" in master_node : master_node.velocity = Vector2(0, 0)
	
	else:
	
		if is_out_of_bounds():
			randomize_position()
		
		else:
			master_node.modulate = Color.WHITE
			
			set_physics_process(false)
			stuck = false
			number_inside_solid = 0
			number_reposition_attempt = 0
	
	if "block_movement" in master_node:
		if stuck:
			master_node.block_movement = true
		else:
			master_node.block_movement = false
	
		# The "on_spawn_delete_if_stuck" property is set to true when spawning the entity, in the World script.
		
		#if is_instance_valid(Globals.World) and Globals.World.level_time_seconds < 4:
			#if "on_spawn_delete_if_stuck" in master_node and master_node.on_spawn_delete_if_stuck:
				#queue_free()
				#if "on_spawn_delete_if_stuck" in master_node:
					#print("here ", master_node.entity_name, master_node.on_spawn_delete_if_stuck)


func on_refreshed2_0():
	#if master_node.is_in_group("entity"):
		#master_node.spawn_text(number_inside_solid)
	
	#master_node = get_parent()
	
	#print(Vector2(randi_range(Globals.World.level_boundary_left, Globals.World.level_boundary_right), randi_range(Globals.World.level_boundary_top, Globals.World.level_boundary_bottom)) / randf_range(1, 4))
	#return
	
	if is_out_of_bounds():
		randomize_position()
		
		if "velocity" in master_node:
			master_node.velocity.y = clamp(master_node.velocity.y, -800, 800)
			master_node.velocity.x = clamp(master_node.velocity.x, -1200, 1200)
	
	#print(master_node.position.y, " ", Globals.World.level_boundary_bottom)
	
	if scan.is_colliding():
		#if master_node.is_in_group("entity"):
			#master_node.spawn_text(str("COLLIDING ", number_inside_solid))
		
		#master_node.scale = Vector2(1, 1) + Vector2(number_inside_solid / 4, number_inside_solid / 4)
		
		set_physics_process(true)
		
		number_inside_solid += 1
		
		master_node.position.x += 1
		master_node.position.y -= 1
		
		if "velocity" in master_node and abs(master_node.velocity.y) > 4000 or number_inside_solid >= 4:
			stuck = true
			set_physics_process(true)
		
		else:
			if "velocity" in master_node:
				master_node.velocity = Vector2(0, 0)
	
	else:
		master_node.modulate = Color.WHITE
		
		set_physics_process(false)
		stuck = false
		number_inside_solid = 0
		number_reposition_attempt = 0
		
		if "block_movement" in master_node:
			if stuck:
				master_node.block_movement = true
			else:
				master_node.block_movement = false

func is_out_of_bounds(exception_small_level : bool = true):
	if not is_instance_valid(Globals.World) : return
	
	if exception_small_level:
		if abs(Globals.World.level_boundary_right) + abs(Globals.World.level_boundary_left) > 2400:
			if (master_node.position.x > Globals.World.level_boundary_right or master_node.position.x < Globals.World.level_boundary_left or master_node.position.y > Globals.World.level_boundary_bottom or master_node.position.y < Globals.World.level_boundary_top) : return true
			else : return false
			
		else:
			if not randi_range(0, 10):
				if "entity_type" in master_node and master_node.entity_type == "enemy":
					#print(master_node.position.x > Globals.World.level_boundary_right * abs(Globals.World.level_boundary_right) * 400, " ", master_node.position.x < Globals.World.level_boundary_left * abs(Globals.World.level_boundary_left) * 400, " ", master_node.position.y > Globals.World.level_boundary_bottom * abs(Globals.World.level_boundary_bottom) * 400, " ", master_node.position.y < Globals.World.level_boundary_top * abs(Globals.World.level_boundary_top) * 400)
					#print(master_node.position.x, " ", Globals.World.level_boundary_right * abs(Globals.World.level_boundary_right) * 400)
					#print(int(master_node.position.x) in range(Globals.World.level_boundary_left * 1000, Globals.World.level_boundary_right / 1000), " ", int(master_node.position.y) in range(Globals.World.level_boundary_top * 1000, Globals.World.level_boundary_bottom / 1000))
					#print(int(master_node.position.x / 10), " ", int(master_node.position.y / 10))
					#print(range(Globals.World.level_boundary_left, Globals.World.level_boundary_right))
					print(master_node.position.x / 10)
					print(str("\n*=*=*=*\n\nLevel boundary:\nY: %s, %s\nX: %s, %s\n\n*=*=*=*\n" % [Globals.World.level_boundary_left, Globals.World.level_boundary_right, Globals.World.level_boundary_top, Globals.World.level_boundary_bottom]))
			
			if (master_node.position.x > Globals.World.level_boundary_right + 12000 or master_node.position.x < Globals.World.level_boundary_left - 12000 or master_node.position.y > Globals.World.level_boundary_bottom + 8000 or master_node.position.y < Globals.World.level_boundary_top - 8000) : return true
			else : return false
	
	else:
		if (master_node.position.x > Globals.World.level_boundary_right or master_node.position.x < Globals.World.level_boundary_left or master_node.position.y > Globals.World.level_boundary_bottom or master_node.position.y < Globals.World.level_boundary_top) : return true
		else : return false

func randomize_position():
	if not is_out_of_bounds() : return
	#if Globals.get_random_bool(99) : return
	if abs(Globals.World.level_boundary_right) + abs(Globals.World.level_boundary_left) > 2400:
		master_node.position = Vector2(randi_range(Globals.World.level_boundary_left, Globals.World.level_boundary_right), randi_range(Globals.World.level_boundary_top, Globals.World.level_boundary_bottom))
	else:
		master_node.position = Vector2(randi_range(Globals.World.level_boundary_left * randf_range(0.1, 1.5), Globals.World.level_boundary_right * randf_range(0.1, 1.5)), randi_range(Globals.World.level_boundary_top * randf_range(0.1, 1.5), Globals.World.level_boundary_bottom * randf_range(0.1, 1.5)))
