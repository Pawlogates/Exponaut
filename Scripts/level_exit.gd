extends Node2D

var number_activated : int = 0
var active : bool = false

@onready var bg_animation_general: AnimationPlayer = $bg/animation_general2
@onready var bg_animation_gear: AnimationPlayer = $bg/animation_gear2
@onready var orbs_animation_general: AnimationPlayer = $bg/rotating_orbs/animation_general
@onready var orbs_animation_gear: AnimationPlayer = $bg/rotating_orbs/animation_gear

@onready var sfx_manager: Node2D = $sfx_manager

@export_enum("level_exit", "teleport", "teleport_level", "teleport_nexus", "door", "door_level") var type : String = "level_exit"


func _ready() -> void:
	add_to_group("level_object")
	
	bg_animation_general.speed_scale = randf_range(0.75, 1.25)
	bg_animation_gear.speed_scale = randf_range(0.75, 1.25)
	orbs_animation_general.speed_scale = randf_range(0.75, 1.25)
	orbs_animation_gear.speed_scale = randf_range(0.75, 1.25)
	
	await Globals.await_timer(4)
	
	active = true

func _on_area_entered(area):
	if not active : return
	if not area.is_in_group("player_hitbox") : return
	if Globals.node_exists("screen_results_level") : return
	#if Globals.World.level_finished : return
	#if Globals.World.exit_activated : return
	
	if number_activated : return
	number_activated += 1
	
	activate()

func _physics_process(delta: float) -> void:
	modulate.r = move_toward(modulate.r, 1.0, delta)
	modulate.g = move_toward(modulate.g, 1.0, delta)
	modulate.b = move_toward(modulate.b, 1.0, delta)

func spawn_entity_level_portal():
	Globals.spawn_scenes(Globals.World, load("res://Boxes/gem_level_portal.tscn"), 1, Globals.player_position + Vector2(randi_range(-128, 128), randi_range(-128, 128)), -1, Globals.l_color_all.pick_random(), Vector2(randi_range(-0.1, 0.1), randi_range(-0.1, 0.1)), 5, ["can_move", "start_animation", "health_value"], [true, "none", randi_range(1, 500)], Vector2(randi_range(-400, 400), randi_range(-1200, 200)))


func activate():
	if type == "level_exit":
		if Globals.gameState_roguelord:
			if Globals.next_level_filepath == "none":
				#Globals.change_main_scene(Globals.scene_biome_transition_items)
				if Globals.get_node_count("entity_level_portal") < 4 : spawn_entity_level_portal()
				
				if Globals.get_random_bool(25) : spawn_entity_level_portal()
				if Globals.get_random_bool(10) : spawn_entity_level_portal()
				if Globals.get_random_bool(5) : spawn_entity_level_portal()
				
				Globals.spawn_scenes(Globals.World, Globals.scene_particle_leaf, randi_range(0, 8), position)
				Globals.spawn_scenes(Globals.World, Globals.scene_particle_leaf2, randi_range(0, 8), position)
				Globals.spawn_scenes(Globals.World, Globals.scene_particle_special, randi_range(0, 8), position)
				Globals.spawn_scenes(Globals.World, Globals.scene_particle_star, randi_range(0, 4), position)
				
				var sfx_managers = await Globals.spawn_scenes(Globals.World, load("res://Other/Scenes/sfx_manager.tscn"), randi_range(1, 8), position, 4, Globals.l_color_all.pick_random(), Vector2(0, 0), 0)
				await Globals.await_timer(0.1)
				for sfx_manager in sfx_managers:
					sfx_manager.sfx_play(Globals.sfx_mysterious_loop1)
				
				queue_free()
			
			else:
				print(Globals.next_level_filepath)
				Globals.change_main_scene(Globals.next_level_filepath)
		
		else:
			Globals.level_finished.emit()
			Globals.exit_activated.emit()
	
	elif type == "teleport":
		pass
	elif type == "teleport_level":
		pass
	elif type == "teleport_nexus":
		Globals.change_main_scene(Globals.scene_starship_nexus)
	elif type == "door":
		pass
	elif type == "door_level":
		pass
