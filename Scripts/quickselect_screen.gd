extends Control

@onready var container_items : FlowContainer = $container_items
@onready var bg : TextureRect = $bg
var scene_display_item = load("res://Other/Scenes/User Interface/Quick Select/quickselect_display_item.tscn")

@onready var container_coins : Control = $container_coins
@onready var coins_sprite : AnimatedSprite2D = $container_coins/sprite
@onready var coins_label : Label = $container_coins/label_player_coins

@onready var container_weapon_main : Control = $container_weapon_main
@onready var weapon_main_sprite : AnimatedSprite2D = $container_weapon_main/sprite

@onready var container_weapon_secondary : Control = $container_weapon_secondary
@onready var weapon_secondary_sprite : AnimatedSprite2D = $container_weapon_secondary/sprite

var player_coins : int = 0
var displayed_player_coins : int = 0


# Called when the node enters the scene tree for the first time.
func _ready():
	Globals.Player.update_inventory()
	
	position = Vector2(160.0, 2000.0)
	scale = Vector2(1, 1)
	visible = true
	
	if is_instance_valid(Globals.Player) : Globals.Player.block_movement = true
	Globals.set_mouse_mode(true)
	
	create_displays_item()
	create_coins()
	create_weapons()
	
	#await Globals.await_timer(45.0)
	#if not is_inside_tree() : return
	#
	#delete()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	print(displayed_player_coins)
	if position.y != 140 : position.y = lerp(position.y, 140.0, delta * 4)
	
	if displayed_player_coins < player_coins:
		displayed_player_coins += 1
		displayed_player_coins = lerp(displayed_player_coins, player_coins, delta)
	else:
		displayed_player_coins = player_coins
	
	coins_label.text = str(displayed_player_coins)


func create_displays_item():
	for item_info in Globals.qs_collected_items:
		if "/coin" in item_info[0]:
			player_coins += item_info[1]
		else:
			create_display_item(item_info)
			await get_tree().create_timer(0.025, true).timeout

func create_display_item(item_info : Array):
	var display_item = scene_display_item.instantiate()
	
	display_item.item_filepath = item_info[0]
	display_item.item_quantity = item_info[1]
	display_item.item_rarity = item_info[2]
	display_item.item_durability = item_info[3]
	
	container_items.add_child(display_item)

func delete():
	if is_instance_valid(Globals.Player) : Globals.Player.block_movement = false
	Globals.set_mouse_mode(false)
	queue_free()


func create_coins():
	var temp_scene : Node = load("res://Collectibles/coin.tscn").instantiate()
	
	add_child(temp_scene)
	await Globals.await_timer(0.1)
	if not is_instance_valid(temp_scene) : return
	coins_sprite.sprite_frames = temp_scene.sprite.sprite_frames
	await Globals.await_timer(0.1)
	temp_scene.queue_free()

func create_weapons():
	var temp_scene_main : Node = load(Globals.weapon_main).instantiate()
	
	add_child(temp_scene_main)
	await Globals.await_timer(0.1)
	if not is_instance_valid(temp_scene_main) : return
	weapon_main_sprite.sprite_frames = temp_scene_main.sprite.sprite_frames
	await Globals.await_timer(0.1)
	temp_scene_main.queue_free()
	
	
	var temp_scene_secondary : Node = load(Globals.weapon_secondary).instantiate()
	
	add_child(temp_scene_secondary)
	await Globals.await_timer(0.1)
	if not is_instance_valid(temp_scene_secondary) : return
	weapon_secondary_sprite.sprite_frames = temp_scene_secondary.sprite.sprite_frames
	await Globals.await_timer(0.1)
	temp_scene_secondary.queue_free()
