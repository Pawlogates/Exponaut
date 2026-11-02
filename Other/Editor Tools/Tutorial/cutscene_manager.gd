@tool
extends Node2D


var cutscene_overlay : Control
var window_size = Vector2(1920, 1080)

signal btn_continue_pressed


@export var message1 : String = "example message text"
@export var target_pos1 : Vector2 = Vector2(0, 0)
@export var focus_speed1 : float = 1.0
@export var focus_zoom1 : float = 0.5
@export var await_signal_name1 : String = "none"

@export var message2 : String = "another message"
@export var target_pos2 : Vector2 = Vector2(-300, -150)
@export var focus_speed2 : float = 2.0
@export var focus_zoom2 : float = 1.0
@export var await_signal_name2 : String = "none"

@export var message3 : String = "none"
@export var target_pos3 : Vector2 = Vector2(0, 0)
@export var focus_speed3 : float = 1.0
@export var focus_zoom3 : float = 1.0
@export var await_signal_name3 : String = "none"

@export var message4 : String = "none"
@export var target_pos4 : Vector2 = Vector2(0, 0)
@export var focus_speed4 : float = 1.0
@export var focus_zoom4 : float = 1.0
@export var await_signal_name4 : String = "none"

@export var message5 : String = "none"
@export var target_pos5 : Vector2 = Vector2(0, 0)
@export var focus_speed5 : float = 1.0
@export var focus_zoom5 : float = 1.0
@export var await_signal_name5 : String = "none"

@export var message6 : String = "none"
@export var target_pos6 : Vector2 = Vector2(0, 0)
@export var focus_speed6 : float = 1.0
@export var focus_zoom6 : float = 1.0
@export var await_signal_name6 : String = "none"

@export var message7 : String = "none"
@export var target_pos7 : Vector2 = Vector2(0, 0)
@export var focus_speed7 : float = 1.0
@export var focus_zoom7 : float = 1.0
@export var await_signal_name7 : String = "none"

@export var message8 : String = "none"
@export var target_pos8 : Vector2 = Vector2(0, 0)
@export var focus_speed8 : float = 1.0
@export var focus_zoom8 : float = 1.0
@export var await_signal_name8 : String = "none"

@export var message9 : String = "none"
@export var target_pos9 : Vector2 = Vector2(0, 0)
@export var focus_speed9 : float = 1.0
@export var focus_zoom9 : float = 1.0
@export var await_signal_name9 : String = "none"

@export var message10 : String = "none"
@export var target_pos10 : Vector2 = Vector2(0, 0)
@export var focus_speed10 : float = 1.0
@export var focus_zoom10 : float = 1.0
@export var await_signal_name10 : String = "none"


var cutscene_segment_info : Dictionary = {
	"message" : "example message",
	"target_pos" : Vector2(0, 0),
	"focus_speed" : 1.0,
	"focus_zoom" : 1.0,
	"await_signal_name" : "none"
}

var list_cutscene_segment_info : Array = [
	{
	"message" : "first message",
	"target_pos" : Vector2(0, 0),
	"focus_speed" : 1.0,
	"focus_zoom" : 1.0,
	"await_signal_name" : "none"
	},
	
	{
	"message" : "second message",
	"target_pos" : Vector2(0, 0),
	"focus_speed" : 1.0,
	"focus_zoom" : 1.0,
	"await_signal_name" : "none"
	}
]


func _ready() -> void:
	for node in get_tree().get_nodes_in_group("cutscene_manager"):
		if node != self : node.queue_free()
	
	for node in get_tree().get_nodes_in_group("cutscene"):
		node.queue_free()
	
	cutscene_overlay = Control.new()
	get_tree().get_root().add_child(cutscene_overlay)
	cutscene_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	InputMap.load_from_project_settings()
	
	cutscene_start()

func _process(delta: float) -> void:
	pass
	#if Input.is_action_just_pressed("LMB"):
		#LMB.emit()
	
	#if Input.is_action_just_pressed("shift"):
		#for cutscene in get_tree().get_nodes_in_group("cutscene"):
			#cutscene.queue_free()
	#
	#if Input.is_action_just_pressed("alt"):
		#cutscene_start()
	
	#if not randi_range(0, 1000):
		#cutscene_start()


func cutscene_start():
	cutscene_update()
	
	if is_instance_valid(get_tree().get_first_node_in_group("menu_select_tutorial")):
		get_tree().get_first_node_in_group("menu_select_tutorial").modulate.a = 0.1
	
	var current_cutscene_number : int = 0
	
	for cutscene_segment_info in list_cutscene_segment_info:
		
		current_cutscene_number += 1
		var cutscene_segment : Node = preload("res://Other/Editor Tools/Tutorial/cutscene_message_focus.tscn").instantiate()
		
		cutscene_segment.message = get("message" + str(current_cutscene_number))
		cutscene_segment.target_pos = get("target_pos" + str(current_cutscene_number))
		cutscene_segment.focus_speed = get("focus_speed" + str(current_cutscene_number))
		cutscene_segment.focus_zoom = get("focus_zoom" + str(current_cutscene_number))
		cutscene_segment.await_signal_name = get("await_signal_name" + str(current_cutscene_number))
		
		cutscene_segment.z_index = 101
		
		cutscene_overlay.add_child(cutscene_segment)
		
		cutscene_segment.position += Vector2(window_size.x / 2, window_size.y / 2)
		
		await btn_continue_pressed
		
		#await Globals.await_timer(1.0)
		
		#Globals.get(cutscene_segment.await_signal_name).connect()
		#await Globals.get(cutscene_segment.await_signal_name)
		
		cutscene_segment.queue_free()
	
	if is_instance_valid(get_tree().get_first_node_in_group("menu_select_tutorial")):
		get_tree().get_first_node_in_group("menu_select_tutorial").modulate.a = 1
	
	queue_free()

func cutscene_update():
	list_cutscene_segment_info = []
	
	for x in range(1, 11):
		if get("message" + str(x)) != "none":
			
			cutscene_segment_info = {
				"message" : get("message" + str(x)),
				"target_pos" : get("target_pos" + str(x)),
				"focus_speed" : get("focus_speed" + str(x)),
				"focus_zoom" : get("focus_zoom" + str(x)),
				"await_signal_name" : get("await_signal_name" + str(x))
				}
			
			list_cutscene_segment_info.append(cutscene_segment_info)
