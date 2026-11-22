extends CanvasLayer

# Note: The "lv" stands for "visible layer", and "lh" stands for "hidden layer" (it's reversed on purpose, for naming consistency reasons).
@onready var lv_main : ParallaxLayer = $bg_main_B/layer
@onready var lv_front : ParallaxLayer = $bg_front_B/layer
@onready var lv_front2 : ParallaxLayer = $bg_front2_B/layer
@onready var lv_back : ParallaxLayer = $bg_back_B/layer
@onready var lv_back2 : ParallaxLayer = $bg_back2_B/layer

@onready var lh_main : ParallaxLayer = $bg_main_A/layer
@onready var lh_front : ParallaxLayer = $bg_front_A/layer
@onready var lh_front2 : ParallaxLayer = $bg_front2_A/layer
@onready var lh_back : ParallaxLayer = $bg_back_A/layer
@onready var lh_back2 : ParallaxLayer = $bg_back2_A/layer

# The "tv" stands for "visible texture".
# Before the first background transition is triggered, the layers are flipped.
# This is because it's a unique case where lv's are actually visible in the game when the transition starts.
@onready var tv_main : TextureRect = lv_main.get_child(0)
@onready var tv_front : TextureRect = lv_front.get_child(0)
@onready var tv_front2 : TextureRect = lv_front2.get_child(0)
@onready var tv_back : TextureRect = lv_back.get_child(0)
@onready var tv_back2 : TextureRect = lv_back2.get_child(0)

@onready var th_main : TextureRect = lh_main.get_child(0)
@onready var th_front : TextureRect = lh_front.get_child(0)
@onready var th_front2 : TextureRect = lh_front2.get_child(0)
@onready var th_back : TextureRect = lh_back.get_child(0)
@onready var th_back2 : TextureRect = lh_back2.get_child(0)

@onready var l_main_edge_top : ParallaxLayer = get_node_or_null("bg_main_edge_top/layer")
@onready var l_front_edge_top : ParallaxLayer = get_node_or_null("bg_front_edge_top/layer")
@onready var l_front2_edge_top : ParallaxLayer = get_node_or_null("bg_front2_edge_top/layer")
@onready var l_back_edge_top : ParallaxLayer = get_node_or_null("bg_back_edge_top/layer")
@onready var l_back2_edge_top : ParallaxLayer = get_node_or_null("bg_back2_edge_top/layer")

#@onready var t_main_edge_top : TextureRect = l_main_edge_top.get_child(0)
#@onready var t_front_edge_top : TextureRect = l_front_edge_top.get_child(0)
#@onready var t_front2_edge_top : TextureRect = l_front2_edge_top.get_child(0)
#@onready var t_back_edge_top : TextureRect = l_back_edge_top.get_child(0)
#@onready var t_back2_edge_top : TextureRect = l_back2_edge_top.get_child(0)

var currently_visible_id = "A"

var list_l_property_name = ["lv_main", "lv_front", "lv_front2", "lv_back", "lv_back2", "lh_main", "lh_front", "lh_front2", "lh_back", "lh_back2"]

var list_l_node_name = ["bg_main_A", "bg_front_A", "bg_front2_A", "bg_back_A", "bg_back2_A", "bg_main_B", "bg_front_B", "bg_front2_B", "bg_back_B", "bg_back2_B"]

var list_lv_property_name = ["lv_main", "lv_front", "lv_front2", "lv_back", "lv_back2"]
var list_lh_property_name = ["lh_main", "lh_front", "lh_front2", "lh_back", "lh_back2"]

var list_l_A_node_name = ["bg_main_A", "bg_front_A", "bg_front2_A", "bg_back_A", "bg_back2_A"]
var list_l_B_node_name = ["bg_main_B", "bg_front_B", "bg_front2_B", "bg_back_B", "bg_back2_B"]


# Opacity transition:
var transition_opacity_active = false

