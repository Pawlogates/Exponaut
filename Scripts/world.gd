extends Node2D

@onready var Player = $Player

@onready var camera = $camera
@onready var music_manager: Node2D = $"Music Manager"
@onready var ambience_manager: Node2D = $"Ambience Manager"

@onready var background : Node = $background
@onready var foreground : Node = $foreground


var debug_screen: Control # Added and deleted on demand.

@onready var screen_levelFinished = Node

@onready var hud_level_time = Node
@onready var hud_player_health = Node
@onready var hud_collected_keys = Node
@onready var hud_total_keys = Node

var level_filepath : String = "default"


var label_level_time : Node

var level_time : int = -1
var level_time_seconds : int = -1
var level_time_minutes : int = -1

var level_start_time = 0.0


@onready var tileset_main = $tileset_main
@onready var tileset_objects = Node
@onready var tileset_objects_precise = Node

@export var camera_boundary_left = 0.0
@export var camera_boundary_right = 0.0
@export var camera_boundary_bottom = 0.0
@export var camera_boundary_top = 0.0

@export_enum("levelSet", "overworld", "debug") var level_type : String = "levelSet"

@export var final_level = false

@export var player_start_health = 100

@export var on_start_camera_effect : bool = true
@export var camera_add_zoom : Vector2 = Vector2(0.25, 0.25)

var total_keys = 0
var total_collectibles = 0
var total_majorCollectibles = 0

var collected_keys = 0
var collected_collectibles = 0
var collected_majorCollectibles = 0

var bg_instant_transitions = true
var bg_instant_offset = true


# Randomized level: - [START]:
@export var rl_force_disable : bool = false

@export var rl_property_pickup_bool_quantity : int = 0
@export var rl_property_pickup_int_float_quantity : int = 0
@export var rl_property_pickup_Vector2_quantity : int = 0
@export var rl_property_pickup_Array_quantity : int = 0
@export var rl_property_pickup_range_int_float_quantity : int = 0
@export var rl_property_pickup_range_vector2_quantity : int = 0

@export var rl_item_pickup_weapon_quantity : int = 0
@export var rl_collectible_quantity : int = 0
@export var rl_enemy_quantity : int = 0
@export var rl_l_current_level_enemy_filepath : Array = []
@export var rl_l_current_level_collectible_filepath : Array = []
@export var rl_l_current_level_box_filepath : Array = []
# Randomized level: - [START]:


@export var night = 0.0 # This variable affects the day-night cycle's visual and gameplay effects.

# Weather effects:
@export var weather_rain = false
@export var weather_leaves = false
@export var weather_slow_orbs : bool = true

@export var next_level_filepath : String = "default"


# Main level info:
@export var levelSet_id = "none"
@export var level_number = -1

@export var overworld_level_id = "none"

# Game modes:
@export var force_mode_score_attack_enable = false
@export var force_mode_score_attack_disable = false

@export var force_mode_meme = false

var mode_challenge_active : bool = false
var mode_score_attack_active : bool = false
var mode_collect_note_active : bool = false


@export var delete_background_layers = false

@export var entity_bg_shadow_opacity : float = 0.25

@export var neon_hueShift = 0.6
@export var neon_fade = false
@export var neon_fade_cooldown = 15.0
@export var neon_rainbow = false

var neon_fade_in = false # The value of "true" means that neon blocks are fading into their assigned color, while "false" means they are going back to normal.

@export var background_color : Color = Color(0, 0, 0, 0) # Note that this doesn't affect the image-based background layers.

@export var scoreAttack_target_collectible_amount = -1
@export var scoreAttack_target_time = -1

var quickload_blocked = true
var quicksave_blocked = true

signal uncover_matching_id(id)

signal reset_puzzle_all_nodes_ready

var is_ready : bool = false

@export var randomized_deco_fade_offset : Vector2 = Vector2(-1, -1)

@export var force_mode_debug_enable = false
@export var force_mode_debug_disable = false

@export var debug_show_unloader_range : bool = false
@export var debug_force_camera_zoom : bool = false
@export var debug_force_camera_zoom_value : float = -1.0
@export var debug_hide_screen_transitions : bool = false

var camera_effect_direction : Vector2 = Vector2(0, 0)

@export var level_boundary_left : int = -1
@export var level_boundary_top : int = -1
@export var level_boundary_right : int = -1
@export var level_boundary_bottom : int = -1

@export var level_size : Vector2 = Vector2(-1, -1)
@export var level_size_tiles : Vector2 = Vector2(-1, -1)

@export var is_nexus : bool = false


