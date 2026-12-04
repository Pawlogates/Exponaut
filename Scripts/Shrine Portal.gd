extends Area2D

@onready var animation_level_portal: AnimationPlayer = $animation_level_portal
@onready var portal_orb_up: AnimatedSprite2D = $portal_orb_up
@onready var portal_orb_down: AnimatedSprite2D = $portal_orb_down
@onready var sfx_manager: Node2D = $sfx_manager

var display_level_info : Node

var active = false
var entered = false

@export var level_id : String = "random"
var level_filePath : String = "none"
@export var particle_quantity = 25

@export var checkpoint_offset = Vector2(320, -64)

var cooldown_open_portal : float = 10.0

func _ready():
	Globals.refreshed1_0.connect(on_refreshed0_5)
	
	if level_id == "random":
		level_filePath = "res://Levels/" + Globals.get_files("res://Levels/", "rl_").pick_random()
	
	else:
		level_filePath = str("res://Levels/%s.tscn" % level_id)
	
	cooldown_open_portal = 7.5 + randf_range(0.01, 2.5)
	cooldown_open_portal -= 0.5 * Globals.player_level
	
	#if Globals.level_number == -1 : level_id = "DEBUG_7"
	
	await get_tree().create_timer(0.5, true).timeout
	
	#level_completionState = LevelTransition.get_node("%SaveData").get("state_" + level_id)
	#level_score = LevelTransition.get_node("%SaveData").get("score_" + level_id)
	
	for particle in particle_quantity:
		var portal_particle = Globals.scene_portal_particle.instantiate()
		portal_particle.position = Vector2(randf_range(-5000, 5000), randf_range(-5000, 5000))
		portal_particle.cooldown_death = cooldown_open_portal
		#portal_particle.modulate.b = randf_range(0.1, 1)
		add_child(portal_particle)
	
	if Globals.debug_mode : await get_tree().create_timer(2.5, false).timeout
	else : await get_tree().create_timer(cooldown_open_portal, false).timeout
	
	portal_open()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("alt"):
		active = true
	
	modulate.r = move_toward(modulate.r, 1, delta)
	modulate.g = move_toward(modulate.g, 1, delta)
	modulate.b = move_toward(modulate.b, 1, delta)


func _on_area_entered(area):
	if Globals.level_time_seconds < 10 and not (Globals.gameState_debug and Input.is_action_just_pressed("alt")) : return
	
	if not active and not (Globals.gameState_debug and Input.is_action_just_pressed("alt")):
		print("Entered a shrine portal but it was inactive.")
		return
	
	if not Globals.is_node_valid_player(area) : return
	if entered : return
	
	print("Entered an ACTIVE shrine portal")
	
	Globals.spawn_scenes(Globals.World, load("res://Other/Effects/teleport_beam_rotating_multiple.tscn"), 1, Globals.player_position, 10, Color(0, 0, 0, 0), Vector2(-0.9, -0.9))
	Globals.spawn_scenes(Globals.World, load("res://Other/Effects/teleport_beam_vertical.tscn"), 1, Globals.player_position, 10, Color(0, 0, 0, 0), Vector2(0, 0))
	
	Globals.set_pause(true)
	
	Globals.transition_next = 0
	entered = true
	print(str(level_filePath) + " is the file path of the level this portal is taking you to.")
	
	print("portal offset: ", checkpoint_offset)
	checkpoint_activated(checkpoint_offset)
	
	if Globals.gameState_roguelord:
		if not Globals.World.is_nexus:
			Globals.next_level_filepath = level_filePath
			Globals.change_main_scene(Globals.scene_biome_transition_items)
		
		else:
			Globals.change_main_scene(level_filePath)
	
	else:
		Globals.change_main_scene(level_filePath)

#func _physics_process(delta: float) -> void:
	#print(level_info)

func checkpoint_activated(pos_offset : Vector2 = Vector2(320, -64)):
	if Globals.World.level_type == "overworld":
		SaveData.save_levelState(Globals.level_id)
		var entered_direction : int
		if Globals.Player.velocity.x <= 0 : entered_direction = 1
		else : entered_direction = -1
		SaveData.save_playerData(true, position + Vector2(pos_offset.x * entered_direction, pos_offset.y)) # The argument affects whether or not the saved overworld position will also be updated.


#SAVE
func save():
	var save_dict = {
		"filename" : get_scene_file_path(),
		"parent" : get_parent().get_path(),
		"pos_x" : position.x,
		"pos_y" : position.y,
		"level_id" : level_id,
		"level_filepath" : level_filePath,
		"particle_quantity" : particle_quantity,
		
	}
	return save_dict
#SAVE END


func portal_open():
	if active : return
	active = true
	
	animation_level_portal.play("portal_open")
	sfx_manager.sfx_play(Globals.sfx_medium_effect1, 4, 1)
	
	display_level_info = load("res://Objects/object_level_info.tscn").instantiate()
	display_level_info.position = position
	display_level_info.position.y += -320
	display_level_info.level_filePath = level_filePath
	display_level_info.level_id = level_id
	Globals.World.add_child(display_level_info)
	
	animation_level_portal.speed_scale = 1
	portal_orb_up.speed_scale = 1
	portal_orb_down.speed_scale = 1


func on_refreshed0_5():
	if Input.is_action_pressed("attack_main"):
		if position.distance_to(Globals.player_position) < 100:
			animation_level_portal.speed_scale *= 1.5
			portal_orb_up.speed_scale *= 1.5
			portal_orb_down.speed_scale *= 1.5
			modulate = Color.RED
			sfx_manager.sfx_play(Globals.sfx_medium_effect2, randf_range(1.5, 2.0), randf_range(1.5, 2.0))
			await get_tree().create_timer(cooldown_open_portal / 4 + 1.0 * randf_range(0.75, 1.25), false).timeout
			portal_open()
