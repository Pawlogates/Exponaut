@tool
extends Node2D

@onready var message_main: Control = $message_main
@onready var animation_cutscene: AnimationPlayer = $animation_cutscene
@onready var focus: Node2D = $focus_root/focus
@onready var focus_root: Node2D = $focus_root
@onready var bg_shadow: Control = $bg_shadow


var message : String = "[anim_fade_in_down]example message[anim_rotate_around_y_fade_out]123456789"
var target_pos : Vector2 = Vector2(0, 0)
var focus_speed : float = 1.0
var focus_zoom : float = 1.0
var await_signal_name : String = "LMB"

var is_ready : bool = false


func _ready() -> void:
	message_main.cooldown_next_character = 0.025
	
	position = target_pos
	message_main.position -= target_pos * 0.66
	bg_shadow.position -= target_pos * 0.66
	animation_cutscene.speed_scale = focus_speed
	animation_cutscene.play("zoom_in_fade_in")
	focus.visible = true
	focus_root.scale *= focus_zoom
	
	message_main.text_full = message
	message_main.create_message()
	
	await get_tree().create_timer(1.0, true).timeout
	
	is_ready = true

func _physics_process(delta: float) -> void:
	if not is_ready : return
	
	if Input.is_action_just_pressed("LMB"):
		message_main.cooldown_next_character /= 2
		if message_main.cooldown_next_character < 0.005:
			message_main.cooldown_next_character = -1.0
	
	if Input.is_action_just_pressed("0"):
		if message_main.cooldown_next_character < 0.005:
			queue_free()


func _on_btn_continue_pressed() -> void:
	if is_instance_valid(get_tree().get_first_node_in_group("cutscene_manager")):
		get_tree().get_first_node_in_group("cutscene_manager").btn_continue_pressed.emit()
	
	queue_free()