# Contents of a layer are not limited to only a texture, but it is supposed to be the main thing most of the time.
var lv_main_filepath = Globals.bg_main_filepath
var lv_front_filepath = Globals.bg_front_filepath
var lv_front2_filepath = Globals.bg_front2_filepath
var lv_back_filepath = Globals.bg_back_filepath
var lv_back2_filepath = Globals.bg_back2_filepath

var lh_main_filepath = Globals.bg_main_filepath
var lh_front_filepath = Globals.bg_front_filepath
var lh_front2_filepath = Globals.bg_front2_filepath
var lh_back_filepath = Globals.bg_back_filepath
var lh_back2_filepath = Globals.bg_back2_filepath

# The "l" stands for "layer", and refers to both visible and invisible layers.
var l_main_offset_target = Vector2(0, 0)
var l_front_offset_target = Vector2(0, 0)
var l_front2_offset_target = Vector2(0, 0)
var l_back_offset_target = Vector2(0, 0)
var l_back2_target = Vector2(0, 0)

# Color transition:
var transition_color_active = false

@export var l_main_modulate = Color(1, 1, 1, 1)
@export var l_front_modulate = Color(1, 1, 1, 1)
@export var l_front2_modulate = Color(1, 1, 1, 1)
@export var l_back_modulate = Color(1, 1, 1, 1)
@export var l_back2_modulate = Color(1, 1, 1, 1)


@onready var cooldown_check_fade: Timer = $cooldown_check_fade

var fade_multiplier : float = 0.5
var first_time : bool = true

# Not the case for now: # Note: If the filepath value is left as default ("bg_empty.png"), the layer will be deleted on "_ready()".
@onready var bg_main_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_edge_black.png"
@onready var bg_front_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"
@onready var bg_front2_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"
@onready var bg_back_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"
@onready var bg_back2_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"

@export var bg_main_repeat_y = false
@export var bg_front_repeat_y = false
@export var bg_front2_repeat_y = false
@export var bg_back_repeat_y = false
@export var bg_back2_repeat_y = true


@export var randomize_texture_filepath_all : bool = false

@export var layer_all_modulate : Color = Color(1, 1, 1, 1)
@export var layer_all_add_modulate : Color = Color(-0.5, -0.5, -0.5, 0)


# Called when the node enters the scene tree for the first time.
func _ready():
	Globals.trigger_bg_change_entered.connect(on_trigger_bg_change_entered)
	Globals.trigger_bg_move_entered.connect(on_trigger_bg_move_entered)
	Globals.bg_change_finished.connect(on_bg_change_finished)
	
	Globals.debug1.connect(debug_simplify)
	Globals.debug2.connect(debug_highlight_layers)
	Globals.debug3.connect(debug_toggle_fully)
	Globals.debug4.connect(debug_toggle_active)
	
	for layer_node_name in list_l_node_name:
		var bg_layer = get_node(layer_node_name)
		
		for node in bg_layer.get_child(0).get_children(): # texture node
			if node is TextureRect:
				#var previous_modulate : Color = node.modulate
				node.modulate = layer_all_modulate
				node.modulate += layer_all_add_modulate
				#node.modulate.a = previous_modulate.a
				
				if bg_layer.get_child(0).modulate.a <= 0.05:
					node.texture = null
					node.visible = false
					bg_layer.visible = false
		
		for node in bg_layer.get_child(0).get_child(0).get_children(): # debug label
			if node is Label:
				node.visible = false
	
	#fade_multiplier = 20.0
	
	for layer_node_name in list_l_A_node_name:
		var bg_layer = get_node(layer_node_name)
		bg_layer.visible = true
		bg_layer.offset.y = -960
	
	for layer_node_name in list_l_B_node_name:
		var bg_layer = get_node(layer_node_name)
		bg_layer.visible = true
		bg_layer.offset.y = -960
	
	$bg_back2_A.offset.y -= 200
	$bg_back2_B.offset.y -= 200
	
	await get_tree().create_timer(1.0, true).timeout
	
	#fade_multiplier = 1.0
	
	if randomize_texture_filepath_all:
		_on_cooldown_randomize_texture_filepath_timeout()
		#$cooldown_randomize_texture_filepath.start()
	
	await get_tree().create_timer(4.0, true).timeout
	
	for layer_node_name in list_l_node_name:
		var bg_layer = get_node(layer_node_name)
		for node in bg_layer.get_child(0).get_children(): # texture node
			if node is TextureRect:
				#var previous_modulate : Color = node.modulate
				node.modulate = layer_all_modulate
				node.modulate += layer_all_add_modulate
				#node.modulate.a = previous_modulate.a
				
				if bg_layer.get_child(0).modulate.a <= 0.05:
					node.texture = null
					node.visible = false
					bg_layer.visible = false


