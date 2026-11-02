@tool
extends Control

@onready var container_tutorials: VBoxContainer = $container_tutorials


func _ready() -> void:
	modulate.a = 1.0
	
	for node in get_tree().get_nodes_in_group("menu_select_tutorial"):
		if node != self : node.queue_free() ; print("deleted")
	
	#reparent(get_tree().get_root())

func _physics_process(delta: float) -> void:
	pass


func start_tutorial(tutorial_id : String):
	print("adding a tutorial cutscene manager")
	var cutscene_manager : Node = preload("res://Other/Editor Tools/Tutorial/cutscene_manager.tscn").instantiate()
	
	if tutorial_id == "level_edit":
		cutscene_manager.message1 = "Hello! So you want to try creating your own levels? Go off king/queen, just make sure to follow this [anim_rotate_away_up_right]simple tutorial[/]!"
		cutscene_manager.target_pos1 = Vector2(0, 0)
		cutscene_manager.focus_speed1 = 1.0
		cutscene_manager.focus_zoom1 = 1.0
		cutscene_manager.await_signal_name1 = "none"
		
		cutscene_manager.message2 = "What you gotta do first, is find the [anim_loop_up_down_slight]empty[/] level file. Try typing in 'empty.tscn' in the search panel over here. Right click on it and click 'duplicate' and set the name to whatever. Then double-click on it to open your new level template."
		cutscene_manager.target_pos2 = Vector2(-770, 250)
		cutscene_manager.focus_speed2 = 2
		cutscene_manager.focus_zoom2 = 0.5
		cutscene_manager.await_signal_name2 = "none"
		
		cutscene_manager.message3 = "So, the 'empty' level scene is not [anim_rotate_around_y_fade_out]actually[/] empty (shocker)... It has the basics like [anim_loop_up_down]tilesets[/] already. Make sure to switch the editor view to '2D', by using the panel at the very top of your screen (you wont ever need to use the '3D', Script', etc. ones by the way)."
		cutscene_manager.target_pos3 = Vector2(-400, -100)
		cutscene_manager.focus_speed3 = 1.0
		cutscene_manager.focus_zoom3 = 1.0
		cutscene_manager.await_signal_name3 = "none"
		
		cutscene_manager.message4 = "The [anim_loop_up_down_slight]tilesets[/] are the most important part of creating a level, because that's the main way of adding [anim_loop_scale]OBJECTS[/] to your level, be it [anim_loop_up_down]TILES[/], or [anim_loop_scale]ENTITIES.[/]"
		cutscene_manager.target_pos4 = Vector2(-600, -300)
		cutscene_manager.focus_speed4 = 1.0
		cutscene_manager.focus_zoom4 = 0.5
		cutscene_manager.await_signal_name4 = "none"
		
		cutscene_manager.message5 = "Now, try adding some TILES to your level! Click on the 'tileset_main' node in the top left corner here. With it, you can place various [anim_rotate_around_y_fade_out]TILES[/], inside the level. Most of these are just for decoration or collision purposes. Try placing some tiles right now, then [anim_rotate_away_up_right]test out your changes by pressing F6[/], or clicking the LAUNCH CURRENT SCENE button in the top right corner of your screen. If you dont see the tiles, remember to choose the correct bottom panel view, by pressing the 'TileMap' button in the middle bottom part of the screen."
		cutscene_manager.target_pos5 = Vector2(-500, -250)
		cutscene_manager.focus_speed5 = 2
		cutscene_manager.focus_zoom5 = 1.5
		cutscene_manager.await_signal_name5 = "none"
		
		cutscene_manager.message6 = "You can edit the level [anim_loop_scale]WHILE TESTING IT[/], and you can close the game at any time by pressing [anim_rotate_around_y_fade_out]F8[/], or the STOP PROJECT button in the top right. When you are ready to proceed, close the game (F8) and this time, click on the 'tileset_objects' node (top left)."
		cutscene_manager.target_pos6 = Vector2(600, -300)
		cutscene_manager.focus_speed6 = 0.25
		cutscene_manager.focus_zoom6 = 2.0
		cutscene_manager.await_signal_name6 = "none"
		
		cutscene_manager.message7 = "The 'tileset_objects' node, lets you place full-on [anim_loop_scale]SCENES[/] inside your level, which will mostly include [anim_fade_out_up]GAMEPLAY OBJECTS[/], like collectibles, enemies, boxes, special blocks, etc. These gameplay objects, are called [anim_rotate_away_up_right_fade_outENTITIES[/], try choosing an entity of any kind, and place it in your level! Remember that you need to press 'Q' or click on the mouse icon in the top left, to switch to the 'selection' mode (stupid and confusing...), and press 'D' or click on the pencil icon at the top of your TileMap panel window (middle bottom of your screen), to activate your BRUSH."
		cutscene_manager.target_pos7 = Vector2(-200, 200)
		cutscene_manager.focus_speed7 = 4
		cutscene_manager.focus_zoom7 = 1.0
		cutscene_manager.await_signal_name7 = "none"
		
		cutscene_manager.message8 = "Try testing your changes again! Press F6 while looking at the level you want to play. You can also press the 'Select Level Set' option in the game's menu, to see a list of your created levels. Good luck!"
		cutscene_manager.target_pos8 = Vector2(400, -200)
		cutscene_manager.focus_speed8 = 1.5
		cutscene_manager.focus_zoom8 = 1.25
		cutscene_manager.await_signal_name8 = "none"
	
	
	elif tutorial_id == "entity_edit":
		cutscene_manager.message1 = "Open any premade entity file, be it collectible, enemy, box, etc. and DUPLICATE it. After you have opened it, look at the right side of your screen, which houses the PROPERTY edit panel. Here you can adjust hundreds of entity properties to create anything you want! Save your newly made entity, then open 'tileset_objects', go to the TileSet panel (bottom of the screen) and add your entity to the tileset."
		cutscene_manager.target_pos1 = Vector2(150, 150)
		cutscene_manager.focus_speed1 = 1.0
		cutscene_manager.focus_zoom1 = 0.5
		cutscene_manager.await_signal_name1 = "none"
		
		cutscene_manager.message2 = "thanks for watching like and sub"
		cutscene_manager.target_pos2 = Vector2(0, 0)
		cutscene_manager.focus_speed2 = 1.0
		cutscene_manager.focus_zoom2 = 0.5
		cutscene_manager.await_signal_name2 = "none"
	
	elif tutorial_id == "level_edit_advanced":
		cutscene_manager.message1 = "just do it man, sheesh"
		cutscene_manager.target_pos1 = Vector2(0, -333)
		cutscene_manager.focus_speed1 = 1.0
		cutscene_manager.focus_zoom1 = 0.5
		cutscene_manager.await_signal_name1 = "none"
	
	print("added a tutorial cutscene manager")
	get_tree().get_root().add_child(cutscene_manager)
