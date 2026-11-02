@tool
extends Node2D

func _ready() -> void:
	if Engine.is_editor_hint():
		var menu_select_tutorial : Node = preload("res://Other/Editor Tools/Tutorial/menu_select_tutorial.tscn").instantiate()
		get_tree().get_root().add_child(menu_select_tutorial)
	
	else:
		Globals.change_main_scene(Globals.scene_start_screen)