@onready var animation_fade: AnimationPlayer = %animation_fade
var bg_fade_active : bool = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	for layer_name in list_l_node_name:
		var node = get_node(layer_name + "/layer")
		node.rotation_degrees = lerp(node.rotation_degrees, 0.0, delta)
		node.modulate.r = lerp(node.modulate.r, 1.0, delta)
		node.modulate.g = lerp(node.modulate.g, 1.0, delta)
		node.modulate.b = lerp(node.modulate.b, 1.0, delta)
	
	#for f_layer in list_l_A_node_name:
		#get_node(f_layer).visible = true
	#for f_layer in list_l_B_node_name:
		#get_node(f_layer).visible = true
	
	if bg_fade_active:
		lv_main.modulate.a = move_toward(lv_main.modulate.a, 1.0, delta * fade_multiplier)
		lv_front.modulate.a = move_toward(lv_front.modulate.a, 1.0, delta * fade_multiplier)
		lv_front2.modulate.a = move_toward(lv_front2.modulate.a, 1.0, delta * fade_multiplier)
		lv_back.modulate.a = move_toward(lv_back.modulate.a, 1.0, delta * fade_multiplier)
		lv_back2.modulate.a = move_toward(lv_back2.modulate.a, 1.0, delta * fade_multiplier)
		
		lh_main.modulate.a = move_toward(lh_main.modulate.a, 0, delta * fade_multiplier)
		lh_front.modulate.a = move_toward(lh_front.modulate.a, 0, delta * fade_multiplier)
		lh_front2.modulate.a = move_toward(lh_front2.modulate.a, 0,delta * fade_multiplier)
		lh_back.modulate.a = move_toward(lh_back.modulate.a, 0, delta * fade_multiplier)
		lh_back2.modulate.a = move_toward(lh_back2.modulate.a, 0, delta * fade_multiplier)


signal bg_fade_finished

func on_trigger_bg_change_entered():
	if bg_fade_active : return
	
	toggle_layer_id()
	
	if is_inside_tree():
		for trigger in get_tree().get_nodes_in_group("trigger_bg_change"):
			trigger.modulate = Color.PURPLE
	
	if is_inside_tree() : await get_tree().create_timer(0.25, true).timeout
	if not is_inside_tree() : return
	bg_update_texture_filepath()
	bg_update_other()
	bg_fade_active = true
	for trigger in get_tree().get_nodes_in_group("trigger_bg_change"):
		trigger.modulate = Color.GREEN
	if is_inside_tree() : await get_tree().create_timer(4, true).timeout
	if not is_inside_tree() : return
	bg_fade_active = false
	for trigger in get_tree().get_nodes_in_group("trigger_bg_change"):
		trigger.modulate = Color.WHITE
	
	first_time = false
	
	if Globals.World.level_type == "debug":
		pass


func on_trigger_bg_move_entered():
	pass


func on_bg_change_finished():
	pass


