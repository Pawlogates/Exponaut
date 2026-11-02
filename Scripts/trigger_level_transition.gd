extends Area2D

var active = false # Used to prevent transitioning right after being loaded into a level.
var entered = false # Each transition can only be entered once before changing the loaded level.
#var enabled = true # Whether or not the transition should be one-way. unused?

@export_file("*.tscn") var target_level_filepath : String = "none"
@export var transition_next = -1
@export var transition_pos_offset = Vector2(0, 0)
@export var valid_target : bool = true
@export var camera_effect_direction : Vector2 = Vector2(0, 0)


func _ready() -> void:
	if valid_target : add_to_group("level_transition" + str(transition_next))


func _on_area_entered(area):
	if not Globals.is_node_valid_player(area) : return
	if target_level_filepath == "none" : return
	if not active or entered : return
	entered = true
	
	var target_level : PackedScene = load(target_level_filepath)
	
	Globals.transition_triggered = true
	SaveData.save_playerData(false)
	print(target_level)
	Globals.change_main_scene(target_level)
	
	Globals.dm("Player has entered a level transition leading to: " + str(target_level_filepath))
	
	Globals.transition_next = transition_next


func _on_area_exited(_area):
	await Globals.await_timer(1.0)
	active = true

func _on_timer_timeout():
	active = true
