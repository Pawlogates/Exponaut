extends CanvasLayer

@onready var HUD : Node
@onready var hud_display_messages : Node
@onready var hud_player_experience : Node
@onready var hud_player_health : Node
@onready var hud_player_abilities : Node

@onready var hud_combo_manager : Node
@onready var hud_score_display : Node

@onready var hud_level_time_display : Node

@onready var screen_color = $screen_color
@onready var animation_player = $AnimationPlayer

@onready var hint_debug_tools: Label = $debug_buttons/hint_debug_tools


func _ready():
	Globals.gameState_changed.connect(reassign_general)
	Globals.refreshed2_0.connect(on_refreshed2_0)
	
	reassign_general()
	await get_tree().create_timer(1.0, true).timeout
	reassign_general()
	
	if Globals.gameState_debug:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if is_instance_valid(screen_color) : screen_color.color.a = 0.0

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("0"):
		screen_color.visible = false
		reassign_general()


# Called from anywhere outside of this script. Example: animation("black_fade_in", 1.0, false, true)
func animation(anim_name : String = "black_fade_out", speed : float = 1.0, play_backwards : bool = false, await_finished : bool = true, delay : float = 0.25, await_delay : float = 0.25, transition_filepath : String = "none", transition_anim_speed : float = 1.0, transition_add_scale : Vector2 = Vector2(0, 0)):
	if Globals.gameState_debug : speed *= 2 ; transition_anim_speed *= 2
	if Globals.debug_hide_screen_transitions : speed *= 4 ; transition_anim_speed *= 4
	
	screen_color.visible = true
	
	animation_player.speed_scale = speed
	
	if delay : await get_tree().create_timer(delay, true).timeout
	
	if play_backwards:
		animation_player.play_backwards(str(anim_name))
	else:
		animation_player.play(str(anim_name))
	
	if transition_filepath != "none":
		var transition : Array = await Globals.spawn_scenes(self, transition_filepath)
		#if anim_name == "black_fade_out" : transition.scale.x = -1
		for node in transition:
			node.scale += transition_add_scale
			if transition_anim_speed != -1 : node.anim_speed = transition_anim_speed
	
	if await_finished : await animation_player.animation_finished
	
	if await_delay : await get_tree().create_timer(await_delay, true).timeout
	
	#screen_hide()


func reassign_general():
	HUD = get_tree().get_first_node_in_group("HUD")
	hud_display_messages = get_tree().get_first_node_in_group("display_messages")
	hud_player_health = get_tree().get_first_node_in_group("hud_player_health")
	hud_player_abilities = get_tree().get_first_node_in_group("hud_player_abilities")
	hud_player_experience = get_tree().get_first_node_in_group("hud_player_experience")
	
	hud_combo_manager = get_tree().get_first_node_in_group("combo_manager")
	hud_score_display = get_tree().get_first_node_in_group("score_display")
	
	hud_level_time_display = get_tree().get_first_node_in_group("hud_level_time_display")


func screen_black():
	animation_player.stop()
	screen_color.visible = true
	if is_instance_valid(screen_color) : screen_color.color = Color.BLACK # Using the "modulate" property on the full-screen object should be the last resort.

func screen_hide():
	animation_player.stop()
	screen_color.visible = false
	if is_instance_valid(screen_color) : screen_color.color = Color(1, 1, 1, 0)


func on_refreshed2_0():
	if Globals.debug_hide_screen_transitions:
		if is_instance_valid(screen_color) : screen_color.visible = false


func _on_hint_debug_tools_mouse_entered() -> void:
	if not Globals.gameState_justStarted:
		hint_debug_tools.visible = false