# Called when the node enters the scene tree for the first time.
func _ready():
	# Game state must always be changed right after changing the main scene (scene tree root).
	Globals.gameState_level = true
	Globals.gameState_roguelord = true
	Globals.gameState_levelSet_screen = false
	Globals.gameState_start_screen = false
	Globals.gameState_tetronaut = false
	Globals.gameState_entityEditor = false
	Globals.gameState_memeMode = false
	
	Globals.gameState_changed.emit()
	
	Globals.exit_activated.connect(on_exit_activated)
	Globals.level_finished.connect(on_level_finished)
	
	
	level_filepath = scene_file_path
	
	if level_type == "debug":
		Globals.gameState_debug = true
		
		debug_hide_screen_transitions = true
		debug_force_camera_zoom = true
		debug_force_camera_zoom_value = 0.75
		Globals.camera_add_offset = Vector2(0, -128)
		#Globals.reload_level_scene()
	
	if Globals.next_level_filepath != "none":
		if level_filepath == Globals.next_level_filepath:
			Globals.next_level_filepath = "none"
	
	Globals.camera_add_zoom = camera_add_zoom
	Globals.level_time_seconds = 0
	
	if Globals.is_list_null([level_boundary_left, level_boundary_top, level_boundary_right, level_boundary_bottom]):
		var tileset_main_used_rect : Rect2i
		if get_node_or_null("tileset_randomized_decoration") : tileset_main_used_rect = get_node("tileset_randomized_decoration").get_used_rect()
		else : tileset_main_used_rect = tileset_main.get_used_rect()
		
		level_boundary_left = tileset_main_used_rect.position.x * 64
		level_boundary_top = tileset_main_used_rect.position.y * 64
		level_boundary_right = tileset_main_used_rect.size.x * 64 + level_boundary_left # its based off of a boundary that was arbitrarily increased by 64
		level_boundary_bottom = tileset_main_used_rect.size.y * 64 + level_boundary_top
	
	if not Globals.is_list_null([level_boundary_left, level_boundary_top, level_boundary_right, level_boundary_bottom]):
		if level_size == Vector2(-1, -1) : level_size = Vector2(abs(level_boundary_right) + abs(level_boundary_left), abs(level_boundary_bottom) + abs(level_boundary_top))
		if level_size_tiles == Vector2(-1, -1) : level_size_tiles = level_size / 64
	
	
	print(int(level_boundary_left / 64), " ", int(level_boundary_right) / 64)
	print(int(level_boundary_top / 64), " ", int(level_boundary_bottom) / 64)
	
	if abs(level_boundary_right) + abs(level_boundary_left) > 2400 and abs(level_boundary_bottom) + abs(level_boundary_top) > 1600:
		camera_boundary_left = level_boundary_left - 32
		camera_boundary_top = level_boundary_top - 32
		camera_boundary_right = level_boundary_right + 32
		camera_boundary_bottom = level_boundary_bottom + 32
	
	if Globals.gameState_roguelord and not rl_force_disable:
		
		#Globals.settings_level_object_active_range = 800
		
		if not is_nexus:
			if level_size_tiles.x < 32:
				var randomized_level : Node = load("res://Other/Scenes/Random Decoration/randomized_level.tscn").instantiate()
				add_child(randomized_level)
				level_size *= randf_range(2, 8)
				level_size_tiles *= randf_range(2, 8)
				
				var level_exit : Node
				if Globals.get_random_bool(10) : level_exit = load("res://Objects/level_exit.tscn").instantiate()
				else : level_exit = load("res://Objects/teleport_nexus.tscn").instantiate()
				level_exit.position.x = randi_range(-640, 640)
				level_exit.position.y = randi_range(-64, -320)
				add_child(level_exit)
			
			rl_l_current_level_enemy_filepath.append(Globals.get_file_random(["res://Enemies/"]))
			for x in 10:
				if Globals.get_random_bool(x * x * (10.0 + randf_range(-1, 40 + x))) : continue
				rl_l_current_level_enemy_filepath.append(Globals.get_file_random(["res://Enemies/"]))
			
			rl_l_current_level_collectible_filepath.append(Globals.get_file_random(["res://Collectibles/"]))
			for x in 10:
				if Globals.get_random_bool(x * x * (10.0 + randf_range(-1, 20 + x))) : continue
				rl_l_current_level_collectible_filepath.append(Globals.get_file_random(["res://Collectibles/"]))
			
			rl_l_current_level_box_filepath.append(Globals.get_file_random(["res://Boxes/"]))
			for x in 10:
				if Globals.get_random_bool(x * x * (10.0 + randf_range(-1, 10 + x))) : continue
				rl_l_current_level_box_filepath.append(Globals.get_file_random(["res://Boxes/"]))
			
			
			rl_enemy_quantity = randi_range(1 + (int(level_size_tiles.x / 10) + int(level_size_tiles.y / 20)), int(level_size_tiles.x / 40) + int(level_size_tiles.y / 20))
			rl_collectible_quantity = int(rl_enemy_quantity * randf_range(1.0, 4.0))
			rl_item_pickup_weapon_quantity = randi_range(4, 32)
			
			rl_property_pickup_bool_quantity = randi_range(0, 4)
			rl_property_pickup_int_float_quantity = randi_range(0, 4)
			rl_property_pickup_Vector2_quantity = randi_range(0, 4)
			rl_property_pickup_Array_quantity = randi_range(0, 4)
			rl_property_pickup_range_int_float_quantity = randi_range(0, 4)
			rl_property_pickup_range_vector2_quantity = randi_range(0, 4)
	
	
	if not rl_force_disable:
		if rl_collectible_quantity:
			for pickup in range(rl_collectible_quantity):
				
				if Globals.get_random_bool(99):
					if Globals.get_random_bool(33) : Globals.spawn_scenes(self, load("res://Collectibles/apple_floating.tscn"), 1, Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(0, 0), 1, ["on_spawn_delete_if_stuck"], [true])
					else : Globals.spawn_scenes(self, load("res://Collectibles/apple.tscn"), 1, Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(0, 0), 1, ["on_spawn_delete_if_stuck"], [true])
					
				else:
					if Globals.get_random_bool(33) : Globals.spawn_scenes(self, load("res://Collectibles/apple_floating.tscn"), 1, Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(0, 0), 1, ["on_spawn_delete_if_stuck"], [true])
					else : Globals.spawn_scenes(self, load("res://Collectibles/apple.tscn"), randi_range(1, 12), Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(0, 0), 1, ["on_spawn_delete_if_stuck"], [true])
			
			# A rare posibility of spawning more items.
			while not Globals.get_random_bool(99):
				if Globals.get_random_bool(33) : Globals.spawn_scenes(self, load("res://Collectibles/apple_floating.tscn"), 1, Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(0, 0), 1, ["on_spawn_delete_if_stuck"], [true])
				else : Globals.spawn_scenes(self, load("res://Collectibles/apple.tscn"), 1, Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(0, 0), 1, ["on_spawn_delete_if_stuck"], [true])
			
		if rl_enemy_quantity:
			rl_spawn_scenes("res://Enemies/glades_walker", randi_range(1, rl_enemy_quantity))
		
		if rl_item_pickup_weapon_quantity:
			for pickup in range(rl_item_pickup_weapon_quantity):
				if Globals.get_random_bool(25) : continue
				Globals.spawn_scenes(self, load("res://Collectibles/random_item_weapon.tscn"), 1, Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(1, 1) * -0.5, 1, ["on_spawn_delete_if_stuck"], [true])
		
		if rl_property_pickup_bool_quantity:
			for pickup in range(rl_property_pickup_bool_quantity):
				if Globals.get_random_bool(75) : continue
				Globals.spawn_scenes(self, load("res://Other/Scenes/Entity Editor/menu_entity_editor_behavior_button_bool.tscn"), 1, Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), -1, Color(0, 0, 0, 0), Vector2(1, 1) * -0.5, 1, ["rl_pickup", "on_spawn_delete_if_stuck"], [true, true])
	
	
	if randomized_deco_fade_offset == Vector2(-1, -1):
		randomized_deco_fade_offset = Vector2(randf_range(-1, 1), randf_range(-1, 1))
	
	if Globals.debug_mode:
		debug_hide_screen_transitions = true
		debug_force_camera_zoom = true
		debug_force_camera_zoom_value = 0.25
		debug_show_unloader_range = true
	
	
	if Globals.debug_mode or Globals.gameState_debug:
		# Skip the scene transition and zoom the camera out, to see whats happening at the start of the level.
		if Input.is_action_pressed("recorder"): # The action name should be renamed to "t".
			debug_hide_screen_transitions = true
			debug_force_camera_zoom = true
			debug_force_camera_zoom_value = 0.25
			debug_show_unloader_range = true
	
	Globals.level_entity_count = Globals.get_node_count("entity")
	
	Overlay.screen_black()
	
	for node in Globals.get_nodes("loader") : node.queue_free()
	for node in Globals.get_nodes("loader_chunk") : node.queue_free()
	
	await Globals.await_timer(0.25)
	
	if Globals.gameState_roguelord and not rl_force_disable and not is_nexus:
		for entity in Globals.get_nodes("entity"):
			if Globals.get_random_bool(75) and not entity.is_in_group("rl_entity"):
				entity.queue_free()
	
	Globals.level_collectibles = len(get_tree().get_nodes_in_group("collectible")) - len(get_tree().get_nodes_in_group("exclude_collected"))
	
	if level_type == "levelSet":
		Globals.levelSet_id = levelSet_id
		Globals.level_number = level_number
		Globals.level_id = levelSet_id + "_" + str(level_number) # This line makes sense, but looks off.
		Globals.level_type = level_type
		if levelSet_id != "none" : Globals.level_name = SaveData.get("info_" + Globals.level_id)[0]
		
		if next_level_filepath == "default":
			next_level_filepath = scene_file_path.replace(Globals.level_id, Globals.levelSet_id + "_" + str(level_number + 1))
	
	elif level_type == "overworld":
		Globals.levelSet_id = levelSet_id
		Globals.level_number = -1 # Because its an overworld segment.
		Globals.level_id = levelSet_id + "_overworld_" + overworld_level_id
		Globals.level_type = level_type
		Globals.level_name = overworld_level_id # Because its an overworld segment.
	
	elif level_type == "debug":
		pass
	
	#var level_state_filepath : String = Globals.d_levelState.replace("[replace_with_slot_id]", SaveData.slot_current) + "/levelState_" + Globals.level_id + ".save"
	#if FileAccess.file_exists(level_state_filepath):
	
	if level_type == "overworld" and Globals.level_id != "none":
		#Globals.load_levelState = false
		if Globals.load_levelState:
			if not Globals.gameState_justStarted:
				await SaveData.load_levelState(Globals.level_id) # Loads states for all level objects, doesn't conflict with load_saved_playerData().
				if level_filepath == SaveData.saved_last_level_filepath : await SaveData.load_playerData(Globals.opposite_bool(Globals.transition_triggered))
				await Globals.await_timer(5.0)
	
	Globals.load_levelState = true
	Globals.load_playerData = true
	Globals.load_levelSet = true
	
	Globals.left_level_collectibles = len(get_tree().get_nodes_in_group("collectible")) - len(get_tree().get_nodes_in_group("exclude_collected"))
	
	await Globals.await_timer(0.75)
	
	# CHUNK-BASED UNLOADING:
	if Globals.get_node_count("level_object") > Globals.settings_chunk_entity_threshold:
		var chunk_size : Vector2 = Vector2(2048, 2048)
		for x in 24:
			for y in 24:
				
				var new_chunk : Node = load("res://Other/Scenes/on_spawn_create_chunk.tscn").instantiate()
				new_chunk.position = chunk_size * Vector2(x - 12, float(y - 12) / 2)
				new_chunk.chunk_number = x + y
				add_child(new_chunk)
	
	Globals.debug_show_unloader_range = debug_show_unloader_range
	Globals.debug_force_camera_zoom = debug_force_camera_zoom
	Globals.debug_force_camera_zoom_value = debug_force_camera_zoom_value
	Globals.debug_hide_screen_transitions = debug_hide_screen_transitions
	
	if delete_background_layers:
		bg_deleted = true
		background.queue_free()
		foreground.queue_free()
	
	Overlay.screen_black()
	if Globals.gameState_justStarted or not is_instance_valid(Overlay.HUD):
		Globals.main_scene_changed.emit()
		Overlay.screen_black()
		await get_tree().create_timer(0.5, true).timeout
	
	Overlay.screen_black()
	
	Globals.reassign_general()
	
	if force_mode_debug_enable : Globals.debug_mode = true
	elif force_mode_debug_disable : Globals.debug_mode = false
	
	if Globals.mode_score_attack_active and not force_mode_score_attack_disable or force_mode_score_attack_enable:
		Globals.spawn_scenes(self, load("res://Other/Game Modes/mode_score_attack.tscn"), 1, Vector2(0, 0), -1)
		mode_score_attack_active = true
	
	#weather_rain = Globals.get_random_bool(75)
	#weather_leaves = true
	
	level_start_time = Time.get_ticks_msec()
	
	set_process(false)
	set_physics_process(false)
	
	if Globals.node_exists("entity_editor_preview"):
		get_tree().get_first_node_in_group("entity_editor_preview").reassign_general()
	
	
	Globals.level_collected_collectibles = 0
	
	Globals.bg_main_filepath = "none"
	
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
	
	uncover_matching_id.connect(on_uncover_matching_id)
	
	Player.block_movement_full = true
	
	get_tree().paused = false
	
	if not Globals.gameState_roguelord : Globals.level_score = 0
	Globals.score_multiplier = 0
	
	Globals.combo_streak = 0
	Globals.combo_tier = 0
	Globals.combo_score = 0
	Globals.combo_multiplier = 0
	
	Globals.level_started.emit()
	
	#if Globals.gameState_debug: # False if the game is currently being worked on.
		#SaveData.delete_progress()
		#Globals.message_debug("Deleted all save files on entering a level.")
	
	
	Globals.material_neon_hueShift.set_shader_parameter("Shift_Hue", neon_hueShift)
	
	if random_music:
		play_music_random()
	
	
	if Globals.level_id != "MAIN_overworld_factory": # This should not be the main way to check whether the current game was started for the first time.
		Globals.worldState_leftStartArea = true
	elif Globals.gameState_debug:
		Globals.worldState_leftStartArea = false
	
	
	if camera_boundary_left != 0.0 or camera_boundary_right != 0.0 or camera_boundary_top != 0.0 or camera_boundary_bottom != 0.0:
		Globals.Player.camera.limit_left = camera_boundary_left
		Globals.Player.camera.limit_right = camera_boundary_right
		Globals.Player.camera.limit_bottom = camera_boundary_bottom
		Globals.Player.camera.limit_top = camera_boundary_top
	
	
	get_tree().paused = false
	
	if not Globals.gameState_roguelord : Globals.level_score = 0
	Globals.combo_score = 0
	Globals.combo_streak = 0
	Globals.combo_tier = 0
	
	#tileset_objects.set_layer_enabled(0, true)
	#tileset_objects.set_layer_enabled(1, true)
	#tileset_objects.set_layer_enabled(2, true)
	#tileset_objects.set_layer_enabled(3, true)
	#tileset_objects.set_layer_enabled(4, true)
	
	#tileset_objects_precise.set_layer_enabled(0, true)
	#tileset_objects_precise.set_layer_enabled(1, true)
	#tileset_objects_precise.set_layer_enabled(2, true)
	#tileset_objects_precise.set_layer_enabled(3, true)
	#tileset_objects_precise.set_layer_enabled(4, true)
	
	Globals.player_health = player_start_health
	Globals.update_player_health.emit()
	
	#if not Player.scale.x == 1 or not Player.scale.y == 1:
		#Player.scale.x = 1
		#Player.scale.y = 1
	
	
	Globals.transformation_activated.connect(reassign_player)
	
	RenderingServer.set_default_clear_color(background_color)
	
	
	if Globals.debug_mode:
		Globals.player_health = 250
	
	if weather_rain:
		Globals.Player.camera.add_child(load(Globals.scene_weather_rain).instantiate())
	if weather_leaves:
		Globals.Player.camera.add_child(load(Globals.scene_weather_leaves).instantiate())
	if weather_slow_orbs:
		Globals.World.add_child(load("res://Other/Scenes/Weather/slow_orbs.tscn").instantiate())
	
	
	#Globals.cheated_state = false
	
	if bg_instant_transitions:
		if is_instance_valid(background):
			if "animation_fade" in background and is_instance_valid(background.animation_fade):
				background.animation_fade.speed_scale = 5.0
	
	
	# REMEMBER TO GIVE EACH TRANSITION A UNIQUE NAME (%) AND HAVE ITS ID BE IN THE NAME AT THE END TOO (areaTransition1, areaTransition2, etc.).
	if not level_type == "levelSet" and Globals.transition_triggered and Globals.transition_next != -1:
		var level_transition_target = get_tree().get_first_node_in_group("level_transition" + str(Globals.transition_next))
		
		if is_instance_valid(Player) : Player.position = level_transition_target.position + level_transition_target.transition_pos_offset
		print("transition", Globals.transition_next)
		
		camera_effect_direction = level_transition_target.camera_effect_direction
	
	if on_start_camera_effect:
		if camera_effect_direction != Vector2(0, 0):
			Globals.Player.camera.effect(Vector2(randi_range(250, 2000) * camera_effect_direction.x, randi_range(4000, 2000) * camera_effect_direction.y), Vector2(4, 4), randi_range(-15, 15), 2)
		else:
			if Globals.get_random_bool(10):
				Globals.Player.camera.effect(Vector2(randi_range(250, 4000) * Globals.player_direction_x_active, randi_range(-1000, -2000)), Vector2(4, 4), randi_range(-15, 15), 2)
			else:
				Globals.Player.camera.effect(Vector2(randi_range(250, 4000) * Globals.player_direction_x_active, randi_range(1000, 2000)), Vector2(4, 4), randi_range(-15, 15), 2)
	
	Globals.Player.camera.position_smoothing_enabled = false
	
	
	if force_mode_meme:
		$/root/World/HUD.visible = false
		
		var meme_mode_SubViewportContainer = SubViewportContainer
		var meme_mode_SubViewportContainer_spawned = meme_mode_SubViewportContainer.new()
		meme_mode_SubViewportContainer_spawned.name = "SubViewportContainer"
		meme_mode_SubViewportContainer_spawned.size = Vector2(1920, 1080)
		var meme_mode_SubViewport = SubViewport
		var meme_mode_SubViewport_spawned = meme_mode_SubViewport.new()
		meme_mode_SubViewport_spawned.name = "SubViewport"
		meme_mode_SubViewport_spawned.size = Vector2(1920, 1080)
		meme_mode_SubViewportContainer_spawned.add_child(meme_mode_SubViewport_spawned)
		add_child(meme_mode_SubViewportContainer_spawned)
		
		var memeMode_controller = preload("res://Other/Game Modes/Meme Mode/meme_mode_controller.tscn").instantiate()
		add_child(memeMode_controller)
	
	
	if neon_rainbow:
		if neon_fade_in:
			$whiteBlocks_make_rainbow.play("fade_out")
			$whiteBlocks_make_rainbow/Timer.wait_time = neon_fade_cooldown
			$whiteBlocks_make_rainbow/Timer.start()
		else:
			$whiteBlocks_make_rainbow.play("fade_in")
	
	await get_tree().create_timer(1, true).timeout
	
	if not is_instance_valid(Overlay.HUD):
		await get_tree().create_timer(0.5, true).timeout
		await Globals.reassign_general()
	
	if not is_instance_valid(Overlay.HUD):
		await get_tree().create_timer(0.5, true).timeout
		await Globals.reassign_general()
	
	await get_tree().create_timer(0.25, true).timeout
	
	if Globals.gameState_justStarted : await get_tree().create_timer(1.25, true).timeout
	
	set_process(true)
	set_physics_process(true)
	
	Overlay.HUD = get_tree().get_first_node_in_group("HUD")
	if is_instance_valid(Overlay.HUD) : label_level_time = Overlay.HUD.label_level_time
	
	#if not Globals.transition_triggered:
		#save_game()
	
	
	if is_instance_valid(Globals.Player) : Globals.Player.camera.position_smoothing_enabled = true
	
	Globals.transition_triggered = false
	
	#if delete_background_layers:
		#bg_deleted = true
		#background.queue_free()
		#foreground.queue_free()
	
	if force_mode_meme:
		var memeMode_background_video_player = load("res://Other/Game Modes/Meme Mode/background_video_player.tscn").instantiate()
		memeMode_background_video_player.position = Player.position + Vector2(-960, -540)
		add_child(memeMode_background_video_player)
	
	teleporter_assign_ID()
	
	bg_instant_transitions = false
	
	#var level_state_filepath : String = Globals.d_levelState.replace("[replace_with_slot_id]", SaveData.slot_current) + "/levelState_" + Globals.level_id + ".save"
	#if not FileAccess.file_exists(level_state_filepath):
		#SaveData.save_levelState()
	
	Globals.worldState_justStartedNewGame = false
	
	if Globals.level_id != "overworld_factory":
		SaveData.never_saved = false
	
	if Globals.get_node_count("entity") > 500 : await get_tree().create_timer(7.5, false).timeout
	else : await get_tree().create_timer(0.5, false).timeout
	
	# Check if chunk generators are finished.
	for x in 10:
	
		if len(Globals.get_nodes("chunker")) == 0:
			is_ready = true
			break
		
		else:
			print("Chunk generators are still not done, retrying the world node's 'is_ready' check.")
			await Globals.await_timer(2.0)
	
	
	if is_instance_valid(Globals.Player):
		if Globals.gameState_debug : Globals.Player.camera.effect(Vector2(0, 0), Vector2(1, 1), 0, 2.0)
		else : Globals.Player.camera.effect(Vector2(0, 0), Vector2(1, 1), 0, 0.01)
	
	if not Globals.gameState_justStarted : Overlay.animation("black_fade_out", 1.0, false, false, 0, false, "res://Other/Scenes/transition_gears.tscn", 2.0, Vector2(-2, 0))
	
	if Globals.gameState_roguelord : Globals.spawn_message_object("A new wave has started! Current wave level: %s." % Globals.player_level, 1.0)
	
	if is_instance_valid(Globals.Player):
		Player.block_movement_full = false
		Player.velocity = Vector2(0, 0)
		
		Globals.spawn_scenes(Globals.World, load("res://Other/Effects/teleport_beam_rotating_multiple.tscn"), 1, Globals.player_position, 10, Color(0, 0, 0, 0), Vector2(-0.9, -0.9))
		Globals.spawn_scenes(Globals.World, load("res://Other/Effects/teleport_beam_vertical.tscn"), 1, Globals.player_position, 10, Color(0, 0, 0, 0), Vector2(0, 0))
	
	Globals.set_mouse_mode(false)
	
	await get_tree().create_timer(4.0, false).timeout
	
	Overlay.screen_hide()
	
	#if Globals.gameState_roguelord:
		#Player.velocity.x += randi_range(-1000, 1000)
		#Player.velocity.y += randi_range(-1200, 200)
		#Player.position.x += randi_range(-1000, 1000)
		#Player.position.y += randi_range(-400, 100)
	
	if is_inside_tree():
		if Globals.debug_show_unloader_range:
			await get_tree().create_timer(randf_range(6.0, 8.0), false).timeout
		else:
			await get_tree().create_timer(randf_range(1.0, 4.0), false).timeout
	
	Globals.debug_show_unloader_range = false
	Globals.debug_force_camera_zoom = false
	Globals.debug_force_camera_zoom_value = 1.0
	Globals.debug_hide_screen_transitions = false
	
	if not is_nexus and not level_type == "debug":
		if Globals.gameState_roguelord and not Globals.gameState_entityEditor:
			await get_tree().create_timer(240 + randf_range(4, 60), false).timeout
			#Globals.reload_level_scene(false)
			Globals.level_finished.emit()
			Globals.exit_activated.emit()