func debug_highlight_layers():
	if not Globals.debug_mode : return
	
	if not debug_available : return
	debug_available = false
	$cooldown_debug_available.start()
	
	bg_fade_active = false
	
	for layer_name in list_l_node_name:
		var node = get_node(layer_name + "/layer")
		node.modulate = Color(1, 1, 1, 0.0)
	
	for layer_name in list_l_A_node_name:
		Globals.dm("Highlighting a background layer: " + layer_name)
		var node = get_node(layer_name + "/layer")
		node.modulate = Color.GREEN * 4
		await get_tree().create_timer(0.5, true).timeout
		node.modulate = Color(1, 1, 1, 0.0)
	
	for layer_name in list_l_B_node_name:
		Globals.dm("Highlighting a background layer: " + layer_name)
		var node = get_node(layer_name + "/layer")
		node.modulate = Color.RED * 4
		await get_tree().create_timer(0.5, true).timeout
		node.modulate = Color(1, 1, 1, 0.0)
	
	await get_tree().create_timer(1, true).timeout
	
	for layer_name in list_l_node_name:
		var bg_layer = get_node(layer_name + "/layer")
		bg_layer.modulate.a = 1.0
	
	bg_fade_active = true


var fully_active = false

func debug_toggle_fully():
	if not Globals.debug_mode : return
	
	if not debug_available : return
	debug_available = false
	$cooldown_debug_available.start()
	
	if fully_active:
		Globals.dm("Setting visibility of all Background layers to normal.", "RED")
		
		for layer_name in list_l_node_name:
			await get_tree().create_timer(0.1, true).timeout
			
			var node = get_node(layer_name + "/layer")
			node.z_index -= 100
		
		for layer_name in list_l_node_name:
			await get_tree().create_timer(0.1, true).timeout
			
			var node = get_node(layer_name)
			node.layer -= 100

	else:
		Globals.dm("Setting visibility of all Background layers to full", "GREEN")
		
		for layer_name in list_l_node_name:
			await get_tree().create_timer(0.1, true).timeout
			
			var node = get_node(layer_name + "/layer")
			node.z_index += 100
		
		for layer_name in list_l_node_name:
			await get_tree().create_timer(0.1, true).timeout
			
			var node = get_node(layer_name)
			node.layer += 100
	
	fully_active = Globals.opposite_bool(fully_active)


func toggle_layer_id():
	if first_time:
		return
	
	for layer_name in list_l_B_node_name:
		
		Globals.dm("Currently targeted layer_name: " + layer_name + ".", "YELLOW", 1)
		
		if currently_visible_id == "B":
			Globals.dm("Setting property '%s' to node '%s's layer." % [list_lv_property_name[list_l_B_node_name.find(layer_name)], get_node(layer_name + "/layer").get_parent().name], 2, 1)
			set(list_lv_property_name[list_l_B_node_name.find(layer_name)], get_node(layer_name + "/layer"))
		elif currently_visible_id == "A":
			Globals.dm("Setting property '%s' to node '%s's layer." % [list_lh_property_name[list_l_B_node_name.find(layer_name)], get_node(layer_name + "/layer").get_parent().name], 1, 1)
			set(list_lh_property_name[list_l_B_node_name.find(layer_name)], get_node(layer_name + "/layer"))
	
	
	for layer_name in list_l_A_node_name:
		
		Globals.dm("Currently targeted layer_name: " + layer_name + ".", "ORANGE", 1)
		
		if currently_visible_id == "A":
			Globals.dm("Setting property '%s' to node '%s's layer." % [list_lv_property_name[list_l_A_node_name.find(layer_name)], get_node(layer_name + "/layer").get_parent().name], 4, 1)
			set(list_lv_property_name[list_l_A_node_name.find(layer_name)], get_node(layer_name + "/layer"))
		elif currently_visible_id == "B":
			Globals.dm("Setting property '%s' to node '%s's layer." % [list_lh_property_name[list_l_A_node_name.find(layer_name)], get_node(layer_name + "/layer").get_parent().name], 3, 1)
			set(list_lh_property_name[list_l_A_node_name.find(layer_name)], get_node(layer_name + "/layer"))
	
	
	tv_main = lv_main.get_child(0) # The "tv" stands for "visible texture".
	tv_front = lv_front.get_child(0)
	tv_front2 = lv_front2.get_child(0)
	tv_back = lv_back.get_child(0)
	tv_back2 = lv_back2.get_child(0)
	
	th_main = lh_main.get_child(0)
	th_front = lh_front.get_child(0)
	th_front2 = lh_front2.get_child(0)
	th_back = lh_back.get_child(0)
	th_back2 = lh_back2.get_child(0)
	
	
	if currently_visible_id == "A" : currently_visible_id = "B"
	elif currently_visible_id == "B" : currently_visible_id = "A"


