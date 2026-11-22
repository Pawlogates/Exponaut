extends Control

@onready var label_total_score: Label = $label_total_score
@onready var background: TextureRect = %background
@onready var label_info: Label = $label_info


var levelSet_id = Globals.levelSet_id

var levelSet_saved : Array # The saved (in the "SaveData" global node, and the "levelSet" save files) array of best results for each category achieved by the player.
var levelSet_info : Array
var levelSet_unlock : Array


# Called when the node enters the scene tree for the first time.
func _ready():
	Globals.gameState_start_screen = false
	Globals.gameState_levelSet_screen = true
	Globals.gameState_level = false
	Globals.gameState_tetronaut = false
	Globals.gameState_entityEditor = false
	Globals.gameState_memeMode = false
	Globals.gameState_changed.emit()
	
	Overlay.animation("black_fade_out", 1.0, false, false)
	
	if levelSet_id == "none":
		Globals.levelSet_id = "all"
		levelSet_id = "all"
	
	SaveData.load_levelSet(Globals.levelSet_id)
	
	if levelSet_id != "none" and levelSet_id != "all":
		levelSet_saved = SaveData.get("saved_" + levelSet_id)
		levelSet_info = SaveData.get("info_" + levelSet_id)
		levelSet_unlock = SaveData.get("unlock_" + levelSet_id)
		
		print(levelSet_info)
		background.texture = load(levelSet_info[5])
		
		label_total_score.text = str(int(SaveData.get_total_score(levelSet_id)))
	
	place_level_icons(levelSet_id)
	
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	await get_tree().create_timer(0.25, true).timeout
	
	if levelSet_id == "none":
		Globals.levelSet_id = "all"
		levelSet_id = "all"
	
	Globals.levelSet_loaded.emit()
	
	await get_tree().create_timer(1, true).timeout
	
	Globals.set_pause(false)
	
	await get_tree().create_timer(12, true).timeout
	
	if is_instance_valid(label_info) : label_info.queue_free()

#func _physics_process(delta: float) -> void:
	#pass


func place_level_icons(f_levelSet_id):
	if f_levelSet_id == "none":
		Globals.levelSet_id = "all"
		f_levelSet_id = "all"
	
	if f_levelSet_id == "all":
		for level_filename in Globals.get_files("res://Levels"):
			var level_icon = Globals.scene_levelSet_level_icon.instantiate()
			level_icon.level_number = -1
			level_icon.icon_level_filepath = "res://Levels/" + level_filename
			#print("res://Levels/" + level_filename)
			$level_icon_container.add_child(level_icon)
	
	else:
		for level_number in range(1, SaveData.get("info_" + f_levelSet_id)[1] + 1):
			var level_icon = Globals.scene_levelSet_level_icon.instantiate()
			level_icon.level_number = level_number
			$level_icon_container.add_child(level_icon)


func _on_btn_show_all_levels_pressed() -> void:
	for level_icon in get_tree().get_nodes_in_group("levelSet_level_icon"):
		level_icon.modulate.a = 0.25
