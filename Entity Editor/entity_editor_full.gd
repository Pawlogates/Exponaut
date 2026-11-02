extends Control

@onready var sfx_manager: Node2D = $sfx_manager

var fade_out = false

@onready var display_controls: ColorRect = $display_controls

@onready var entity : Node
@onready var container_property_buttons: GridContainer = $container_property_buttons

var list_behavior_name : Array = []
var d_properties_all : Dictionary

var limit_entity_count_to_one : bool = false

var entity_spawn_pos_marker : Node


func _ready():
	Globals.gameState_entityEditor = true
	Globals.gameState_roguelord = false
	
	Globals.refreshed0_5.connect(on_refreshed0_5)
	Globals.refreshed2_0.connect(on_refreshed2_0)
	
	if Globals.gameState_justStarted:
		Globals.reload_lists_general()
	
	await get_tree().create_timer(0.5, true).timeout
	
	entity_spawn_pos_marker = get_parent().get_node("entity_spawn_pos_marker")
	
	Globals.gameState_entityEditor = true
	Globals.gameState_roguelord = false
	
	if is_instance_valid(Globals.World) : Globals.World.delete_background_layers = true
	
	#Overlay.animation("black_fade_out", 1.0, false, false, 0, false, "res://Other/Scenes/transition_gears.tscn", 2.0, Vector2(-2, 0))
	
	container_property_buttons = $container_property_buttons
	
	#entity.sprite.sprite_frames = load(Globals.l_sprite_entity.pick_random())
	
	entity = load("res://Projectiles/fireball.tscn").instantiate()
	
	await get_tree().create_timer(0.5, true).timeout
	
	if is_instance_valid(Overlay):
		if is_instance_valid(Overlay.HUD) : Overlay.HUD.visible = Globals.opposite_bool(Overlay.HUD.visible)
	
	var script : GDScript = entity.get_script()
	
	for property_info in script.get_script_property_list():
		if property_info.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property_info.usage & PROPERTY_USAGE_STORAGE > 0:
			var property_name = property_info.name
			var property_value = entity.get(property_name)
			
			if property_name == "entity" : continue
			
			d_properties_all.get_or_add(property_name, property_value)
			
			print(entity.get(property_name))
			
			#if not is_instance_valid(container_property_buttons) : container_property_buttons = $container_property_buttons ; print("Unexpected behavior: property button container was somehow made invalid at some point.")
			#if Globals.random_bool(1, 100) : continue
			
			if entity.get(property_name) is bool:
				var property_button = spawn_scene(container_property_buttons, preload("res://Entity Editor/entity_editor_button_bool.tscn"))
				property_button.property_name = property_name
				property_button.property_value = property_value
			
			elif entity.get(property_name) is float or entity.get(property_name) is int:
				var property_button = spawn_scene(container_property_buttons, preload("res://Entity Editor/entity_editor_button_int_float.tscn"))
				property_button.property_name = property_name
				property_button.property_value = property_value
			
			elif entity.get(property_name) is String:
				var property_button = spawn_scene(container_property_buttons, preload("res://Entity Editor/entity_editor_button_String.tscn"))
				property_button.property_name = property_name
				property_button.property_value = property_value
			
			elif entity.get(property_name) is Vector2:
				var property_button = spawn_scene(container_property_buttons, preload("res://Entity Editor/entity_editor_button_Vector2.tscn"))
				property_button.property_name = property_name
				property_button.property_value = property_value
			
			elif entity.get(property_name) is Array:
				var property_button = spawn_scene(container_property_buttons, preload("res://Entity Editor/entity_editor_button_Array.tscn"))
				property_button.property_name = property_name
				property_button.property_value = property_value
	
	for property_button in container_property_buttons.get_children():
		Globals.gameState_entityEditor = true
		property_button.handle_type()
		await get_tree().create_timer(0.01, true).timeout

var target_camera : Camera2D
var camera_manual_active : bool = false

