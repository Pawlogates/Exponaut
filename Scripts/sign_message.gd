extends StaticBody2D

var entered : bool = false
var active : bool = false

@onready var t_effect_inactive: Timer = $timer_effect_inactive


@export var message_text = "none"
@export var message_add_pos : Vector2 = Vector2(0, 0)

@export var anim_hide_cooldown : float = 8.0
@export var anim_speed_scale : float = 1.0

@export var pause_duration : float = 4.0

@export var camera_target_offset : Vector2 = Vector2(0, -64)
@export var camera_target_zoom : Vector2 = Vector2(3, 3)
@export var camera_target_rotation : float = 3.0
@export var camera_start_speed_multiplier : float = 0.01

@export var start_hidden : bool = true
@export var start_hidden_show_cooldown : float = 15.0
@export var start_hidden_trigger_size_multiplier : float = 12.0


var effect_active = true # Must be equal to "true" for the pause and camera-based effects to be triggered.


func _ready() -> void:
	if start_hidden : modulate.a = 0 ; $Area2D.scale *= start_hidden_trigger_size_multiplier

func _physics_process(delta: float) -> void:
	if active : modulate.a = move_toward(modulate.a, 1, delta)

func _on_area_2d_area_entered(area):
	if not Globals.is_node_valid_player(area) : return
	if Globals.Player.debug_movement : return
	if entered : return
	
	if not active:
		if start_hidden:
			set_active_after_cooldown()
			return
		else:
			active = true
	
	entered = true
	
	if not active : return
	
	if effect_active : Globals.message(str(message_text), pause_duration, message_add_pos, anim_hide_cooldown, anim_speed_scale, camera_target_offset + Globals.camera_add_offset, camera_target_zoom, camera_target_rotation, camera_start_speed_multiplier)
	else : Globals.message(str(message_text), 0.0, message_add_pos, anim_hide_cooldown, anim_speed_scale, camera_target_offset + Globals.camera_add_offset, camera_target_zoom, camera_target_rotation, camera_start_speed_multiplier)
	
	effect_active = false
	t_effect_inactive.start()
	
	if pause_duration > 0.0 : await get_tree().create_timer(10.0, true).timeout
	
	entered = false


func _on_timer_effect_inactive_timeout() -> void:
	effect_active = true

func set_active_after_cooldown():
	if entered : return
	await get_tree().create_timer(start_hidden_show_cooldown, true).timeout
	active = true
	$Area2D.scale = Vector2(1, 1)