#MAIN START
func _physics_process(_delta):
	#print(Globals.transition_triggered)
	#if Input.is_action_just_pressed("alt"):
		#SaveData.load_playerData(Globals.opposite_bool(Globals.transition_triggered))
	
	#print("TOTAL CHUNKS: ", Globals.get_node_count("loader_chunk"))
	
	if Globals.random_bool(500, 1):
		var level_all_entities : Array = get_tree().get_nodes_in_group("entity")
		var level_total_entities : int = len(level_all_entities)
		
		for x in level_all_entities:
			if Globals.random_bool(level_total_entities, 1):
				if not x.collected:
					Globals.spawn_scenes(self, Globals.scene_particle_splash, 1, x.position)
	
	# Current level's playtime.
	if is_instance_valid(label_level_time):
		level_time = Time.get_ticks_msec() - level_start_time
		Globals.level_time = level_time
		level_time_seconds = int(level_time / 1000.0)
		Globals.level_time_seconds = level_time_seconds
		level_time_minutes = int(level_time_seconds / 60)
		Globals.level_time_minutes = level_time_minutes
		
		if level_time_seconds >= 100 : label_level_time.visible_characters = 9
		elif level_time_seconds >= 10 : label_level_time.visible_characters = 8
		else : label_level_time.visible_characters = 7
		
		if not Globals.debug_mode:
			label_level_time.text = str(level_time_seconds) + " : " + str(level_time - level_time_seconds * 1000) + "00000000000000000"
		else:
			label_level_time.text = str(Engine.get_frames_per_second())
		
		if level_time_seconds > 60 : label_level_time.modulate = Color.RED ; label_level_time.scale = Vector2(2, 2)
		elif level_time_seconds > 45 : label_level_time.modulate = Color.PINK ; label_level_time.scale = Vector2(1.5, 1.5)
		else : label_level_time.modulate = Color.WHITE ; label_level_time.scale = Vector2(1, 1)
	
	else:
		Globals.reassign_general()
	
	if reset_puzzle_line_visible : queue_redraw()
