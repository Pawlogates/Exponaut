extends Control

@onready var label_name: Label = $label_name

@onready var label_quantity: Label = $label_quantity
var displayed_quantity : int = 0

@onready var icon: AnimatedSprite2D = $sprite

@onready var container_main: Control = $container_main

@onready var container_sell: VBoxContainer = $container_main/container_sell
@onready var label_sell_reward: Label = $container_main/container_sell/label_sell_reward
@onready var btn_sell: Button = $container_main/container_sell/btn_sell

@onready var container_dismantle: VBoxContainer = $container_main/container_dismantle
@onready var btn_dismantle: Button = $container_main/container_dismantle/btn_dismantle
@onready var label_dismantle_reward: Label = $container_main/container_dismantle/label_dismantle_reward
@onready var hint_RMB: Label = $hint_RMB

@onready var icon_animation_all: AnimationPlayer = $sprite/animation_all
@onready var bg_animation_all: AnimationPlayer = $bg/animation_all
@onready var sfx_manager: Node2D = $sfx_manager
@onready var bg: Control = $bg


@export var item_name : String = "apple"

@export var item_filepath : String = "res://Collectibles/apple.tscn"
@export var item_quantity : int = 1
@export var item_rarity : int = 1
@export var item_durability : float = 100.0


var sell_reward : int = 9999
var dismantle_reward : int = 3333
var upgrade_level_price : int = 10000
var upgrade_rarity_price : int = 500000

var focused : bool = false
var hovered : bool = false # Should be true only if mouse is currently placed over it.


var label_quantity_start_pos : Vector2 = Vector2(-1, -1)
var label_quantity_start_scale : Vector2 = Vector2(-1, -1)


# Called when the node enters the scene tree for the first time.
func _ready():
	if label_quantity_start_pos == Vector2(-1, -1) : label_quantity_start_pos = label_quantity.position
	if label_quantity_start_scale == Vector2(-1, -1) : label_quantity_start_scale = label_quantity.scale
	
	icon.position = Vector2(64, 64)
	
	if item_filepath == null or item_filepath == "none":
		label_name.text = "invalid filepath"
		label_quantity.text = "inv"
		return
	
	var temp_scene : Node = load(item_filepath).instantiate()
	
	add_child(temp_scene)
	await Globals.await_timer(0.25)
	if not is_instance_valid(temp_scene) : return
	icon.sprite_frames = temp_scene.sprite.sprite_frames
	await Globals.await_timer(0.25)
	temp_scene.queue_free()
	
	item_name = item_filepath.replace("res://Projectiles/", "").replace("res://Collectibles/", "").replace("res://Boxes/", "").replace("res://Enemies/", "").replace(".tscn", "")
	
	label_name.text = str(item_name)
	
	sell_reward = item_durability * item_quantity * (item_rarity * item_rarity)
	label_sell_reward.text = str(sell_reward)
	
	dismantle_reward = sell_reward / 10000
	label_dismantle_reward.text = ""
	for x in dismantle_reward:
		label_dismantle_reward.text += "I"
	
	if item_rarity == 0 : icon.modulate = Color.WHITE
	if item_rarity == 1 : icon.modulate = Color.GREEN_YELLOW
	if item_rarity == 2 : icon.modulate = Color.SKY_BLUE
	if item_rarity == 3 : icon.modulate = Color.MEDIUM_PURPLE
	if item_rarity == 4 : icon.modulate = Color.GOLD
	
	if item_rarity == 0 : bg.modulate = Color.WHITE
	if item_rarity == 1 : bg.modulate = Color.GREEN_YELLOW
	if item_rarity == 2 : bg.modulate = Color.SKY_BLUE
	if item_rarity == 3 : bg.modulate = Color.MEDIUM_PURPLE
	if item_rarity == 4 : bg.modulate = Color.GOLD
	
	handle_label_item_quantity()

func _process(delta):
	label_quantity.position = lerp(label_quantity.position, label_quantity_start_pos, delta)
	label_quantity.scale = lerp(label_quantity.scale, label_quantity_start_scale, delta * 4)
	
	if hovered:
		label_name.modulate.a = move_toward(label_name.modulate.a, 1.0, delta * 2)
		hint_RMB.modulate.a = move_toward(hint_RMB.modulate.a, 1.0, delta * 0.25)
		
		if Input.is_action_just_pressed("RMB"):
			if not focused:
				focused = true
				bg_animation_all.play("general/shake_slight")
			else:
				focused = false
				bg_animation_all.stop()
		
		elif Input.is_action_just_pressed("LMB"):
			if FileAccess.file_exists(item_filepath):
				Globals.weapon_secondary = item_filepath
				sfx_manager.sfx_play(Globals.sfx_mechanical3)
				Globals.spawn_message_object("Equipped: %s (press RMB or V to use it)." % Globals.weapon_secondary, 1.0, Overlay, Vector2(960, 540))
	
	else:
		label_name.modulate.a = move_toward(label_name.modulate.a, 0.0, delta)
		hint_RMB.modulate.a = move_toward(hint_RMB.modulate.a, 0.0, delta * 4)
	
	
	if focused:
		container_main.modulate.a = move_toward(container_main.modulate.a, 1.0, delta * 4)
	else:
		container_main.modulate.a = move_toward(container_main.modulate.a, 0.0, delta * 4)


func _on_mouse_entered() -> void:
	hovered = true
	
	bg.outline_left.modulate -= Color.GREEN / 5
	bg.outline_bottom.modulate -= Color.ORANGE_RED / 4
	bg.outline_right.modulate -= Color.YELLOW / 3
	bg.outline_top.modulate -= Color.GREEN / 2
	#bg.outline_left.modulate *= 2
	bg.fill.modulate.b -= 0.5
	bg.fill.modulate *= 1.5
	
	icon_animation_all.speed_scale = 2
	icon_animation_all.play("general/reflect_straight")
	
	sfx_manager.sfx_play(Globals.sfx_count)

func _on_mouse_exited() -> void:
	hovered = false
	
	bg.outline_left.modulate += Color.GREEN / 5
	bg.outline_bottom.modulate += Color.ORANGE_RED / 4
	bg.outline_right.modulate += Color.YELLOW / 3
	bg.outline_top.modulate += Color.GREEN / 2
	#bg.outline_left.modulate /= 2
	bg.fill.modulate.b += 0.5
	bg.fill.modulate /= 1.5
	
	icon_animation_all.speed_scale = 1
	icon_animation_all.play_backwards("general/reflect_straight")


func handle_label_item_quantity():
	while displayed_quantity < item_quantity:
		if item_quantity - displayed_quantity > 500:
			displayed_quantity += randi_range(1, 25)
		elif item_quantity - displayed_quantity > 100:
			displayed_quantity += randi_range(1, 10)
		elif item_quantity - displayed_quantity > 25:
			displayed_quantity += randi_range(1, 5)
		else:
			displayed_quantity += randi_range(1, 2)
		
		label_quantity.text = str(displayed_quantity)
		label_quantity.position.y -= 4
		label_quantity.position.x += randi_range(-4, 4)
		if displayed_quantity > 100 : label_quantity.scale += Vector2(1.0 * randf_range(0.9, 1.1), 1.0 * randf_range(0.9, 1.1))
		
		await Globals.await_timer(0.01)
	
	label_quantity.text = str(item_quantity)
