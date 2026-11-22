extends TileMap

@export var level_size : Vector2 = Vector2(200, 100)
var target_pos : Vector2 = Vector2(-1 * (level_size.x / 2), -1 * (level_size.y / 2))

func _ready() -> void:
	for placed_tile_pos in get_used_cells(0):
		var random_deco_dirt_main : Node = preload("res://Other/Scenes/Random Decoration/dirt_main.tscn").instantiate()
		random_deco_dirt_main.position = 64 * (placed_tile_pos)
		random_deco_dirt_main.position += Vector2(32, 32)
		add_child(random_deco_dirt_main)
	
	#level_size *= randf_range(0.25, 1.5)
	##if Globals.get_random_bool(10) : queue_free()
	#
	#await Globals.await_timer(5)
	#
	#create_level_main()

func create_level_main():
	await create_rect()
	
	set_target_pos_edge(Vector2(-1, -1)) # top left
	await create_rect_deco_x(1)
	set_target_pos_edge(Vector2(-1, -1))
	await create_rect_deco_x(1)
	set_target_pos_edge(Vector2(-1, -1))
	await create_rect_deco_x(1, 10, 10, 10, [-4, 1])
	set_target_pos_edge(Vector2(-1, -1))
	target_pos.y += 2
	await create_rect_deco_x(1, 10, 10, 10, [-1, 2])
	set_target_pos_edge(Vector2(-1, -1))
	target_pos.y += 2
	await create_rect_deco_x(1, 10, 10, 10, [-1, 2])
	
	set_target_pos_edge(Vector2(1, -1)) # top right
	await create_rect_deco_y(1)
	set_target_pos_edge(Vector2(1, -1))
	await create_rect_deco_y(1)
	set_target_pos_edge(Vector2(1, -1))
	await create_rect_deco_y(1, 10, 10, 10, [-4, 1])
	set_target_pos_edge(Vector2(1, -1))
	target_pos.x -= 2
	await create_rect_deco_y(1, 10, 10, 10, [-1, 2])
	set_target_pos_edge(Vector2(1, -1))
	target_pos.x -= 2
	await create_rect_deco_y(1, 10, 10, 10, [-1, 2])
	
	set_target_pos_edge(Vector2(1, 1)) # bottom right
	await create_rect_deco_x(-1)
	set_target_pos_edge(Vector2(1, 1))
	await create_rect_deco_x(-1)
	set_target_pos_edge(Vector2(1, 1))
	await create_rect_deco_x(-1, 10, 10, 10, [-4, 1])
	set_target_pos_edge(Vector2(1, 1))
	target_pos.y -= 2
	await create_rect_deco_x(-1, 10, 10, 10, [-1, 2])
	set_target_pos_edge(Vector2(1, 1))
	target_pos.y -= 2
	await create_rect_deco_x(-1, 10, 10, 10, [-1, 2])
	
	set_target_pos_edge(Vector2(-1, 1)) # bottom left
	await create_rect_deco_y(-1)
	set_target_pos_edge(Vector2(-1, 1))
	await create_rect_deco_y(-1)
	set_target_pos_edge(Vector2(-1, 1))
	await create_rect_deco_y(-1, 10, 10, 10, [-4, 1])
	set_target_pos_edge(Vector2(-1, 1))
	target_pos.x += 2
	await create_rect_deco_y(-1, 10, 10, 10, [-1, 2])
	set_target_pos_edge(Vector2(-1, 1))
	target_pos.x += 2
	await create_rect_deco_y(-1, 10, 10, 10, [-1, 2])


func set_target_pos_edge(edge_direction : Vector2 = Vector2(-1, -1), add_position : Vector2 = Vector2(0, 0)):
	target_pos = Vector2(edge_direction.x * (level_size.x / 2), edge_direction.y * (level_size.y / 2))
	target_pos + add_position

func create_rect_deco_x(wall_direction : int = 1, line_chance : int = 10, tile_spread_chance : int = 10, line_short_chance : int = 10, tile_spread_range : Array = [-4, 1]):
	for x in level_size.x:
		
		create_tile()
		
		if Globals.get_random_bool(line_chance): # create a decorative line next to the basic rect
			var last_target_pos : Vector2 = target_pos
			target_pos.y += 1 * wall_direction
			
			var line_length : int
			if Globals.get_random_bool(line_short_chance) : line_length = randi_range(1, 4)
			else : line_length = randi_range(2, 12)
			
			for tile in line_length:
				create_tile()
				if Globals.get_random_bool(tile_spread_chance):
					var rolled_spread : int = randi_range(tile_spread_range[0], tile_spread_range[1])
					target_pos.y += rolled_spread * wall_direction
					create_tile()
					# fix holes
					if abs(rolled_spread) > 1:
						var last_target_pos_spread : Vector2 = target_pos
						for tile_spread in abs(rolled_spread) - 1:
							if rolled_spread > 0 : target_pos.y -= 1 * wall_direction
							elif rolled_spread < 0 : target_pos.y += 1 * wall_direction
							create_tile()
						target_pos = last_target_pos_spread
					# !fix holes
				target_pos.x += 1 * wall_direction
			
			target_pos = last_target_pos
		
		target_pos.x += 1 * wall_direction
		
		#if Globals.get_random_bool(10) : await get_tree().create_timer(0.01, true).timeout