#MAIN END

var reset_puzzle_line_visible = false
var reset_puzzle_line_start = Vector2(0, 0)
var reset_puzzle_line_end = Vector2(0, 0)

func _draw():
	#print(line_active)
	#print(line_start_pos)
	
	if reset_puzzle_line_visible : draw_line(reset_puzzle_line_start, reset_puzzle_line_end, Globals.l_button_color.pick_random(), 5.0, true)
	if line_active : draw_line(line_start_pos, line_end_pos, Globals.l_button_color.pick_random(), 5.0, true)


var night_toggle = true
var bg_deleted = false

#HANDLE REDUCE PLAYER HP
func handle_player_death():
	Player.dead = true
	Player.sfx_death.play()
	
	if level_type == "levelSet":
		retry_checkpoint()
	else:
		retry_checkpoint()


var level_finished : bool = false
var exit_activated : bool = false
var level_completion_state : int = -1

func on_level_finished():
	if level_finished : return
	if exit_activated : return
	if Globals.level_time_seconds < 15 : return
	
	exit_activated = true
	
	#Globals.smo(str(level_finished, " ", exit_activated))
	
	if Globals.gameState_roguelord:
		Globals.change_main_scene(Globals.scene_starship_nexus)
		return
	
	#if Globals.levelSet_id == "DEBUG" : return
	
	Globals.level_time = level_time
	
	if len(get_tree().get_nodes_in_group("collectible")) <= 0:
		level_completion_state = 3
	elif len(get_tree().get_nodes_in_group("majorCollectible")) <= 0:
		level_completion_state = 2
	else:
		level_completion_state = 1
	
	
	var screen_results = load("res://Other/Scenes/screen_results_level.tscn").instantiate()
	screen_results.level_id = Globals.level_id
	screen_results.levelSet_id = Globals.levelSet_id
	Overlay.add_child(screen_results)
	
	await get_tree().create_timer(2, true).timeout
	
	SaveData.save_level(Globals.level_id, level_completion_state, Globals.level_score, Globals.level_time, [-1, 0, 1])
	SaveData.save_levelSet(Globals.levelSet_id)
	
	level_finished = true # This has to be at the end, because outside behavior depends on this check being delayed.
	
	get_tree().paused = true