func _physics_process(delta: float) -> void:
	if target_camera:
		if not target_camera.override_camera_pos.x:
			if camera_manual_active:
				target_camera.position = lerp(target_camera.position, get_tree().current_scene.get_local_mouse_position(), delta)
				target_camera.target_zoom = lerp(target_camera.target_zoom, Vector2(3, 3), delta * 4)
			
			else:
				target_camera.position = lerp(target_camera.position, Vector2(0, -352), delta * 4)
				target_camera.target_zoom = lerp(target_camera.target_zoom, Vector2(1, 1), delta * 2)
	
	handle_actions_entity_editor()
	
	if is_instance_valid(display_controls):
		if fade_out:
			container_property_buttons.modulate.a = move_toward(container_property_buttons.modulate.a, 0.25, delta / 10)
			display_controls.position = lerp(display_controls.position, Vector2(960, 540) - display_controls.size / 1.35, delta)
			display_controls.scale = display_controls.scale.move_toward(Vector2(1.5, 1.5), delta / 10)
			display_controls.modulate.a = move_toward(display_controls.modulate.a, 0, delta / 10)
			if not container_property_buttons.visible:
				display_controls.z_index = -999
		
		else:
			container_property_buttons.modulate.a = 1.0
			display_controls.scale = Vector2.ONE
			display_controls.position = Vector2(1554, 944)
			display_controls.modulate.a = 2
			display_controls.z_index = 10

func spawn_scene(target, scene, quantity : int = 1):
	var spawned_scenes : Array = []
	
	for x in quantity:
		var new_scene = scene.instantiate()
		target.add_child(new_scene)
		
		if quantity == 1 : return new_scene
		else : spawned_scenes.append(new_scene)
	
	return spawned_scenes


func _on_toggle_properties_visible_pressed() -> void:
	for node in Globals.main_scene.get_children() + get_children():
		if node is Button or node is Label:
			if not node.is_in_group("important"):
				node.visible = container_property_buttons.visible
	
	$toggle_properties_visible.visible = true
	$toggle_properties_visible.position.x += 10
	
	container_property_buttons.visible = Globals.opposite_bool(container_property_buttons.visible)
	
	if container_property_buttons.visible:
		for node in Globals.main_scene.get_children():
			if node is Button:
				print(node.get_groups())
				if not node.is_in_group("important"):
					node.visible = false
	
	else:
		for node in Globals.main_scene.get_children():
			if node is Button:
				print(node.get_groups())
				if not node.is_in_group("important"):
					node.visible = true


@onready var cooldown_fade: Timer = $cooldown_fade

func _on_cooldown_fade_timeout() -> void:
	cooldown_fade.wait_time = randf_range(1, 4)
	fade_out = true

func _on_gui_input(event: InputEvent) -> void:
	fade_out = false
	cooldown_fade.start()


func on_refreshed0_5():
	$steal_focus.grab_focus()

func on_refreshed2_0():
	Globals.set_mouse_mode(true)
	
	if is_instance_valid(Overlay):
		if is_instance_valid(Overlay.HUD) : Overlay.HUD.visible = false


func _on_cooldown_check_entity_count_timeout() -> void:
	if Globals.random_bool(49, 1) : Globals.message("Remember to press the 'D' key, to delete all entities present on screen! It can get chaotic out there!", 2, Vector2(0, -200), 6, 4, Vector2(-1, -1), Vector2(3, 3), randf_range(-10, 10))
	
	if Globals.random_bool(3, 1) : return
	
	var entities : Array = get_tree().get_nodes_in_group("entity")
	if len(entities) > 200:
		
		Globals.reload_level_scene()
		
		for entity in get_tree().get_nodes_in_group("entity"):
			entity.queue_free()
		
		Globals.message("All entities have been removed.")
		print("RESTARTING DUE TO HIGH ENTITY COUNT")
		
		Globals.weapon = {"apply_default" : true}
	
	else : print("ENTITY COUNT IS ACCEPTABLE")


func _on_cooldown_spawn_entity_timeout() -> void:
	if not is_instance_valid(entity_spawn_pos_marker) : return
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if not is_instance_valid(target_camera) : reassign_target_camera()
	elif Globals.get_random_bool(50):
		if not camera_manual_active and not target_camera.position.y == -352:
			target_camera.position = Vector2(0, -352)
	
	if limit_entity_count_to_one:
		if len(get_tree().get_nodes_in_group("entity")): # If more (or less...) than 0.
			return
	
	var filepath = "res://Projectiles/fireball.tscn"
	var scene = load(filepath).instantiate()
	
	scene.position = entity_spawn_pos_marker.position + Vector2(32, 32)
	#scene.always_active = true # this wasted lots of time
	
	for property_name in Globals.weapon:
		if property_name == "none" : continue
		
		scene.set(property_name, Globals.weapon[property_name])
	
	Globals.World.add_child(scene)
	
	Globals.projectile_shot.emit()


