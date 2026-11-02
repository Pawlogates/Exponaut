@tool
extends Control

@onready var character: RichTextLabel = $character
@onready var animation_general: AnimationPlayer = $character/animation_general
@onready var animation_gear: AnimationPlayer = $character/animation_gear
@onready var sfx: AudioStreamPlayer = $sfx
@onready var c_sfx: Timer = $cooldown_sfx
@onready var bg: ColorRect = $character/bg

@export var bg_simple = false
@export var bg_simple_color = Color("BLACK")

var character_text = "-"
var letter_x = 20
var letter_y = 40

var removable = false


# Code-based letter animation properties:
# Note: The "direction" type of properties will cause them to use "move_toward()" for changing their values, instead of "lerp()".

var anim_pos_start = Vector2(0, 0)
var anim_pos_target = Vector2(0, 0)
var anim_pos_speed = 1.0
var anim_pos_direction = Vector2(0, 0) # Moves in this direction.

var anim_opacity_start = 1.0
var anim_opacity_target = 1.0
var anim_opacity_speed = 0.01
var anim_opacity_direction = 0

var anim_scale_start = 1.0
var anim_scale_target = 1.0
var anim_scale_speed = 0.01
var anim_scale_direction = 0

var anim_rotation_start = 0.0
var anim_rotation_target = 0.0
var anim_rotation_speed = 10
var anim_rotation_direction = 0

var cooldown_sfx : float = 0.1


var rolled_opacity_multiplier = randf_range(0.25, 4)
var rolled_rotation = randi_range(-720, 720)
var rolled_pivot_offset = Vector2(randi_range(-1000, 1000), randi_range(-1000, 1000))


var bg_base_pos = Vector2(0, 0)
var bg_base_scale = Vector2(1, 1)

func _ready() -> void:
	if character.text == "-":
		character.text = character_text
	
	modulate.a = 1
	visible = true
	
	bg.scale = bg_base_scale
	bg.position = bg_base_pos
	bg.size = Vector2(letter_x, letter_y)
	
	if Engine.is_editor_hint():
		bg.scale *= 1.5
		bg.position.x -= 6
		bg.position.y -= 10
	
	if bg_simple:
		if not Engine.is_editor_hint() : Globals.dm("Made a Text Manager Character's simple background visible.", "GREEN")
		
		bg.visible = true
		bg.color = bg_simple_color
		#call_deferred("adjust_bg_size") # why was it put here?
	
	else:
		if not Engine.is_editor_hint():
			if not Globals.debug_mode:
				Globals.dm("Deleted a Text Manager Character's simple background.", "RED")
				bg.queue_free()
	
	if is_inside_tree() : await get_tree().create_timer(0.05, true).timeout
	
	visible = true
	
	if cooldown_sfx < 2.5:
		c_sfx.wait_time = cooldown_sfx
		c_sfx.wait_time += randf_range(-0.1, 0.1)
		if cooldown_sfx and cooldown_sfx != -1.0:
			c_sfx.start()
	
	if is_inside_tree() : await get_tree().create_timer(0.5, true).timeout
	
	if not theme:
		pass
		#if character.text.is_valid_int():
			#custom_minimum_size.x = 24
			#character.theme = load("res://Other/Themes/text_score_display.tres")
	else:
		character.theme = theme
		character.position += Vector2(4, 8)
		character["theme_override_font_sizes/normal_font_size"] = 28
		custom_minimum_size.x = 20
	
	if not Engine.is_editor_hint():
		if Globals.debug_mode : bg.color = Globals.l_color_all.pick_random()
	
	#if character.text == "m" or character.text == "C":
		#custom_minimum_size.x = 28
	#elif character.text == "w":
		#custom_minimum_size.x = 26
	#elif character.text == "i" or character.text == "h" or character.text == "t" or character.text == "I" or character.text == "." or character.text == "," or character.text == ":" or character.text == "-":
		#custom_minimum_size.x = 180
	#elif character.text == "M" or character.text == "O" or character.text == "W":
		#custom_minimum_size.x = 34
	#elif character.text == "H" or character.text == "Q" or character.text == "S" or character.text == "L":
		#custom_minimum_size.x = 24
	#elif character.text == "N" or character.text == "R" or character.text == "G" or character.text == "E":
		#custom_minimum_size.x = 28
	#elif character.text == "X" or character.text == "G":
		#custom_minimum_size.x = 26
	#elif character.text == "D" or character.text == "U" or character.text == "A":
		#custom_minimum_size.x = 28
	#elif character.text == "T" or character.text == "F" or character.text == "P" or character.text == "K" or character.text == "Y" or character.text == "V":
		#custom_minimum_size.x = 14
	
	#if not character["theme_override_font_sizes/normal_font_size"] == 46 and not character.text.is_valid_int():
	
	if character.text in ["i", "t", "l", "f"] : custom_minimum_size.x = 10
	elif character.text in ["d", "k", "a", "c", "g", "p", "s", "h", "u"] : custom_minimum_size.x = 12
	elif character.text in ["e", "o", "v", "!", "?", "/"] : custom_minimum_size.x = 14
	elif character.text in ["n", "y", "H"] : custom_minimum_size.x = 16
	elif character.text in ["w", "m", "W", "M", "O", "H", "N", "S", "P", "L", "A", "G"] : custom_minimum_size.x = 18
	
	if character.text.is_valid_int():
		custom_minimum_size.x = 20
	
	#custom_minimum_size.y = 28
	#custom_maximum_size.y = 28

func _process(delta: float) -> void:
	#if not Engine.is_editor_hint():
	
	#print(character.text, " ", character_text)
	
	if removable:
		character.modulate.a = move_toward(character.modulate.a, 0, delta * 2)
		character.rotation_degrees = move_toward(character.rotation_degrees, rolled_rotation, delta * 10)
		character.pivot_offset.x = move_toward(character.pivot_offset.x, rolled_pivot_offset.x, delta * 10)
		character.pivot_offset.y = move_toward(character.pivot_offset.y, rolled_pivot_offset.y, delta * 10)


func _on_cooldown_sfx_timeout() -> void:
	sfx.volume_linear = randf_range(0.1, 0.5)
	sfx.pitch_scale = randf_range(0.85, 1.15)
	sfx.play()


func adjust_bg_size():
	bg.size.x *= 2
