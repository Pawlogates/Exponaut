@tool
extends Control


@onready var c_create_message: Timer = $cooldown_create_message

@onready var row1: HBoxContainer = $row1
@onready var row2: HBoxContainer = $row2
@onready var row3: HBoxContainer = $row3
@onready var row4: HBoxContainer = $row4
@onready var row5: HBoxContainer = $row5
@onready var row6: HBoxContainer = $row6
@onready var row7: HBoxContainer = $row7
@onready var row8: HBoxContainer = $row8
@onready var row9: HBoxContainer = $row9
@onready var row10: HBoxContainer = $row10


@export var text_full = "none" # This is the main text property which should be targeted when instantiating this scene.
@export var text_alignment = 0
@export var text_animation_sync = true
@export var text_font_size : int = 32

@export var cooldown_next_character : float = 0.05
@export var cooldown_remove_message : float = -1.0
@export var cooldown_create_message : float = 0.25

@export var character_anim_speed_scale : float = 1.0
@export var character_anim_backwards : bool = false
@export var text_animation_add_offset : float = -1.0

@export var character_bg_simple = false
@export var character_bg_simple_color = Color("BLACK")

@export var character_theme : Theme = preload("res://Other/Themes/basic.tres")

@export var text_offset = Vector2(0, 0)


var number_messages_created : int = 0

var text_visible = "none"

var letter_x = 20
var letter_y = 20

var character_id = 0
var current_row_number : int = 1

var sfx_limit = 0


func _ready() -> void:
	if not Engine.is_editor_hint() : Globals.message_debug("Connecting debug signal 1 to a Text Manager, with the target function being 'create_message'.")
	if not Engine.is_editor_hint() : Globals.debug1.connect(debug_create_message)
	
	sfx_limit = 0
	
	if text_alignment : $row1.alignment = text_alignment
	
	if text_full != "none":
		await create_message(text_full) # This rarely if ever actually executes. Most of the time, the "create_message()" function is requested by the node instantiating the Text Manager.
	
	if cooldown_remove_message != -1.0: # It should only ever be equal to "0" if the message consists of a single visible character, otherwise the text is not ready for this delay.
		if cooldown_remove_message != 0.0 : await get_tree().create_timer(cooldown_remove_message, true).timeout
		
		for character in $row1.get_children():
			character.removable = true
			character.animation_general.stop()
			await get_tree().create_timer(clamp(cooldown_next_character, 0.01, 0.25), true).timeout
		
	await get_tree().create_timer(0.5, true).timeout
	
	position += text_offset
	
	#await get_tree().create_timer(4, true).timeout
	#
	#queue_free()

func _physics_process(delta: float) -> void:
	pass
	#z_index += 1


#func _physics_process(delta: float) -> void:
	#pass


var current_character_is_rule_name = false
var current_rule = "none"

func create_message(message : String = text_full):
	if message == "" : return
	if message == "none" : message = text_full
	#print(message)
	
	if "[anim" in message : text_animation_sync = false
	
	number_messages_created += 1
	var message_number = number_messages_created
	
	if cooldown_create_message != -1.0 and not cooldown_create_message == 0.0:
		if not Engine.is_editor_hint() : Globals.message_debug(str("Text Manager's message creation has been delayed by %s") % cooldown_create_message, 3)
		c_create_message.wait_time = cooldown_create_message
		c_create_message.start()
		await c_create_message.timeout
	
	if not Engine.is_editor_hint() : Globals.message_debug("Creating a message using a Text Manager... Message's FULL text: '%s'" % message)
	
	for node in $row1.get_children():
		node.queue_free()
	
	character_id = 0
	
	for character in message:
		
		# Used to prevent message text from leaking into other messages if they were requested before the previous one had finished being generated.
		if number_messages_created != message_number:
			for node in $row1.get_children():
				node.queue_free()
			
			return
		
		if current_character_is_rule_name:
			current_rule += character
			
			if character == "]" : current_character_is_rule_name = false
			continue
		
		if character == "[": # Rule starting point.
			current_rule = ""
			current_character_is_rule_name = true
			current_rule += character
			continue
		
		add_letter(character)
		
		if character in [",", ".", "!", "?"] : await get_tree().create_timer(1.0, true).timeout
		
		if current_rule == "[anim_fade_out_up]" or current_rule == "[/]" or current_rule == "":
			if not Engine.is_editor_hint() : Globals.message_debug("A specific rule is causing a text container letter to delay the spawn of the rest.")
		
		if is_inside_tree():
			if cooldown_next_character != -1.0:
				await get_tree().create_timer(cooldown_next_character, true).timeout