func handle_actions_entity_editor():
	if Input.is_action_just_pressed("jump") : toggle_manual_camera()
	elif Input.is_action_just_pressed("quickselect") : _on_toggle_properties_visible_pressed()
	elif Input.is_action_just_pressed("H") : toggle_hide()
	elif Input.is_action_just_pressed("D") : _on_btn_delete_entities_all_pressed()
	elif Input.is_action_just_pressed("E") : _on_btn_spawn_premade_entity_pressed()
	elif Input.is_action_just_pressed("restart") : _on_btn_spawn_randomized_entity_pressed()
	elif Input.is_action_just_pressed("T") : _on_btn_toggle_limit_entity_count_pressed()
	elif Input.is_action_just_pressed("back") : _on_btn_reset_entity_properties_pressed()
	elif Input.is_action_just_pressed("increase") : _on_btn_cooldown_spawn_entity_increase_pressed()
	elif Input.is_action_just_pressed("decrease") : _on_btn_cooldown_spawn_entity_decrease_pressed()

func _on_btn_cooldown_spawn_entity_increase_pressed() -> void:
	$cooldown_spawn_entity.wait_time = int($cooldown_spawn_entity.wait_time)
	$cooldown_spawn_entity.wait_time += 1
	Globals.message(str("Entity spawn cooldown has been increased to %s seconds." % str($cooldown_spawn_entity.wait_time)))


func _on_btn_cooldown_spawn_entity_decrease_pressed() -> void:
	if $cooldown_spawn_entity.wait_time <= 1:
		$cooldown_spawn_entity.wait_time = randf_range(0.2, 0.95)
	else:
		$cooldown_spawn_entity.wait_time -= 1
	Globals.message(str("Entity spawn cooldown has been decreased to %s seconds." % str($cooldown_spawn_entity.wait_time)))


func _on_btn_delete_entities_all_pressed() -> void:
	for entity in get_tree().get_nodes_in_group("entity"):
		entity.queue_free()
	for entity in get_tree().get_nodes_in_group("Persist"):
		entity.queue_free()
	
	Globals.message("All entities have been removed.")


func _on_btn_spawn_randomized_entity_pressed() -> void:
	if Globals.random_bool(3, 1) : Globals.weapon = {}
	Globals.spawn_scenes(self, preload("res://Enemies/entity_randomized.tscn"), 1, Globals.window_size / 2 + Vector2(randi_range(-800, 800), randi_range(-800, 0)), randf_range(2, 240))
	
	for node in get_tree().get_nodes_in_group("deco_arrow_long"):
		node.queue_free()


func _on_btn_toggle_limit_entity_count_pressed() -> void:
	limit_entity_count_to_one = Globals.opposite_bool(limit_entity_count_to_one)
	if limit_entity_count_to_one : $btn_toggle_limit_entity_count.text = "Click to disable the entity limit."
	else : $btn_toggle_limit_entity_count.text = "Click to limit the maximum present entity count to one at a time."
	
	Globals.message("Toggled the entity limit: " + str(limit_entity_count_to_one))


func _on_btn_reset_entity_properties_pressed() -> void:
	Globals.weapon = {}
	Globals.message("The entity behavior has been reset to base.")


func _on_btn_spawn_premade_entity_pressed() -> void:
	Globals.spawn_scenes(self, load(Globals.l_entity.pick_random()), 1, Globals.window_size / 2 + Vector2(randi_range(-800, 800), randi_range(-800, 0)), randf_range(2, 240))


func reassign_target_camera():
	target_camera = get_tree().get_first_node_in_group("entity_editor_camera")
	if not is_instance_valid(target_camera) : return
	Globals.dm("Reassigned the camera target node.")


func toggle_manual_camera():
	if not target_camera: # If no camera node is assigned.
		reassign_target_camera()
		camera_manual_active = true
		target_camera.position_smoothing_enabled = false
	
	else:
		camera_manual_active = Globals.opposite_bool(camera_manual_active)
		target_camera.position_smoothing_enabled = Globals.opposite_bool(camera_manual_active)
	
	Globals.dm("Debug camera manual mode has been set to: " + str(camera_manual_active), clamp(int(camera_manual_active) * 5, 1, 5))

func toggle_hide():
	$toggle_properties_visible.visible = Globals.opposite_bool($toggle_properties_visible.visible)
	for node in Globals.main_scene.get_children() + get_children():
		if node is Button or node is Label:
			if not node.is_in_group("important"):
				node.visible = $toggle_properties_visible.visible
	
	for node in get_tree().get_nodes_in_group("delete_on_hide"):
		node.queue_free()
