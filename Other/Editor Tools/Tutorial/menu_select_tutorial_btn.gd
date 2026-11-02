@tool
extends Control

@export var tutorial_id : String = "level_edit"
@export var tutorial_name : String = "How to create a new level?"
@export var bg_color : Color = Color(0.682, 0, 0, 0.396)
@export_file("*.png", "*.jpg") var icon_filepath = "res://Assets/Graphics/icons/on_floor_bounce.png"

@onready var btn_start_tutorial: Button = $btn_start_tutorial
@onready var icon: Sprite2D = $icon
@onready var bg: ColorRect = $bg


var is_ready : bool = false
var start_pos : Vector2 = Vector2(-1, -1)


func _ready() -> void:
	icon.texture = load(icon_filepath)
	bg.color = bg_color
	
	for node in get_children():
		if node is Button:
			node.text = tutorial_name
	
	await get_tree().create_timer(1.0, true).timeout
	
	if start_pos == Vector2(-1, -1) : start_pos = position
	
	is_ready = true

func _physics_process(delta: float) -> void:
	if not is_ready : return
	
	if focused : position = position.lerp(start_pos + Vector2(-64, 0), delta * 4)
	else : position = position.lerp(start_pos, delta * 2)


func _on_btn_start_tutorial_pressed() -> void:
	get_parent().get_parent().start_tutorial(tutorial_id)


var focused : bool = false

func _on_btn_start_tutorial_mouse_entered() -> void:
	focused = true

func _on_btn_start_tutorial_mouse_exited() -> void:
	focused = false