func bg_update_texture_filepath():
	if Globals.bg_main_filepath == null : return
	if not ResourceLoader.exists(Globals.bg_main_filepath) : return
	
	Globals.dm("Updating textures for all Background layers.", "LIME_GREEN")
	Globals.dm("Main layer's filepath: " + load(Globals.bg_main_filepath).get_path())
	
	lv_main_filepath = Globals.bg_main_filepath
	lv_front_filepath = Globals.bg_front_filepath
	lv_front2_filepath = Globals.bg_front2_filepath
	lv_back_filepath = Globals.bg_back_filepath
	lv_back2_filepath = Globals.bg_back2_filepath
	
	if first_time:
		for layer_name in list_l_B_node_name:
			var bg_layer = get_node(layer_name + "/layer")
			bg_layer.modulate.a = 0.0
		for layer_name in list_l_A_node_name:
			var bg_layer = get_node(layer_name + "/layer")
			bg_layer.modulate.a = 1.0
		
		tv_main.texture = load(lv_main_filepath)
		tv_front.texture = load(lv_front_filepath)
		tv_front2.texture = load(lv_front2_filepath)
		tv_back.texture = load(lv_back_filepath)
		tv_back2.texture = load(lv_back2_filepath)
		
		tv_main.texture = load(Globals.bg_main_filepath)
		tv_front.texture = load(Globals.bg_front_filepath)
		tv_front2.texture = load(Globals.bg_front2_filepath)
		tv_back.texture = load(Globals.bg_back_filepath)
		tv_back2.texture = load(Globals.bg_back2_filepath)
	
	else:
		tv_main.texture = load(lv_main_filepath)
		tv_front.texture = load(lv_front_filepath)
		tv_front2.texture = load(lv_front2_filepath)
		tv_back.texture = load(lv_back_filepath)
		tv_back2.texture = load(lv_back2_filepath)


var debug_available = true

func _on_cooldown_debug_available_timeout() -> void:
	debug_available = true


func _on_cooldown_check_fade_timeout() -> void:
	if lv_main.modulate.a == 0.0 or lv_main.modulate.a == 1.0:
		bg_fade_finished.emit()
	
	if lh_main.modulate.a == 0.0 or lh_main.modulate.a == 1.0:
		bg_fade_finished.emit()


func bg_update_other():
	bg_main_edge_top_filepath = Globals.bg_main_edge_top_filepath
	bg_front_edge_top_filepath = Globals.bg_front_edge_top_filepath
	bg_front2_edge_top_filepath = Globals.bg_front2_edge_top_filepath
	bg_back_edge_top_filepath = Globals.bg_back_edge_top_filepath
	bg_back2_edge_top_filepath = Globals.bg_back2_edge_top_filepath
	
	#t_main_edge_top.texture = load(bg_main_edge_top_filepath)
	#t_front_edge_top.texture = load(bg_front_edge_top_filepath)
	#t_front2_edge_top.texture = load(bg_front2_edge_top_filepath)
	#t_back_edge_top.texture = load(bg_back_edge_top_filepath)
	#t_back2_edge_top.texture = load(bg_back2_edge_top_filepath)
	
	
	bg_main_repeat_y = Globals.bg_main_repeat_y
	bg_front_repeat_y = Globals.bg_front_repeat_y
	bg_front2_repeat_y = Globals.bg_front2_repeat_y
	bg_back_repeat_y = Globals.bg_back_repeat_y
	bg_back2_repeat_y = Globals.bg_back2_repeat_y
	
	
	if bg_main_repeat_y : lv_main.motion_mirroring.y = 2160
	else : lv_main.motion_mirroring.y = 0
	if bg_front_repeat_y : lv_front.motion_mirroring.y = 2160
	else : lv_front.motion_mirroring.y = 0
	if bg_front2_repeat_y : lv_front2.motion_mirroring.y = 2160
	else : lv_front2.motion_mirroring.y = 0
	if bg_back_repeat_y : lv_back.motion_mirroring.y = 2160
	else : lv_back.motion_mirroring.y = 0
	if bg_back2_repeat_y : lv_back2.motion_mirroring.y = 2160
	else : lv_back2.motion_mirroring.y = 0


