extends Node2D

@onready var text_manager: Control = $text_manager
@onready var animation_all: AnimationPlayer = $animation_all


var message_text : String = "none"
var add_position : Vector2 = Vector2(0, 0)
var add_scale : Vector2 = Vector2(0, 0)
var message_anim_speed : float = 1.0


func _ready() -> void:
	z_index += randi_range(0, 100)
	
	text_manager.position += add_position
	text_manager.scale += add_scale
	text_manager.text_font_size = randi_range(16, 24)
	
	if message_text != "none":
		#text_manager.text_full = "[anim_rotate_away_up_right]" + message_text
		#text_manager.create_message()
		
		text_manager.message("[anim_rotate_away_up_right]" + message_text, message_anim_speed, 0.05)
	
	animation_all.speed_scale = message_anim_speed / 2
	animation_all.play("general/appear_move_up_slow")
	
	if is_inside_tree() : await get_tree().create_timer(15, true).timeout
	
	queue_free()