func go_to_next_level():
	if not FileAccess.file_exists(next_level_filepath) : return
	
	get_tree().paused = false
	
	Globals.change_main_scene(next_level_filepath)
	
	if not Globals.gameState_roguelord : Globals.level_score = 0
	Globals.combo_score = 0
	Globals.combo_tier = 1
	Globals.collected_in_cycle = 0


#func retry_loadSave(afterDelay):
	#await get_tree().create_timer(0.1, false).timeout
	#Globals.player_health = player_start_health
	#
	#
	#if afterDelay:
		#Player.dead = true
		#
		#var star = Globals.scene_particle_star.instantiate()
		#star.position = Globals.player_pos
		#add_child(star)
		#star = Globals.scene_particle_star.instantiate()
		#star.position = Globals.player_pos
		#add_child(star)
		#star = Globals.scene_particle_star.instantiate()
		#star.position = Globals.player_pos
		#add_child(star)
		#
		#await get_tree().create_timer(2, false).timeout
	#
	#
	#Player.dead = false
	#
	#Player.scale.x = 1
	#Player.scale.y = 1
	#
	#load_game()


func bg_move(delta):
	if not bg_instant_transitions and bg_move_active and not bg_deleted:
		%bg_previous/CanvasLayer/bg_main.offset.x = move_toward(%bg_previous/CanvasLayer/bg_main.offset.x, Globals.bgOffset_target_x, delta)
		%bg_previous/CanvasLayer/bg_main.offset.y = move_toward(%bg_previous/CanvasLayer/bg_main.offset.y, Globals.bgOffset_target_y, delta)
		
		%bg_current/CanvasLayer/bg_main.offset.x = move_toward(%bg_previous/CanvasLayer/bg_main.offset.x, Globals.bgOffset_target_x, delta)
		%bg_current/CanvasLayer/bg_main.offset.y = move_toward(%bg_previous/CanvasLayer/bg_main.offset.y, Globals.bgOffset_target_y, delta)
		
		#bg_a
		
		%bg_previous/CanvasLayer/bg_a.offset.x = move_toward(%bg_previous/CanvasLayer/bg_a.offset.x, Globals.bg_a_Offset_target_x, delta)
		%bg_previous/CanvasLayer/bg_a.offset.y = move_toward(%bg_previous/CanvasLayer/bg_a.offset.y, Globals.bg_a_Offset_target_y, delta)
		
		%bg_current/CanvasLayer/bg_a.offset.x = move_toward(%bg_previous/CanvasLayer/bg_a.offset.x, Globals.bg_a_Offset_target_x, delta)
		%bg_current/CanvasLayer/bg_a.offset.y = move_toward(%bg_previous/CanvasLayer/bg_a.offset.y, Globals.bg_a_Offset_target_y, delta)
		
		#bg_b
		
		%bg_previous/CanvasLayer/bg_b.offset.x = move_toward(%bg_previous/CanvasLayer/bg_b.offset.x, Globals.bg_b_Offset_target_x, delta)
		%bg_previous/CanvasLayer/bg_b.offset.y = move_toward(%bg_previous/CanvasLayer/bg_b.offset.y, Globals.bg_b_Offset_target_y, delta)
		
		%bg_current/CanvasLayer/bg_b.offset.x = move_toward(%bg_previous/CanvasLayer/bg_b.offset.x, Globals.bg_b_Offset_target_x, delta)
		%bg_current/CanvasLayer/bg_b.offset.y = move_toward(%bg_previous/CanvasLayer/bg_b.offset.y, Globals.bg_b_Offset_target_y, delta)


