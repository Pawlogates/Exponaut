extends Area2D

@onready var collision_main: CollisionShape2D = $collision_main
@onready var timer_inactive: Timer = $timer_inactive
@onready var label_value: Label = $label_value


var enabled = false # Becomes enabled about a second after the main scene is loaded.
var active = false # Becomes active when the player enters it's area of effect.

var trigger_value = 0.0

var width = 0.0
var height = 0.0
var distance_x = 0.0 # Distance between the player and the trigger's edge.
var distance_y = 0.0

var offsetValue = 0.0
var offsetValue_Y = 0.0
var zoomValue = 1.0

@export var reset_camera_offset : bool = false
@export var reset_camera_zoom : bool = false

@export var min_value : float = 0.0
@export var max_value : float = 1.0

@export var horizontal = true # The left edge of the trigger applies the value of "0", while the right edge applies the value of "1".
@export var vertical = false  # The bottom edge of the trigger applies the value of "0", while the top edge applies the value of "1".

@export var right_to_left = false # By default, the starting point (value of "0") is considered to be the left side, and the end point is the right side (value of "1"). This property will reverse that relation.
@export var top_to_bottom = false # By default, the starting point (value of "0") is considered to be the bottom side.

@export var camera_offset = true
@export var camera_add_offset : Vector2 = Vector2(256, -128)
@export var camera_lock_offset = false # Overrides the "add_[property]" behavior, applying the maximum value and ignoring strength.

@export var camera_zoom = false
@export var camera_add_zoom : Vector2 = Vector2(1.5, 1.5) # In addition to the base zoom value ("Vector2(1,1)").
@export var camera_lock_zoom = false

@export var camera_effect_speed : float = 1.0


# Called when the node enters the scene tree for the first time.
func _ready():
	await get_tree().create_timer(1.0, true).timeout
	enabled = true
	monitorable = true
	monitoring = true
	
	label_value.position += Vector2(randi_range(-64, 64), randi_range(-128, 128))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not active : return
	elif Globals.level_time < 5.0 : return
	
	if Globals.debug_mode:
		label_value.text = str(trigger_value)
		label_value.visible = true
		if not active : Globals.spawn_scenes(Globals.World, Globals.scene_particle_star, 1, position)
		
	else:
		
		label_value.visible = false
	
	for area in get_overlapping_areas():
		if Globals.is_node_valid_player(area):
			
			if horizontal:
				if right_to_left:
					width = collision_main.shape.size.x
					distance_x = area.get_parent().position.x - (position.x - (width / 2 * scale.x))
					#trigger_value = clamp(1.2 * distance_X / width / scale[0] * 2, -1, 1) * -1
					trigger_value = 1 - clamp(distance_x / (width * scale.x), 0, 1)
				
				else:
					width = collision_main.shape.size.x
					distance_x = area.get_parent().position.x - (position.x - (width / 2 * scale.x))
					#trigger_value = clamp(1.2 * distance_X / width / scale[0] * 2, -1, 1) * -1
					trigger_value = clamp(distance_x / (width * scale.x), 0, 1)
			
			if vertical:
				if not top_to_bottom:
					height = collision_main.shape.size.y
					distance_y = area.get_parent().position.y - (position.y - (height / 2 * scale.y))
					#trigger_value = clamp(1.2 * distance_X / width / scale[0] * 2, -1, 1) * -1
					trigger_value = 1 - clamp(distance_y / (height * scale.y), 0, 1)
				
				else:
					height = collision_main.shape.size.y
					distance_y = area.get_parent().position.y - (position.y - (height / 2 * scale.y))
					#trigger_value = clamp(1.2 * distance_X / width / scale[0] * 2, -1, 1) * -1
					trigger_value = clamp(distance_y / (height * scale.y), 0, 1)
			
			if trigger_value < min_value : trigger_value = min_value
			elif trigger_value > max_value : trigger_value = max_value
			
			if reset_camera_offset:
				Globals.Player.camera.effect(Vector2(0, 0), Vector2(-1, -1), -1, camera_effect_speed)
				
				if reset_camera_zoom : Globals.Player.camera.effect(Vector2(-1, -1), Vector2(1, 1), -1, camera_effect_speed)
				return
				
			if reset_camera_zoom:
				Globals.Player.camera.effect(Vector2(-1, -1), Vector2(1, 1), -1, camera_effect_speed)
				
				if reset_camera_offset : Globals.Player.camera.effect(Vector2(0, 0), Vector2(-1, -1), -1, camera_effect_speed)
				return
			
			if camera_offset:
				if not camera_lock_offset:
					Globals.Player.camera.effect(camera_add_offset * trigger_value, Vector2(-1, -1), 0, camera_effect_speed)
			
			if camera_zoom:
				if not camera_lock_zoom:
					Globals.Player.camera.effect(Vector2(-1, -1), camera_add_zoom * trigger_value + Vector2(1, 1), -1, camera_effect_speed)
			
			
			if camera_lock_offset:
				Globals.Player.camera.effect(camera_add_offset * max_value - Globals.Player.position + position, Vector2(-1, -1), 0, camera_effect_speed)
			
			if camera_lock_zoom:
				Globals.Player.camera.effect(Vector2(-1, -1), camera_add_zoom * max_value + Vector2(1, 1), -1, camera_effect_speed)

func _on_timer_timeout():
	if player_inside : return
	active = false


var player_inside : bool = false

func _on_area_entered(area: Area2D) -> void:
	if not enabled : return
	if not Globals.is_node_valid_player(area) : return
	player_inside = true
	if active : return
	if Globals.Player.block_movement : return # Needed for when a message sign triggers a camera effect.
	
	timer_inactive.stop()
	active = true

func _on_area_exited(area: Area2D) -> void:
	if not Globals.is_node_valid_player(area) : return
	player_inside = false
	if not active : return
	if Globals.Player.block_movement : return
	
	timer_inactive.start()