#func create_rect_deco_x(line_chance : int = 10, tile_spread_chance : int = 10, line_short_chance : int = 10, tile_spread_range : Array = [-4, 1]):
	#for x in level_size.x:
		#
		#create_tile()
		#
		#if Globals.get_random_bool(line_chance): # create a decorative line next to the basic rect
			#var last_target_pos : Vector2 = target_pos
			#target_pos.y -= 1
			#
			#var line_length : int
			#if Globals.get_random_bool(line_short_chance) : line_length = randi_range(1, 4)
			#else : line_length = randi_range(2, 12)
			#
			#for tile in line_length:
				#create_tile()
				#if Globals.get_random_bool(tile_spread_chance):
					#var rolled_spread : int = randi_range(tile_spread_range[0], tile_spread_range[1])
					#target_pos.y += rolled_spread
					#create_tile()
					## fix holes
					#if abs(rolled_spread) > 1:
						#var last_target_pos_spread : Vector2 = target_pos
						#for tile_spread in abs(rolled_spread) - 1:
							#target_pos.y += 1
							#create_tile()
						#target_pos = last_target_pos_spread
					## !fix holes
				#target_pos.x += 1
			#
			#target_pos = last_target_pos
		#
		#target_pos.x += 1
		#
		#if Globals.get_random_bool(25) : await get_tree().create_timer(0.01, true).timeout

func create_rect_deco_y(wall_direction : int = 1, line_chance : int = 10, tile_spread_chance : int = 10, line_short_chance : int = 10, tile_spread_range : Array = [-4, 1]):
	for y in level_size.y:
		
		create_tile()
		
		if Globals.get_random_bool(line_chance): # create a decorative line next to the basic rect
			var last_target_pos : Vector2 = target_pos
			target_pos.x += 1 * wall_direction
			
			var line_length : int
			if Globals.get_random_bool(line_short_chance) : line_length = randi_range(1, 4)
			else : line_length = randi_range(2, 12)
			
			for tile in line_length:
				create_tile()
				if Globals.get_random_bool(tile_spread_chance):
					var rolled_spread : int = randi_range(tile_spread_range[0], tile_spread_range[1])
					target_pos.x += rolled_spread * wall_direction
					create_tile()
					# fix holes
					if abs(rolled_spread) > 1:
						var last_target_pos_spread : Vector2 = target_pos
						for tile_spread in abs(rolled_spread) - 1:
							if rolled_spread > 0 : target_pos.x -= 1 * wall_direction
							elif rolled_spread < 0 : target_pos.x += 1 * wall_direction
							create_tile()
						target_pos = last_target_pos_spread
					# !fix holes
				target_pos.y += 1 * wall_direction
			
			target_pos = last_target_pos
		
		target_pos.y += 1 * wall_direction
		
		#if Globals.get_random_bool(10) : await get_tree().create_timer(0.01, true).timeout

func create_rect():
	set_target_pos_edge(Vector2(-1, -1)) # top left
	
	for x in level_size.x:
		create_tile()
		#if Globals.get_random_bool(40) : await get_tree().create_timer(0.01, true).timeout
		target_pos.x += 1
	
	set_target_pos_edge(Vector2(1, -1)) # top right
	
	for y in level_size.y:
		create_tile()
		#if Globals.get_random_bool(30) : await get_tree().create_timer(0.01, true).timeout
		target_pos.y += 1
	
	set_target_pos_edge(Vector2(1, 1)) # bottom right
	
	for x in level_size.x:
		create_tile()
		#if Globals.get_random_bool(20) : await get_tree().create_timer(0.01, true).timeout
		target_pos.x -= 1
	
	set_target_pos_edge(Vector2(-1, 1)) # bottom left
	
	for y in level_size.y:
		create_tile()
		#if Globals.get_random_bool(10) : await get_tree().create_timer(0.01, true).timeout
		target_pos.y -= 1

func create_tile(tile_pos : Vector2 = target_pos):
	set_cell(0, Vector2(0, 17))
	if Globals.get_random_bool(100):
		var dirt_main = load("res://Other/Scenes/Random Decoration/dirt_main.tscn").instantiate()
		dirt_main.position = tile_pos * 64
		add_child(dirt_main)