# Background change.
var bg_free_to_change = true

func bg_change():
	await Globals.bg_transition_finished
	
	if bg_free_to_change:
		bg_free_to_change = false
		Globals.message_debug("Background textures began fading.")
		
		%bg_previous/bg_transition.play("bg_hide")
		%bg_previous/bg_a_transition.play("bg_a_hide")
		%bg_previous/bg_b_transition.play("bg_b_hide")
		
		%bg_current/CanvasLayer/bg_main/bg_main/TextureRect.texture = load(Globals.bg_file_current)
		%bg_current/CanvasLayer/bg_a/bg_a/TextureRect.texture = load(Globals.bg_a_file_current)
		%bg_current/CanvasLayer/bg_b/bg_b/TextureRect.texture = load(Globals.bg_b_file_current)
		
		%bg_current/bg_transition.play("bg_show")
		%bg_current/bg_a_transition.play("bg_a_show")
		%bg_current/bg_b_transition.play("bg_b_show")
		
		%bg_current.name = "bg_TEMP"
		%bg_previous.name = "bg_current"
		%bg_TEMP.name = "bg_previous"
		
		
		await Globals.bgTransition_finished
		bg_free_to_change = true


var bg_move_active = false
var bg_change_active = false

func bg_move_check():
	if %bg_previous/CanvasLayer/bg_main.offset.x == Globals.bgOffset_target_x and %bg_previous/CanvasLayer/bg_main.offset.y == Globals.bgOffset_target_y and %bg_previous/CanvasLayer/bg_a.offset.x == Globals.bgOffset_target_x and %bg_previous/CanvasLayer/bg_a.offset.y == Globals.bgOffset_target_y and %bg_previous/CanvasLayer/bg_b.offset.x == Globals.bgOffset_target_x and %bg_previous/CanvasLayer/bg_b.offset.y == Globals.bgOffset_target_y:
		bg_move_active = false
	else:
		bg_move_active = true

func bg_change_check():
	bg_change_active = false


#Save state
func save_game():
	#if Globals.combo_score != 0:
		#await Globals.comboReset
	
	var save_gameFile = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var save_nodes = get_tree().get_nodes_in_group("Persist")
	for node in save_nodes:
		# Check the node is an instanced scene so it can be instanced again during load.
		if node.scene_file_path.is_empty():
			print("Persistent node '%s' is not an instanced scene, skipped" % node.name)
			continue
		# Check the node has a save function.
		if !node.has_method("save"):
			print("Persistent node '%s' is missing a save() function, skipped" % node.name)
			continue
		# Call the node's save function.
		var node_data = node.call("save")

		# JSON provides a static method to serialized JSON string.
		var json_string = JSON.stringify(node_data)

		# Store the save dictionary as a new line in the save file.
		save_gameFile.store_line(json_string)
		
	Globals.levelState_saved.emit()


#func load_game():
	#if SaveData.never_saved:
		#return
	#
	#if not FileAccess.file_exists("user://savegame.save"):
		#return # Error! We don't have a save to load.
#
	#var save_nodes = get_tree().get_nodes_in_group("Persist")
	#for i in save_nodes:
		##if i.is_in_group(Globals.loadingZone_current) or i.is_in_group("loadingZone0"):
		#i.queue_free()
#
	#var save_gameFile = FileAccess.open("user://savegame.save", FileAccess.READ)
	#while save_gameFile.get_position() < save_gameFile.get_length():
		#var json_string = save_gameFile.get_line()
#
		#var json = JSON.new()
#
		#var parse_result = json.parse(json_string)
		#if not parse_result == OK:
			#print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			#continue
		#
		#var node_data = json.get_data()
		#
		##if "loadingZone" in node_data and node_data["loadingZone"] == Globals.loadingZone_current or "loadingZone" in node_data and node_data["loadingZone"] == "loadingZone0":
		#var new_object = load(node_data["filename"]).instantiate()
		#get_node(node_data["parent"]).add_child(new_object)
		#new_object.position = Vector2(node_data["pos_x"], node_data["pos_y"])
		#
		#for i in node_data.keys():
			#if i == "filename" or i == "parent" or i == "pos_x" or i == "pos_y":
				#continue
			#new_object.set(i, node_data[i])
		
		#else:
			#continue
	
	
	#Player.position.x = Globals.saved_player_posX
	#Player.position.y = Globals.saved_player_posY
	#Globals.level_score = Globals.saved_level_score
	
	#Globals.level_score = Globals.saved_level_score
	#Player.position = Vector2(Globals.saved_player_posX, Globals.saved_player_posY)
	#
	#Globals.combo_score = 0
	#Globals.combo_tier = 1
	#Globals.collected_in_cycle = 0
	#
	#Globals.saveState_loaded.emit()