var debug_simplify_active : bool = false

func debug_simplify():
	if not Globals.debug_mode : return
	
	if not debug_simplify_active:
		bg_fade_active = false
		
		for layer_node_name in list_l_node_name:
			var bg_layer = get_node(layer_node_name)
			
			for node in bg_layer.get_child(0).get_child(0).get_children():
				if node is Label:
					node.visible = true
			
			bg_layer.visible = true
			bg_layer.layer += 201
			bg_layer.get_child(0).modulate = Color.WHITE
			
			bg_layer.get_child(0).get_child(0).texture = load("res://icon.png")
			bg_layer.get_child(0).get_child(0).expand_mode = 1
			bg_layer.get_child(0).get_child(0).stretch_mode = 3

		for layer_node_name in list_l_A_node_name:
			var bg_layer = get_node(layer_node_name)
			bg_layer.visible = true
			bg_layer.scroll_base_offset.y = -1240
			bg_layer.scroll_base_offset.x = -620
			
			bg_layer.get_child(0).get_child(0).get_child(0).text = layer_node_name
			bg_layer.get_child(0).get_child(0).self_modulate = Color.DARK_GOLDENROD

		for layer_node_name in list_l_B_node_name:
			var bg_layer = get_node(layer_node_name)
			bg_layer.visible = true
			bg_layer.scroll_base_offset.y = -1080
			bg_layer.scroll_base_offset.x = -540
			
			bg_layer.get_child(0).get_child(0).get_child(0).text = layer_node_name
			bg_layer.get_child(0).get_child(0).self_modulate = Color.DARK_SLATE_BLUE
	
	else:
		bg_fade_active = false
		
		for layer_node_name in list_l_node_name:
			var bg_layer = get_node(layer_node_name)
			
			for node in bg_layer.get_child(0).get_child(0).get_children():
				if node is Label:
					node.visible = false
			
			bg_layer.visible = true
			bg_layer.layer += -201
			bg_layer.get_child(0).modulate = Color.WHITE
			
			bg_layer.get_child(0).get_child(0).texture = load("res://icon.png")
			bg_layer.get_child(0).get_child(0).expand_mode = 1
			bg_layer.get_child(0).get_child(0).stretch_mode = 3

		for layer_node_name in list_l_A_node_name:
			var bg_layer = get_node(layer_node_name)
			bg_layer.visible = true
			bg_layer.scroll_base_offset.y = -1080
			
			bg_layer.get_child(0).get_child(0).get_child(0).text = layer_node_name
			bg_layer.get_child(0).get_child(0).self_modulate = Color.DARK_GOLDENROD

		for layer_node_name in list_l_B_node_name:
			var bg_layer = get_node(layer_node_name)
			bg_layer.visible = true
			bg_layer.scroll_base_offset.y = -1080
			
			bg_layer.get_child(0).get_child(0).get_child(0).text = layer_node_name
			bg_layer.get_child(0).get_child(0).self_modulate = Color.DARK_SLATE_BLUE
	
	debug_simplify_active = Globals.opposite_bool(debug_simplify_active)

func debug_toggle_active():
	if not Globals.debug_mode : return
	
	on_trigger_bg_change_entered()


var dirpath : String = Globals.d_backgrounds + "/"