func add_letter(character):
	var letter : Node
	if not Engine.is_editor_hint():
		letter = Globals.scene_text_manager_character.instantiate()
	else:
		letter = preload("res://Other/Editor Tools/Text Manager/character_tool.tscn").instantiate()
	
	letter.bg_simple = character_bg_simple
	letter.bg_simple_color = character_bg_simple_color
	if character_theme != load("res://Other/Themes/basic.tres"):
		letter.theme = character_theme
	
	if character_id >= (64 * current_row_number) and character == " ":
		current_row_number += 1
		if current_row_number >= 6 : position.y -= 48
		await get_tree().create_timer(1.0, true).timeout
	
	get_node("row" + str(current_row_number)).add_child(letter)
	
	if not cooldown_next_character or cooldown_next_character == -1.0:
		letter.cooldown_sfx += randf_range(-0.5, 25.0)
	
	if is_instance_valid(letter.character):
		letter.character.text = str(character)
		print(str(character))
		letter.character["theme_override_font_sizes/normal_font_size"] = text_font_size
	
	if text_font_size < 24:
		letter.custom_minimum_size *= text_font_size / (24 / 1.05)
	elif text_font_size < 12:
		letter.custom_minimum_size *= text_font_size / (24 / 1.1)
	else:
		letter.custom_minimum_size *= text_font_size / 24
	
	var list_anim_name_all : Array
	if Engine.is_editor_hint():
		list_anim_name_all = ["rotate_around_y_fade_out", "fade_out_up", "loop_scale", "loop_up_down", "loop_up_down_slight", "loop_right_left", "loop_right_left_x2", "loop_right_left_x4", "loop_right_left_x8", "reflect_straight", "rotate_away_up_right", "rotate_away_up_right_scale_up"] + ["rotate", "rotate_back", "rotate_back_in", "rotate_back_in", "rotate_forwardAndBack"]
	else:
		list_anim_name_all = Globals.l_animation_name_all + Globals.l_animation_name_general_all + Globals.l_animation_name_gear_all
	
	for anim_name in list_anim_name_all:
		if current_rule == str("[anim_%s]" % anim_name):
			
			if is_instance_valid(letter.character) and is_instance_valid(letter.animation_general):
				letter.animation_general.speed_scale = character_anim_speed_scale
				
				if letter.animation_general.has_animation(anim_name):
					if character_anim_backwards : letter.animation_general.play_backwards(anim_name)
					else : letter.animation_general.play(anim_name)
				
				elif letter.animation_gear.has_animation(anim_name):
					if character_anim_backwards : letter.animation_gear.play_backwards(anim_name)
					else : letter.animation_gear.play(anim_name)
	
	#if not current_rule == "[anim_fade_out_up]" and not current_rule == "[/]" and not current_rule == "":
	
	if is_instance_valid(letter):
		if is_instance_valid(letter.animation_general):
			if text_animation_sync:
				letter.animation_general.advance(float(character_id * character_anim_speed_scale) / 20) # 20
			
			if text_animation_add_offset != -1.0:
				letter.animation_general.advance(text_animation_add_offset)
			
		#if sfx_limit <= 0:
			#letter.cooldown_sfx.wait_time = float(character_id) / 20
			#letter.cooldown_sfx.start()
			
			#sfx_limit = 5 + randi_range(0, 4)
		
			if sfx_limit <= 0:
				letter.sfx.play()
				
				sfx_limit = 10 + randi_range(-10, 20)
	
	
	character_id += 1
	sfx_limit -= 1


func debug_create_message():
	if not debug_available : return
	
	create_message()
	
	debug_available = false
	$cooldown_debug_available.start()


var debug_available = true

func _on_cooldown_debug_available_timeout() -> void:
	debug_available = true


func message(new_text_full : String = "none", new_text_alignment : int = -1, new_text_animation_sync : bool = text_animation_sync, new_text_font_size : int = -1, new_cooldown_next_character : float = -1.0, new_cooldown_remove_message : float = -1.0, new_cooldown_create_message : float = -1.0, new_character_anim_speed_scale : float = -1.0, new_character_anim_backwards : bool = character_anim_backwards, new_text_animation_add_offset : float = -1.0, new_character_bg_simple : bool = character_bg_simple, new_character_bg_simple_color : Color = Color(-1, -1, -1, -1), new_text_offset = Vector2(-1, -1)):
	if new_text_full != "none" : text_full = new_text_full
	
	if new_text_alignment != -1 : text_alignment = new_text_alignment
	text_animation_sync = new_text_animation_sync
	if new_text_font_size != -1 : text_font_size = new_text_font_size
	
	if new_cooldown_next_character != -1 : cooldown_next_character = new_cooldown_next_character
	if new_cooldown_remove_message != -1 : cooldown_remove_message = new_cooldown_remove_message
	if new_cooldown_create_message != -1 : cooldown_create_message = new_cooldown_create_message
	
	if new_character_anim_speed_scale != -1 : character_anim_speed_scale = new_character_anim_speed_scale
	character_anim_backwards = new_character_anim_backwards
	if text_animation_add_offset != -1 : text_animation_add_offset = new_text_animation_add_offset
	
	character_bg_simple = new_character_bg_simple
	if new_character_bg_simple_color != Color(-1, -1, -1, -1) : character_bg_simple_color = new_character_bg_simple_color
	
	if new_text_offset.x != -1 : text_offset.x = new_text_offset.x
	if new_text_offset.y != -1 : text_offset.y = new_text_offset.y
	
	create_message()
	if not Engine.is_editor_hint() : Globals.message_debug("Text Manager message has been requested by a Button.")


func _on_cooldown_create_message_timeout() -> void:
	pass