func _on_quickload_limiter_timeout():
	quickload_blocked = false

func saved_from_outside():
	quickload_blocked = true
	$QuickloadLimiter.stop()
	await get_tree().create_timer(0.2, false).timeout
	save_game()
	$QuickloadLimiter.start()


func _on_debug_refresh_timeout():
	if get_node_or_null("HUD/Debug Screen"):
		$"HUD/Debug Screen".refresh_debugInfo()
	
	#Globals.combo_streak = Globals.total_collectibles_in_currentLevel - get_tree().get_nodes_in_group("Collectibles").size() - (get_tree().get_nodes_in_group("bonusBox").size() * 10)
	#%TotalCollectibles_collected.text = str(Globals.collected_collectibles) + "/" + str(Globals.collectibles_in_this_level)


#NIGHT/DAY TIME
#func night_tileset_toggle():
	#if night_toggle:
		#night_toggle = false
		#%tileset_main.tile_set.get_source(0).texture = preload("res://Assets/Graphics/tilesets/tileset_night2.png")
		#%tileset_main.tile_set.get_source(3).texture = preload("res://Assets/Graphics/tilesets/tileset_decorations_night2.png")
		#for object in get_tree().get_nodes_in_group("Persist"):
			#object.modulate.r = 0.8
		#for object in get_tree().get_nodes_in_group("player"):
			#object.modulate.r = 0.8
		#for object in get_tree().get_nodes_in_group("button_block"):
			#object.modulate.r = 0.8
		#for object in get_tree().get_nodes_in_group("button"):
			#object.modulate.r = 0.8
		#for object in get_tree().get_nodes_in_group("bonusBox"):
			#object.modulate.r = 0.8
			#
	#else:
		#night_toggle = true
		#%tileset_main.tile_set.get_source(0).texture = preload("res://Assets/Graphics/tilesets/tileset.png")
		#%tileset_main.tile_set.get_source(3).texture = preload("res://Assets/Graphics/tilesets/tileset_decorations.png")
		#for object in get_tree().get_nodes_in_group("Persist"):
			#object.modulate.r = 1.0
		#for object in get_tree().get_nodes_in_group("player"):
			#object.modulate.r = 1.0
		#for object in get_tree().get_nodes_in_group("button_block"):
			#object.modulate.r = 1.0
		#for object in get_tree().get_nodes_in_group("button"):
			#object.modulate.r = 1.0
		#for object in get_tree().get_nodes_in_group("bonusBox"):
			#object.modulate.r = 1.0


func teleporter_assign_ID():
	
	var teleporter_type = "blue"
	var teleporter_ID = 1
	
	for teleporter in get_tree().get_nodes_in_group(str(teleporter_type)):
		
		teleporter.add_to_group(str(str(teleporter_type), str(teleporter_ID)))
		teleporter_ID += 1
	
	
	teleporter_type = "red"
	teleporter_ID = 1
	
	for teleporter in get_tree().get_nodes_in_group(str(teleporter_type)):
		
		teleporter.add_to_group(str(str(teleporter_type), str(teleporter_ID)))
		teleporter_ID += 1
	
	
	teleporter_type = "green"
	teleporter_ID = 1
	
	for teleporter in get_tree().get_nodes_in_group(str(teleporter_type)):
		
		teleporter.add_to_group(str(str(teleporter_type), str(teleporter_ID)))
		teleporter_ID += 1


func change_main_scene_levelSet():
	effect_stars()
	await get_tree().create_timer(4, false).timeout
	Globals.change_main_scene(Globals.scene_levelSet_screen)

func change_main_scene_menu_start():
	effect_stars()
	await get_tree().create_timer(4, false).timeout
	Globals.change_main_scene(Globals.scene_menu_start)


func retry_checkpoint():
	await Overlay.animation("black_fade_in", 1, false, true)
	if not is_inside_tree() : return
	
	if level_type == "overworld" : await SaveData.load_levelState(Globals.level_id)
	elif level_type == "levelSet" : await SaveData.load_levelState(Globals.level_id, 1)
	
	await SaveData.load_playerData(true)
	
	Globals.level_collected_collectibles = 0
	
	Player.block_movement_full = true
	#Player.position = Player.last_checkpoint_pos
	Player.velocity = Vector2(0, 0)
	
	await get_tree().create_timer(0.25, false).timeout
	if not is_inside_tree() : return
	
	Player.position = Player.last_checkpoint_pos
	Player.velocity = Vector2(0, 0)
	
	await get_tree().create_timer(0.25, false).timeout
	if not is_inside_tree() : return
	
	Player.block_movement_full = false
	Player.position = Player.last_checkpoint_pos
	Player.velocity = Vector2(0, 0)
	Player.dead = false
	Globals.update_player_health.emit()
	
	Overlay.animation("black_fade_out", 1, false, false)
	
	await get_tree().create_timer(1.05, false).timeout
	if not is_inside_tree() : return
	
	Globals.player_respawned.emit()


func effect_stars():
	var star = Globals.scene_particle_star.instantiate()
	star.position = Globals.player_pos
	add_child(star)
	star = Globals.scene_particle_star.instantiate()
	star.position = Globals.player_pos
	add_child(star)
	star = Globals.scene_particle_star.instantiate()
	star.position = Globals.player_pos
	add_child(star)


## Save progress loaded from the main menu screen.
#func last_area_filePath_save():
	#if level_type != "overworld":
		#return
	#
	#SaveData.saved_last_level_filepath = level_filepath


func reassign_player():
	Player = get_tree().get_first_node_in_group("player_root")
	camera = get_tree().get_first_node_in_group("player_camera")
	if level_type == "overworld":
		get_tree().get_first_node_in_group("quickselect_screen").reassign_player()


func _on_timer_timeout() -> void:
	if neon_fade_in:
		neon_fade_in = false
		$whiteBlocks_make_rainbow.play("fade_out")
		Globals.message("Neon blocks are fading out.")
	else:
		neon_fade_in = true
		$whiteBlocks_make_rainbow.play("fade_in")
		Globals.message("Neon blocks are fading in.")


func debug_screen_delete():
	debug_screen = $"HUD/Debug Screen"
	
	if not get_node_or_null("HUD/Debug Screen"):
		return
	
	debug_screen.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN


@export var random_music = false

func play_music_random():
	Globals.play_music_random.emit()


var playing = false

func screen_shake():
	if playing : return
	playing = true
	
	var tween = get_tree().create_tween()
	var tween2 = get_tree().create_tween()
	
	tween.tween_property(camera, "position", Vector2(randi_range(-150, 150), randi_range(-150, 150)), 0.05)
	tween.tween_property(camera, "position", Vector2(randi_range(-150, 150), randi_range(-150, 150)), 0.05)
	tween.tween_property(camera, "position", Vector2(0, 0), 1)
	tween2.tween_property(camera, "zoom", Vector2(1.1, 1.1), 0.1)
	tween2.tween_property(camera, "zoom", Vector2(1, 1), 0.25)
	tween2.tween_property(self, "playing", false, 0)


