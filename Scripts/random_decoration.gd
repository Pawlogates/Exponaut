extends Node2D

@onready var square : ColorRect = get_node_or_null("square")
@onready var back : Sprite2D = get_node_or_null("back")
@onready var front : ColorRect = get_node_or_null("front")

@onready var container_decoration : Node2D = get_node_or_null("container_decoration")
@onready var container_orb_shadow : Node2D = get_node_or_null("container_orb_shadow")
@onready var container_rectangle : Node2D = get_node_or_null("container_rectangle")

@onready var debug_marker : ColorRect =get_node("debug_marker")


@export_enum("dirt", "stone", "wood", "brick") var deco_type : String = "dirt"
@export_enum("main", "bg", "bg2", "fg", "fg2") var deco_layer : String = "main"

@export var scene_deco_part = preload("res://Other/Scenes/Random Decoration/random_decoration_part.tscn")
@export var deco_amount = 4
@export var deco_skip_chance = 0
@export var spread_position = true
@export var deco_spread = 16
@export var make_black = true

var times_decoration_created : int = 0

var unique_number : int = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if deco_layer == "bg" : if Globals.get_random_bool(90) : queue_free()
	if is_instance_valid(debug_marker) : debug_marker.queue_free()
	
	await get_tree().create_timer(randf_range(0.01, 1.0), true).timeout
	
	unique_number = randi_range(0, 9999)
	
	Globals.refreshed4_0.connect(on_refreshed4_0)
	
	add_to_group("level_object")
	var scan_always_active : Node = preload("res://Other/Scenes/scan_always_active.tscn").instantiate()
	add_child(scan_always_active)
	
	#if Globals.get_random_bool(50):
	#await Globals.await_timer(randf_range(0.05, 0.5))
	
	decoration_create()

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(_delta: float) -> void:
	#pass

func spawn_glow_shadow():
	if Globals.get_random_bool(2) : return
	Globals.spawn_scenes(container_decoration, load("res://Objects/Decorations/glow_shadow_orb_heavy.tscn"), 1, Vector2(randi_range(0, 0), randi_range(0, 0)), -1, Color(0, 0, 0, 0), Vector2(randf_range(-1, 1), randf_range(-1, 1)), 1, ["energy", "rotation_degrees"], [randf_range(0.0, 1.0), randf_range(-10, 10)], Vector2(0, 0), [Vector2(0, 0), Vector2(0, 0)], [Vector2(0, 0), Vector2(0, 0)], [Vector2(0, 0), Vector2(0, 0)], false)


func decoration_create():
	if times_decoration_created : return
	times_decoration_created += 1
	
	if deco_layer == "main":
		if not is_instance_valid(container_orb_shadow):
			var new_container_orb_shadow : Node = load("res://Other/Scenes/Random Decoration/container_orb_shadow.tscn").instantiate()
			add_child(new_container_orb_shadow)
			container_orb_shadow = new_container_orb_shadow
		
		await get_tree().create_timer(randf_range(0.01, 1.0), true).timeout
		
		
		if not is_instance_valid(container_rectangle):
			var new_container_rectangle : Node = load("res://Other/Scenes/Random Decoration/container_rectangle.tscn").instantiate()
			add_child(new_container_rectangle)
			container_rectangle = new_container_rectangle
		
		if Globals.get_random_bool(1) : Globals.spawn_scenes(container_decoration, load("res://Objects/Decorations/decoration_gear_random_type_tiny.tscn"), 1, Vector2(randi_range(-64, 64), randi_range(-32, 64)), -1)
		
		#if is_instance_valid(back):
			#back.queue_free()
		#if is_instance_valid(front):
			#front.modulate.a = 1
	
	# hack below
	if is_instance_valid(back):
		var sprite_texture_rect : Array = [-1, -1, 32, 32]
		
		if deco_type == "brick":
			sprite_texture_rect[1] = 9
			if Globals.get_random_bool(10) : sprite_texture_rect[0] = randi_range(0, 7)
			else : sprite_texture_rect[0] = 0
		
		elif deco_type == "dirt":
			sprite_texture_rect[1] = randi_range(0, 2)
		
			if sprite_texture_rect[1] == 0:
				if Globals.get_random_bool(50):
					sprite_texture_rect[0] = 0
					sprite_texture_rect[1] = 0
				else:
					sprite_texture_rect[0] = randi_range(0, 3)
					
					if sprite_texture_rect[1] == 1:
						sprite_texture_rect[0] = randi_range(0, 2)
					elif sprite_texture_rect[1] == 2:
						sprite_texture_rect[0] = randi_range(0, 1)
			else:
				sprite_texture_rect[0] = 0
		
		back.region_rect = Rect2(32 * sprite_texture_rect[0], 32 * sprite_texture_rect[1], sprite_texture_rect[2], sprite_texture_rect[3])
	
	
	if is_instance_valid(container_orb_shadow):
		for orb_shadow in container_orb_shadow.get_children():
			if Globals.random_bool(1, 3) : orb_shadow.queue_free()
	
	if is_instance_valid(container_rectangle):
		for orb_shadow in container_rectangle.get_children():
			if Globals.random_bool(3, 1) : orb_shadow.queue_free()
	
	var f_deco_amount : int = deco_amount
	
	while f_deco_amount > 0:
		f_deco_amount -= 1
		
		var deco_part = scene_deco_part.instantiate()
		
		if spread_position : deco_part.position = Vector2(randi_range(-deco_spread, deco_spread), randi_range(-deco_spread, deco_spread))
		
		if deco_layer == "bg":
			if deco_type == "dirt":
				if Globals.get_random_bool(5):
					spawn_glow_shadow()
			
			elif deco_type == "brick":
				if Globals.get_random_bool(1):
					spawn_glow_shadow()
		
		if Globals.random_bool(24, 1):
			deco_part.modulate = Color.BLACK
		
		else:
			deco_part.modulate.b = randf_range(0, 0.05)
			deco_part.modulate.r = deco_part.modulate.b - Globals.World.randomized_deco_fade_offset.y + randf_range(1, 0.0001 * (randi_range(-1200, 1200) + position.x))
			deco_part.modulate.g = deco_part.modulate.b - Globals.World.randomized_deco_fade_offset.x + randf_range(1, 0.0001 * (randi_range(-1200, 1200) + position.y))
			deco_part.modulate.a = randf_range(0, 0.05) + 0.1 + randf_range(0, 0.0001 * position.x - (-500 + position.y) / 1000)
			#deco_part.modulate.a = clamp(deco_part.modulate.a, 0.01, 1)
		
		if Globals.random_bool(9, 1):
			deco_part.modulate.r /= randf_range(1.1, 10)
			deco_part.modulate.g /= randf_range(1.1, 10)
			deco_part.modulate.b /= randf_range(1.1, 10)
		
		if make_black:
			deco_part.modulate = Color.BLACK
			deco_part.modulate.a = randf_range(0.1, 1)
		
		if not is_instance_valid(container_decoration) : return
		
		if not Globals.get_random_bool(deco_skip_chance) : container_decoration.add_child(deco_part)

#func decoration_delete(): # unused due to unloading
	#if is_instance_valid(container_decoration):
		#for node in container_decoration.get_children():
			#node.queue_free()
	#if is_instance_valid(container_rectangle):
		#container_rectangle.queue_free()
	#if is_instance_valid(container_orb_shadow):
		#container_orb_shadow.queue_free()


var loader_node : Node

func on_refreshed4_0():
	if is_instance_valid(Globals.World):
		if Globals.World.is_ready and Globals.level_time_seconds > 30:
			if not is_instance_valid(loader_node):
				queue_free()
