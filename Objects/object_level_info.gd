extends Control

@onready var icon_level_completion_state: Node2D = $level_info/icon_level_completion_state
@onready var animation_level_info: AnimationPlayer = $animation_level_info
@onready var fill: ColorRect = $level_info/fill


@onready var label_level_info: Control = %level_info
@onready var label_level_rank: Label = %rank
@onready var label_level_score: Label = %score
@onready var label_level_name: Label = %name
@onready var label_unbeaten: Label = %unbeaten_label


var level_filePath : String = "res://Levels/debug.tscn"
var level_id : String = "random"

var level_info : Array

var shrineGem_portal_level_number = -1
var level_displayedName = "unassigned"
var topRankScore = -1
var level_completionState = -1
var level_score = -1

var level_rank = "D"
var level_rank_value = 1


func _ready() -> void:
	fill.modulate = Globals.l_color_all.pick_random()
	
	level_displayedName = level_filePath.replace(".tscn", "").replace("res://Levels/", "").replace(" ", "_")
		
	var level_displayedName_segmented = level_displayedName.split("_")
	level_displayedName = ""
	
	for segment in level_displayedName_segmented:
		segment[0] = segment[0].to_upper()
		level_displayedName += segment
		level_displayedName += " "
	
	if level_id != "random":
		if SaveData.get("info_"+level_id) == null : queue_free() ; return
		
		level_info = SaveData.get("info_"+level_id)
		shrineGem_portal_level_number = int(level_id.split("_")[-1])
		level_displayedName = SaveData.get("info_"+level_id)[0]
		topRankScore = SaveData.get("info_"+level_id)[4]
		level_completionState = SaveData.get("saved_"+level_id)[0]
		level_score = SaveData.get("saved_"+level_id)[1]
		level_rank = SaveData.calculate_rank_level(level_id)[0]
		
		print(level_rank)
		print(level_score)
		print(level_displayedName)
		
		await get_tree().create_timer(2.5, false).timeout
		
		%rank.text = str(level_rank)
		%score.text = str(level_score)
		%name.text = str(level_displayedName)
		
		if level_completionState == 0:
			pass
		elif level_completionState == 1:
			%icon_levelFinished.visible = true
			%unbeaten_label.visible = false
		elif level_completionState == 2:
			%icon_levelAllBigApplesCollected.visible = true
			%unbeaten_label.visible = false
		elif level_completionState == 3:
			%icon_levelAllCollectiblesCollected.visible = true
			%unbeaten_label.visible = false
	
	label_level_info.z_index += 10 * randi_range(1, 100)
	
	animation_level_info.play("fadeIn_info")


func _physics_process(delta: float) -> void:
	label_level_info.modulate.a = 1.0 / ((position + Vector2(0, 360)).distance_to(Globals.player_position) / 100)
	if label_level_info.modulate.a > 1.0 : label_level_info.modulate.a = 1.0
	z_index = -int(((position + Vector2(0, 360)).distance_to(Globals.player_position) / 10))
	%name.text = str(level_displayedName)