#func _input(event):
	#if get_node_or_null("HUD/touch_controls"):
		#return
	#
	#if "Screen" in str(event):
		#for present_touch_controls in get_tree().get_nodes_in_group("touch_controls"):
			#present_touch_controls.queue_free()
		#
		#var touch_controls = preload("res://Other/Scenes/touch_controls.tscn").instantiate()
		#hud.add_child(touch_controls)


func get_entity_status_all():
	if not is_inside_tree() : return
	
	var entity_all = get_tree().get_nodes_in_group("entity")
	var entity_active = []
	var entity_inactive = []
	
	for entity in entity_all:
		if not "active" in entity : continue
		
		if entity.active:
			entity_active.append(entity)
		else:
			entity_inactive.append(entity)
	
	var collectible_all = get_tree().get_nodes_in_group("collectible")
	var collectible_active = []
	var collectible_inactive = []
	
	for entity in collectible_all:
		if not "active" in entity : continue
		
		if entity.active:
			collectible_active.append(entity)
		else:
			collectible_inactive.append(entity)
	
	var enemy_all = get_tree().get_nodes_in_group("enemy")
	var enemy_active = []
	var enemy_inactive = []
	
	for entity in enemy_all:
		if not "active" in entity : continue
		
		if entity.active:
			enemy_active.append(entity)
		else:
			enemy_inactive.append(entity)
	
	var box_all = get_tree().get_nodes_in_group("box")
	var box_active = []
	var box_inactive = []
	
	for entity in box_all:
		if not "active" in entity : continue
		
		if entity.active:
			box_active.append(entity)
		else:
			box_inactive.append(entity)
	
	var projectile_all = get_tree().get_nodes_in_group("projectile")
	var projectile_active = []
	var projectile_inactive = []
	
	for entity in projectile_all:
		if not "active" in entity : continue
		
		if entity.active:
			projectile_active.append(entity)
		else:
			projectile_inactive.append(entity)
	
	return str("Entity: %s (Active/Inactive : %s/%s), Collectible: %s (Active/Inactive : %s/%s), Enemy: %s (Active/Inactive : %s/%s), Box: %s (Active/Inactive : %s/%s), Projectile: %s (Active/Inactive : %s/%s)." % [len(entity_all), len(entity_active), len(entity_inactive), len(collectible_all), len(collectible_active), len(collectible_inactive), len(enemy_all), len(enemy_active), len(enemy_inactive), len(box_all), len(box_active), len(box_inactive), len(projectile_all), len(projectile_active), len(projectile_inactive)])


func on_uncover_matching_id(id):
	#var uncovered_quantity = 0
	
	for zone_hidden in get_tree().get_nodes_in_group("zone_hidden"):
		#if not zone_hidden.is_hidden : continue
		
		if zone_hidden.connected_id == id:
			zone_hidden.uncover(false)
			
			#uncovered_quantity += 1


func _on_cooldown_restart_level_timeout() -> void:
	Globals.restart_level()


func rl_spawn_scenes(scene_filepath : String, quantity : int = 1):
	for x in quantity:
		var rarity : int = 1 # Rarity equal to 1 means no rarity.
		
		if Globals.get_random_bool(5 + Globals.player_level):
			rarity += 1
			if Globals.get_random_bool(5 + Globals.player_level * 2):
				rarity += 1
				if Globals.get_random_bool(10 + Globals.player_level * 2):
					rarity += 1
					if Globals.get_random_bool(10 + Globals.player_level * 4):
						rarity += 1
						if Globals.get_random_bool(15 + Globals.player_level * 4):
							rarity += 1
							if Globals.get_random_bool(15 + Globals.player_level * 8):
								rarity += 1
		
		var new_scene_filepath : String
		if rarity > 1 : new_scene_filepath = scene_filepath + str(rarity) + ".tscn"
		else : new_scene_filepath = scene_filepath + ".tscn"
		
		#Globals.spawn_scenes(self, new_scene_filepath, 1, Vector2(0, 0), -1, Color(0, 0, 0, 0), Vector2(1, 1) * randf_range(0.0, 0.25) + Vector2(0.1, 0.1) * rarity, 10, [], [], Vector2(0, 0), [Vector2(0, 0), Vector2(0, 0)], [Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y))])
		
		for entity_scene_filepath in rl_l_current_level_enemy_filepath:
			
			if entity_scene_filepath == "res://Enemies/entity_randomized.tscn":
				if Globals.get_random_bool(95) : continue
			
			var spawned_scenes : Array = await Globals.spawn_scenes(self, entity_scene_filepath, 1, Vector2(0, 0), -1, Color(0, 0, 0, 0), Vector2(1, 1) * randf_range(0.0, 0.25) + Vector2(0.1, 0.1) * rarity, 10, [], [], Vector2(0, 0), [Vector2(0, 0), Vector2(0, 0)], [Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y))])
			for scene in spawned_scenes:
				scene.add_to_group("rl_entity")
		
		for entity_scene_filepath in rl_l_current_level_collectible_filepath:
			var spawned_scenes : Array = await Globals.spawn_scenes(self, entity_scene_filepath, 1, Vector2(0, 0), -1, Color(0, 0, 0, 0), Vector2(1, 1) * randf_range(0.0, 0.25) + Vector2(0.1, 0.1) * rarity, 10, [], [], Vector2(0, 0), [Vector2(0, 0), Vector2(0, 0)], [Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y))])
			for scene in spawned_scenes:
					scene.add_to_group("rl_entity")
		
		for entity_scene_filepath in rl_l_current_level_box_filepath:
			var spawned_scenes : Array = await Globals.spawn_scenes(self, entity_scene_filepath, 1, Vector2(0, 0), -1, Color(0, 0, 0, 0), Vector2(1, 1) * randf_range(0.0, 0.25) + Vector2(0.1, 0.1) * rarity, 10, [], [], Vector2(0, 0), [Vector2(0, 0), Vector2(0, 0)], [Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y)), Vector2(randf_range(-level_size.x, level_size.x), randf_range(-level_size.y, level_size.y))])
			for scene in spawned_scenes:
				scene.add_to_group("rl_entity")


func set_triggers_camera(state : bool = true):
	for trigger in get_tree().get_nodes_in_group("trigger_camera"):
		trigger.active = state


func on_exit_activated():
	pass
	#level_finished = true


var line_active : bool = false
var line_start_pos : Vector2 = Vector2(-1, -1)
var line_end_pos : Vector2 = Vector2(-1, -1)

func spawn_line(f_start_pos : Vector2 = Vector2(-1, -1), f_end_pos : Vector2 = Vector2(-1, -1)):
	line_active = true
	line_start_pos = f_start_pos
	line_end_pos = f_end_pos
	queue_redraw()