func _on_cooldown_randomize_texture_filepath_timeout() -> void:
	fade_multiplier = randf_range(0.1, 0.5)
	$cooldown_randomize_texture_filepath.wait_time = randf_range(4, 60)
	#$cooldown_randomize_texture_filepath.start()
	
	if Globals.game_state_roguelord:
		Globals.bg_main_filepath = dirpath + Globals.get_files(Globals.d_backgrounds, Globals.World.overworld_level_id).pick_random()
		Globals.bg_front_filepath = dirpath + Globals.get_files(Globals.d_backgrounds, Globals.World.overworld_level_id).pick_random()
		Globals.bg_front2_filepath = dirpath + Globals.get_files(Globals.d_backgrounds, Globals.World.overworld_level_id).pick_random()
		Globals.bg_back_filepath = dirpath + Globals.get_files(Globals.d_backgrounds, Globals.World.overworld_level_id).pick_random()
		
		if Globals.World.overworld_level_id != "none":
			Globals.bg_back2_filepath = dirpath + Globals.get_files(Globals.d_backgrounds, "bg_" + Globals.World.overworld_level_id + "_sky.png").pick_random()
		else:
			Globals.bg_back2_filepath = dirpath + Globals.get_files(Globals.d_backgrounds).pick_random()
	
	# what is this?
	#handle_randomize()
	#
	#on_trigger_bg_change_entered()
	#
	#await get_tree().create_timer(3.0, true).timeout
	#
	#handle_randomize()
	#bg_fade_active = true

func handle_randomize():
	for r_bg_layer in list_lv_property_name:
		var bg_layer = get(r_bg_layer)
		var bg_texture = get(r_bg_layer).get_child(0)
		
		bg_layer.motion_offset.x = randi_range(-1200, 1200)
		bg_layer.motion_offset.y = -1080 + randi_range(-100, 50)
		bg_texture.flip_h = Globals.get_random_bool(50)
		if Globals.World.overworld_level_id != "none" : bg_texture.material = null
		else : if Globals.get_random_bool(50) : bg_texture.material = null
		bg_layer.modulate.a = randf_range(0.25, 1)
		bg_texture.modulate.a = randf_range(0.25, 1)
		
		if bg_texture.clip_contents:
			bg_layer.modulate.a = 1
			bg_texture.modulate.a = 1
			bg_texture.get_parent().motion_offset.y = -400

func on_player_melee_hit(add_rotation : float = 0.0):
	for layer_name in list_l_node_name:
		var node = get_node(layer_name + "/layer")
		node.rotation_degrees = add_rotation * randf_range(0.95, 1.05)
		node.modulate.r *= 0.85
		node.modulate.g *= 0.85
		node.modulate.b *= 0.85

func _on_cooldown_handle_hidden_timeout() -> void:
	handle_hidden()


func handle_hidden():
	for bg_node_name in list_l_node_name:
		if not is_instance_valid(get_node(bg_node_name)) : continue
		
		var bg = get_node(bg_node_name)
		var bg_layer = bg.get_child(0)
		
		for node in bg_layer.get_children():
			if node is TextureRect:
				if node.texture == load("res://Assets/Graphics/backgrounds/bg_empty.png"):
					node.texture = null
					node.visible = false
	
	for bg_node_name in list_l_node_name:
		var bg = get_node(bg_node_name)
		var bg_layer = bg.get_child(0)
		
		if bg_layer.modulate.a <= 0.05:
			bg.process_mode = 4
			bg_layer.process_mode = 4
			bg.visible = false
			bg_layer.visible = false
			
			for node in bg_layer.get_children():
				if node is TextureRect:
					node.texture = null
					node.visible = false
					node.process_mode = Node.PROCESS_MODE_DISABLED
		
		else:
			bg.process_mode = 0
			bg_layer.process_mode = 0
			bg.visible = true
			bg_layer.visible = true
			
			for node in bg_layer.get_children():
				if node is TextureRect:
					#node.texture = null
					node.process_mode = Node.PROCESS_MODE_INHERIT
					node.visible = true
