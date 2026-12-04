extends Node2D

# REMINDERS [START]

# Pause a function for a time:
# await get_tree().create_timer(1.0, true).timeout
# (time : float, process_always : bool)

# Add a "list" custom property:
# @export_enum(item1, item2, item3, etc.) var var_name : var_type = item1

# Print the TYPE of a given property to the console:
# print(type_string(typeof(property)))

# Get the caller of a function:
# print_stack()
# Note that it needs to be put inside the function you want to find the caller of.

# REMINDERS [END]

var World : Node
var Player : Node


# Folder paths (String) for better readability:
const dirpath_userdata = "user://"
const dirpath_saves = "user://saves"
const d_slot_id = dirpath_saves + "/slot_[replace_with_slot_id]" # Every time this directory path is used, it needs to be modified by replacing "[replace_with_slot_id]" with the currently active save slot ID number.
const d_playerData = d_slot_id + "/playerData"
const d_levelSet = d_slot_id + "/levelSet"
const d_levelState = d_slot_id + "/levelState"

const dirpath_recordings = "user://recordings"
const d_recordings_local = dirpath_recordings + "/local"
const d_recordings_local_best = d_recordings_local + "/best"
const d_recordings_online = dirpath_recordings + "/online"

const dirpath_assets = "res://Assets"
const dirpath_graphics = dirpath_assets + "/Graphics"
const d_backgrounds = dirpath_graphics + "/backgrounds"
const d_sprites = dirpath_graphics + "/sprites"
const d_tilesets = dirpath_graphics + "/tilesets"

const dirpath_sounds = dirpath_assets + "/Sounds"
const d_music = dirpath_sounds + "/music"
const d_ambience = dirpath_sounds + "/ambience"
const d_sfx = dirpath_sounds + "/sfx"


# Various lists (String):
const l_levelSet_id : Array = ["TUTORIAL", "MAIN", "BONUS", "DEBUG"]
const l_levelSet_name : Dictionary = {l_levelSet_id[0] : "Tutorial Levels", l_levelSet_id[1] : "Main Levels", l_levelSet_id[2] : "Bonus Levels", l_levelSet_id[3] : "Debug Levels"}
const l_difficulty : Array = ["Beginner", "Intermediate", "Advanced", "Expert", "Grandmaster"]

# Animations - [START]
var l_animation_name_all : Array = []

const l_animation_type_main : Array = ["general", "gear"] # The most generally reasonable option to choose.
const l_animation_type_limited : Array = ["general", "gear"] # Only includes animations that are suitable for general decorations (with no specific properties like the CanvasLayer node's "offset").
var l_animation_type_all : Array = ["general, gear, ui"] # Includes absolutely every animation type.

const l_animation_name_general_main : Array = ["rotate_around_y_fade_out", "fade_out_up", "loop_scale", "loop_up_down", "loop_up_down_slight", "loop_right_left", "loop_right_left_x2", "loop_right_left_x4", "loop_right_left_x8", "reflect_straight", "rotate_away_up_right", "rotate_away_up_right_scale_up"]
const l_animation_name_general_limited : Array = ["loop_scale", "loop_up_down", "loop_up_down_slight", "loop_right_left", "loop_right_left_x2"]
var l_animation_name_general_all : Array = ["rotate_around_y_fade_out", "fade_out_up", "loop_scale", "loop_up_down", "loop_up_down_slight", "loop_right_left", "loop_right_left_x2", "loop_right_left_x4", "loop_right_left_x8"]

const l_animation_name_gear_main : Array = ["rotate", "rotate_back", "rotate_back_in", "rotate_back_in", "rotate_forwardAndBack"]
const l_animation_name_gear_limited : Array = ["rotate", "rotate_back", "rotate_back_in", "rotate_back_in", "rotate_forwardAndBack"]
var l_animation_name_gear_all : Array = ["rotate", "rotate_back", "rotate_back_in", "rotate_back_in", "rotate_forwardAndBack"]

const l_animation_name_ui_main : Array = ["show", "hide"]
const l_animation_name_ui_limited : Array = ["show", "hide"]
var l_animation_name_ui_all : Array = ["show", "hide"]

const l_animation_type_limited_main : Array = ["general_limited", "gear_limited"]
const l_animation_type_limited_limited : Array = ["general_limited", "gear_limited"]
var l_animation_type_limited_all : Array = ["general_limited", "gear_limited"]
# Animations - [END]

const l_color_all = ["aliceblue", "antiquewhite", "aqua", "aquamarine", "azure", "beige", "bisque", "black", "blanchedalmond", "blue", "blue_violet", "brown", "burly_wood", "cadetblue", "chartreuse", "chocolate", "coral", "cornflower_blue", "cornsilk", "crimson", "cyan", "dark_blue", "dark_cyan", "dark_goldenrod", "dark_gray", "dark_green", "dark_khaki", "dark_magenta", "darkolivegreen", "dark_orange", "darkorchid", "dark_red", "dark_salmon", "dark_seagreen", "darkslateblue", "darkslategray", "darkturquoise", "dark_violet", "deeppink", "deepskyblue", "dimgray", "dodgerblue", "firebrick", "floralwhite", "forest    green", "fuchsia", "gainsboro", "ghostwhite", "gold", "gray", "green", "greenyellow", "honeydew", "hotpink", "indianred", "indigo", "ivory", "khaki", "lavender", "lavenderblush", "lawngreen", "lemonchiffon", "light_blue", "light_coral", "light_cyan", "light_gray", "light_green", "light_pink", "light_salmon", "light_seagreen", "light_skyblue", "light_slategray", "light_steelblue", "light_yellow", "lime", "limegreen", "linen", "magenta", "maroon", "mediumaquamarine", "mediumblue", "mediumorchid", "mediumpurple", "mediumseagreen", "mediumslateblue", "mediumspringgreen", "mediumturquoise", "mediumvioletred", "midnightblue", "mintcream", "mistyrose", "moccasin", "navajowhite", "oldlace", "olive", "olivedrab", "orange", "orangered", "orchid", "palegoldenrod", "palegreen", "paleturquoise", "palevioletred", "papayawhip", "peachpuff", "peru", "pink", "plum", "powderblue", "purple", "red"    , "rosybrown", "royalblue", "saddlebrown", "salmon", "sandybrown", "seagreen", "seashell", "sienna", "silver", "skyblue", "slateblue", "slategray", "snow", "springgreen", "steelblue", "tan", "teal", "thistle", "tomato", "turquoise", "violet", "wheat", "white", "whitesmoke", "yellow", "yellowgreen"]
const l_button_color = ["ORANGE", "PURPLE", "GREEN", "BLUE", "BLACK", "CYAN"]
const l_color = ["AQUA", "AQUAMARINE", "PURPLE", "GREEN", "BLUE", "BLACK", "CYAN", "CORAL", "HOT_PINK", "ORANGE_RED", "YELLOW_GREEN", "DARK_MAGENTA", "INDIAN_RED", "LIGHT_CORAL", "GOLD", "MEDIUM_PURPLE", "MAROON", "MISTY_ROSE", "YELLOW_GREEN", "MIDNIGHT_BLUE", "PERU", "LIGHT_SEA_GREEN", "LIME_GREEN"]

const l_entity_movement_main = ["normal", "move_x", "move_y", "move_xy", "follow_player_x", "follow_player_y", "follow_player_xy", "follow_player_x_if_spotted", "follow_player_y_if_spotted", "follow_player_xy_if_spotted", "chase_player_x", "chase_player_y", "chase_player_xy", "chase_player_x_if_spotted", "chase_player_y_if_spotted", "chase_player_xy_if_spotted", "wave_x", "wave_y", "move_around_startPosition_x", "move_around_startPosition_y", "move_around_startPosition_xy", "move_around_startPosition_x_if_not_spotted", "move_around_startPosition_y_if_not_spotted", "move_around_startPosition_xy_if_not_spotted"]
const l_entity_movement_limited = ["normal", "move_x", "move_y", "move_xy", "follow_player_x", "follow_player_y", "follow_player_xy", "chase_player_x", "chase_player_y", "chase_player_xy", "wave_x", "wave_y", "move_around_startPosition_x", "move_around_startPosition_y", "move_around_startPosition_xy"]
const l_entity_movement_all = ["normal", "move_x", "move_y", "move_xy", "follow_player_x", "follow_player_y", "follow_player_xy", "follow_player_x_if_spotted", "follow_player_y_if_spotted", "follow_player_xy_if_spotted", "chase_player_x", "chase_player_y", "chase_player_xy", "chase_player_x_if_spotted", "chase_player_y_if_spotted", "chase_player_xy_if_spotted", "wave_x", "wave_y", "move_around_startPosition_x", "move_around_startPosition_y", "move_around_startPosition_xy", "move_around_startPosition_x_if_not_spotted", "move_around_startPosition_y_if_not_spotted", "move_around_startPosition_xy_if_not_spotted"]

const l_entity_type = ["collectible", "enemy", "projectile", "box", "block"]
const l_entity_family = ["Player", "Enemy", "none", "all"]

const l_animation_loop = ["none", "loop_upDown", "loop_upDown_slight", "loop_scale"]
const l_temporary_powerUp = ["none", "higher_jump", "increased_speed", "teleport_forward_on_airJump"]

# These lists contain every single entity scene from their respective folders.

# Scenes:
@onready var l_collectible = []
@onready var l_enemy = []
@onready var l_box = []
@onready var l_block = []
@onready var l_projectile = []

@onready var l_entity = []

# Packed animation sets:
@onready var l_sprite_collectible = []
@onready var l_sprite_enemy = []
@onready var l_sprite_box = []
@onready var l_sprite_block = []
@onready var l_sprite_projectile = []

@onready var l_sprite_entity = []


# Reusable sentences (String):
const s_levelSet_unlockedBy_portal = "Unlocked by opening a portal hidden somewhere in "
const s_levelSet_unlockedBy_score = "Unlocked by achieving a score of "
const s_levelSet_unlockedBy_level = "Unlocked by finishing "
const s_levelSet_unlockedBy_portal_overworld = s_levelSet_unlockedBy_portal + "the Overworld's "
const s_levelSet_unlockedBy_portal_level = s_levelSet_unlockedBy_portal + "a level called: "
const s_levelSet_unlockedBy_score_overworld = " in the Overworld"
const s_levelSet_unlockedBy_score_level = "in a level called: "
const s_levelSet_unlockedBy_score_levelSet = " combined across all levels in a level set called: "
const s_levelSet_unlockedBy_level_previous = "the previous level."
const s_levelSet_unlockedBy_level_specific = "a level called: "


# Effects and particles:
const scene_particle_star = preload("res://Other/Particles/star.tscn")
const scene_effect_hit_enemy = preload("res://Other/Effects/hit_enemy.tscn")
const scene_effect_dead_enemy = preload("res://Other/Effects/dead_enemy.tscn")
const scene_effect_oneShot_enemy = preload("res://Other/Effects/oneShot_enemy.tscn")
const scene_particle_special = preload("res://Other/Particles/special.tscn")
const scene_particle_special_multiple = preload("res://Other/Particles/special_multiple.tscn")
const scene_particle_special2 = preload("res://Other/Particles/special2.tscn")
const scene_orb_blue = preload("res://Other/Particles/splash.tscn")
const scene_particle_special2_multiple = preload("res://Other/Particles/special2_multiple.tscn")
const scene_particle_splash = preload("res://Other/Particles/splash.tscn")
const scene_particle_feather_multiple = preload("res://Other/Particles/health_multiple.tscn")
const scene_effect_dust = preload("res://Other/Effects/dust.tscn")
const scene_particle_homing_square = preload("res://Other/Particles/homing_square.tscn")
const scene_particle_leaf = preload("res://Other/Particles/leaf.tscn")
const scene_particle_leaf2 = preload("res://Other/Particles/leaf2.tscn")


# Sound effects:
const sfx_player_jump : String = "res://Assets/Sounds/sfx/jump.wav"
const sfx_player_wall_jump : String = "res://Assets/Sounds/sfx/jump.wav"
const sfx_player_shoot : String = "res://Assets/Sounds/sfx/projectile_shoot.wav"
const sfx_player_damage : String = "res://Assets/Sounds/sfx/robot_damage.wav"
const sfx_player_death : String = "res://Assets/Sounds/sfx/rabbit_death.wav"
const sfx_player_heal : String = "res://Assets/Sounds/sfx/heal.wav"

const sfx_mechanical : String = "res://Assets/Sounds/sfx/mechanical.wav"
const sfx_mechanical2 : String = "res://Assets/Sounds/sfx/mechanical2.wav"
const sfx_mechanical3 : String = "res://Assets/Sounds/sfx/mechanical3.wav"
const sfx_powerUp : String = "res://Assets/Sounds/sfx/powerUp.wav"
const sfx_powerUp2 : String = "res://Assets/Sounds/sfx/powerUp2.wav"
const sfx_beam_enabled : String = "res://Assets/Sounds/sfx/beam_enabled.mp3"

const sfx_combo_streak_finished : String = d_sfx + "/" + "combo_streak_finished.wav"
const sfx_combo_tier_increased : String = d_sfx + "/" + "combo_tier_increased.wav"

const sfx_electric : String = "res://Assets/Sounds/sfx/electric.mp3"
const sfx_electric_disabled : String = "res://Assets/Sounds/sfx/electric_disabled.mp3"
const sfx_electric_disabled2 : String = "res://Assets/Sounds/sfx/electric_disabled2.mp3"
const sfx_effect_teleport : String = "res://Assets/Sounds/sfx/effect_teleport.wav"

const sfx_footstep_mechanical : String = "res://Assets/Sounds/sfx/footstep_mechanical.mp3"
const sfx_footstep_mechanical2 : String = "res://Assets/Sounds/sfx/footstep_mechanical2.mp3"
const sfx_mechanical4 : String = "res://Assets/Sounds/sfx/mechanical4.mp3"

const sfx_piano : String = "res://Assets/Sounds/sfx/piano.wav"
const sfx_mysterious_loop1 : String = "res://Assets/Sounds/sfx/mysterious_loop1.wav"

const sfx_jewel_collect : String = d_sfx + "/" + "jewel_collect.wav"
const sfx_jewel_collect2 : String = d_sfx + "/" + "jewel_collect2.wav"
const sfx_jewel_collect3 : String = d_sfx + "/" + "jewel_collect3.wav"

const sfx_slash : String = d_sfx + "/" + "slash.wav"
const sfx_secret : String = d_sfx + "/" + "secret.wav"
const sfx_teleport : String = d_sfx + "/" + "teleport.wav"
const sfx_collect : String = d_sfx + "/" + "collect.wav"
const sfx_collect2 : String = d_sfx + "/" + "collect2.wav"
const sfx_collect3 : String = d_sfx + "/" + "collect3.wav"

const sfx_break : String = d_sfx + "/" + "break.wav"
const sfx_count : String = d_sfx + "/" + "count.wav"

const sfx_medium_effect1 : String = d_sfx + "/" + "medium_effect1.wav"
const sfx_medium_effect2 : String = d_sfx + "/" + "medium_effect2.wav"
const sfx_medium_effect3 : String = d_sfx + "/" + "medium_effect3.wav"
const sfx_medium_effect4 : String = d_sfx + "/" + "medium_effect4.wav"

const l_sfx : Array = [sfx_player_jump, sfx_player_wall_jump, sfx_player_shoot, sfx_player_damage, sfx_player_heal, sfx_mechanical, sfx_mechanical3, sfx_powerUp, sfx_powerUp2, sfx_beam_enabled, sfx_combo_streak_finished, sfx_combo_tier_increased, sfx_electric_disabled2, sfx_effect_teleport, sfx_collect3, sfx_slash, sfx_break, sfx_footstep_mechanical, sfx_secret]


# Other files:
const material_rainbow = preload("res://Other/Materials/rainbow.tres")
const material_rainbow2 = preload("res://Other/Materials/rainbow2.tres")
const material_rainbow2_slowSlight = preload("res://Other/Materials/rainbow2_slowSlight.tres")
const material_player_rainbow = preload("res://Other/Materials/player_rainbow.tres")
const material_wave1 = preload("res://Other/Materials/wave1.tres")
const material_wave2 = preload("res://Other/Materials/wave2.tres")
const material_wave3 = preload("res://Other/Materials/wave3.tres")
const material_godrays = preload("res://Other/Materials/godrays.tres")
const material_hueShift = preload("res://Other/Materials/hueShift.tres")
const material_cycle_darkBlue_purple = preload("res://Other/Materials/cycle_darkBlue_purple.tres")
const material_cycle_yellow_orange = preload("res://Other/Materials/cycle_yellow_orange.tres")
const material_neon_hueShift = preload("res://Other/Materials/neon_hueShift.tres")
const material_score_value_rainbow2 = preload("res://Other/Materials/score_value_rainbow2.tres")
const material_score_bonus_rainbow2 = preload("res://Other/Materials/score_bonus_rainbow2.tres")
const material_tileset_hue_shift = preload("res://Other/Materials/tileset_hue_shift.tres")

const style_button_menu = "res://Other/Styles/button_menu.tres"
const style_button_menu2 = "res://Other/Styles/button_menu2.tres"
const style_button_round = "res://Other/Styles/button_round.tres"
const style_button_round2 = "res://Other/Styles/button_round2.tres"
const style_button_round3 = "res://Other/Styles/button_round3.tres"
const style_button_round4 = "res://Other/Styles/button_round4.tres"
const style_button_round5 = "res://Other/Styles/button_round5.tres"
const style_button_round6 = "res://Other/Styles/button_round6.tres"
const style_button_round_decrease = "res://Other/Styles/button_round_decrease.tres"
const style_button_round_increase = "res://Other/Styles/button_round_increase.tres"
const style_button_round_toggle = "res://Other/Styles/button_round_toggle.tres"


# Main scenes:
const scene_start_screen = preload("res://Other/Scenes/start_screen.tscn")
const scene_levelSet_screen = preload("res://Other/Scenes/Level Set/levelSet_screen.tscn")

const scene_debug_level = preload("res://Levels/debug.tscn")


# Other scenes:
const scene_portal = preload("res://Objects/shrine_portal.tscn")
const scene_portal_particle = preload("res://Other/Particles/orb_portal.tscn")
const scene_debug_message = preload("res://Other/Scenes/User Interface/Debug/debug_message.tscn")
const scene_levelSet_display_level_info = preload("res://Other/Scenes/Level Set/levelSet_display_level_info.tscn")
const scene_levelSet_level_icon = preload("res://Other/Scenes/Level Set/levelSet_level_icon.tscn")
const scene_text_manager = preload("res://Other/Scenes/User Interface/Text Manager/text_manager.tscn")
const scene_text_manager_character = preload("res://Other/Scenes/User Interface/Text Manager/character.tscn")
const scene_decoration_core = preload("res://Other/Scenes/decoration_core.tscn")
const scene_gear = preload("res://Objects/Decorations/gear.tscn")
const scene_gear2 = preload("res://Objects/Decorations/gear2.tscn")
const scene_gear3 = preload("res://Objects/Decorations/gear3.tscn")
const scene_gear4 = preload("res://Objects/Decorations/gear4.tscn")
const scene_gear5 = preload("res://Objects/Decorations/gear5.tscn")
var scene_UI_button_general = "res://Other/Scenes/User Interface/General/UI_button_general.tscn"
var scene_UI_button_general_decoration_right_round = "res://Other/Scenes/User Interface/General/UI_button_general_decoration_right_round.tscn"
var scene_UI_button_general_decoration_right_slope = "res://Other/Scenes/User Interface/General/UI_button_general_decoration_right_slope.tscn"
const scene_animation_general = preload("res://Other/Scenes/animation_general.tscn")
const scene_animation_gear = preload("res://Other/Scenes/animation_gear.tscn")
var scene_menu_main = load("res://Other/Scenes/User Interface/Menus/menu_main.tscn")
var scene_menu_settings = load("res://Other/Scenes/User Interface/Menus/menu_settings.tscn")
var scene_menu_select_levelSet = load("res://Other/Scenes/User Interface/Menus/menu_select_levelSet.tscn")
var scene_menu_extras = load("res://Other/Scenes/User Interface/Menus/menu_extras.tscn")
var scene_effect_score_value = load("res://Other/Scenes/display_score.tscn")
var scene_effect_combo_score_value = load("res://Other/Scenes/display_combo_score.tscn")
var scene_effect_score_bonus = load("res://Other/Scenes/score_value.tscn")
var scene_screen_decoration_gears = "res://Other/Scenes/Level Set/levelSet_decoration_MAIN.tscn"
var scene_weather_rain = "res://Other/Scenes/Weather/rain.tscn"
var scene_weather_leaves = "res://Other/Scenes/Weather/leaves.tscn"


# Entity editor - [START]
var scene_entity_editor = "res://Other/Scenes/Entity Editor/entity_editor.tscn"
var scene_entity_editor_behavior_button_int_float = "res://Other/Scenes/Entity Editor/menu_entity_editor_behavior_button_int_float.tscn"
var scene_entity_editor_behavior_button_bool = "res://Other/Scenes/Entity Editor/menu_entity_editor_behavior_button_bool.tscn"
var scene_entity_editor_behavior_button_Array = "res://Other/Scenes/Entity Editor/menu_entity_editor_behavior_button_Array.tscn"
var scene_menu_entity_editor_choices = "res://Other/Scenes/Entity Editor/menu_entity_editor_choices.tscn"
var scene_ui_button_general_entity_editor_choice = "res://Other/Scenes/Entity Editor/ui_button_general_entity_editor_choice.tscn"

var entity_editor_icon_speed = "res://Assets/Graphics/icons/speed.png"
var entity_editor_icon_acceleration_multiplier_x = "res://Assets/Graphics/icons/acceleration_multiplier_x.png"

var entity_editor_icon_on_floor_bounce = "res://Assets/Graphics/icons/on_floor_bounce.png"
var entity_editor_icon_on_wall_bounce = "res://Assets/Graphics/icons/on_wall_bounce.png"

var entity_editor_icon_ignore_gravity = "res://Assets/Graphics/icons/ignore_gravity.png"
var entity_editor_icon_on_timeout_change_ignore_gravity = "res://Assets/Graphics/icons/on_timeout_change_ignore_gravity.png"
var entity_editor_icon_on_timeout_change_ignore_gravity_cooldown = "res://Assets/Graphics/icons/on_timeout_change_ignore_gravity_cooldown.png"

var entity_editor_icon_movement_type = "res://Assets/Graphics/icons/movement_type.png"

var entity_editor_icon_on_death_spawn_entity = "res://Assets/Graphics/icons/on_death_spawn_entity.png"
var entity_editor_icon_on_death_spawn_entity_scene = "res://Assets/Graphics/icons/on_death_spawn_entity_scene.png"
var entity_editor_icon_on_death_spawn_entity_quantity = "res://Assets/Graphics/icons/on_death_spawn_entity_quantity.png"
var entity_editor_icon_on_death_spawn_entity_throwAround = "res://Assets/Graphics/icons/on_death_spawn_entity_throwAround.png"
var entity_editor_icon_on_death_spawn_entity_velocity = "res://Assets/Graphics/icons/on_death_spawn_entity_velocity.png"

var entity_editor_icon_on_timeout_death = "res://Assets/Graphics/icons/on_timeout_death.png"
var entity_editor_icon_on_timeout_death_cooldown = "res://Assets/Graphics/icons/on_timeout_death_cooldown.png"

# Entity editor - [END]

var scene_start_area = "res://Levels/overworld_factory.tscn"
var scene_starship_nexus = "res://Levels/nexus_starship.tscn"
var scene_first_level = "res://Levels/MAIN_1.tscn"

var scene_biome_transition_items = "res://Levels/nexus_transition_items.tscn"


# Various lists (General):
# Note: This section needs to be at the bottom because it creates references to many variables, and needs them all to be ready at the time it does.
var l_sfx_menu_stabilize : Array = [sfx_mechanical, sfx_mechanical2, sfx_mechanical2, sfx_powerUp, sfx_powerUp2]


var entity_editor_preview : Node


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	
	debug4.connect(on_debug4)
	
	# Entity Editor - [START]
	
	if gameState_roguelord:
		var f_entity_editor_preview = load("res://Other/Scenes/entity_editor_preview.tscn").instantiate()
		f_entity_editor_preview.entity_editor_preview = true
		
		Overlay.add_child(f_entity_editor_preview)
		await get_tree().create_timer(1.0, true).timeout
		entity_editor_preview = get_tree().get_first_node_in_group("entity_editor_preview")
		if Globals.weapon["apply_default"] or Globals.gameState_debug: # Apply default values if the entity has never been edited.
			for property_name in Globals.l_available_property_name:
				Globals.weapon.get_or_add(property_name, Globals.get("l_" + property_name + "_button_info")["behavior_value"])
				
				Globals.weapon["apply_default"] = false # From this point, the default property values ("l_property_name_button_info[behavior_value]") will not be applied every time the entity editor spawns.
		
		if not is_instance_valid(Globals.entity_editor_preview) : return
		
		for property_name in Globals.weapon:
			if property_name == "none" : continue
			
			Globals.entity_editor_preview.set(property_name, Globals.weapon[property_name])
	
	# Entity Editor - [END]
	
	l_animation_name_all = []
	var animation_all = load("res://Other/Scenes/animation_all.tscn").instantiate()
	for animation_library in animation_all.get_animation_library_list():
		for animation_name in animation_all.get_animation_library(animation_library).get_animation_list():
			l_animation_name_all.append(animation_library + "/" + animation_name)
	
	l_animation_name_general_all = []
	var animation_general = load("res://Other/Scenes/animation_general.tscn").instantiate()
	for animation_library in animation_general.get_animation_library_list():
		for animation_name in animation_general.get_animation_library(animation_library).get_animation_list():
			l_animation_name_general_all.append(animation_name)
	
	l_animation_name_gear_all = []
	var animation_gear = load("res://Other/Scenes/animation_gear.tscn").instantiate()
	for animation_library in animation_gear.get_animation_library_list():
		for animation_name in animation_gear.get_animation_library(animation_library).get_animation_list():
			l_animation_name_gear_all.append(animation_name)
	
	
	if gameState_debug:
		block_recording = true
		block_online = true
	
	if gameState_level:
		var filepath_player_info = dirpath_userdata + "/" + "player_info.json"
		if not FileAccess.file_exists(filepath_player_info) : handle_spawn_menu(false)
	
	#if gameState_debug : Globals.debug_mode = true
	
	SaveData.create_dir_saves()
	
	SaveData.load_playerData()
	SaveData.load_levelSet()
	
	reload_lists_general()
	
	gameState_changed.connect(on_gameState_changed)
	
	if true or not gameState_debug: # Timers created by the script cause errors when the script is modified at runtime.
		refreshed0_5.connect(on_refreshed0_5)
		refreshed1_0.connect(on_refreshed1_0)
		refreshed2_0.connect(on_refreshed2_0)
		refreshed4_0.connect(on_refreshed4_0)
		
		refresh0_5()
		refresh1_0()
		refresh2_0()
		refresh4_0()
	
	reassign_general()
	
	main_scene = get_tree().current_scene
	main_scene_filepath = main_scene.scene_file_path
	
	spawn_camera_if_none()
	
	await get_tree().create_timer(1.0, true).timeout
	
	update_player_info(false)
	update_window_size(true)
	gameState_justStarted = false
	
	main_scene_changed.emit()
	
	await get_tree().create_timer(2.0, true).timeout
	
	Globals.server_to_dirpath(Globals.d_recordings_online)


signal LMB

func _physics_process(delta):
	if Input.is_action_just_pressed("LMB"):
		LMB.emit()
	
	get_mouse_position()
	handle_zoom(delta)
	
	# Combined actions (two keys or more) need to be here, as they seem to duplicate inputs when put in _input().
	if Input.is_action_just_pressed("debug_mode"):
		debug_mode = opposite_bool(debug_mode)
		
		SaveData.delete_file("player_info.json", DirAccess.open(dirpath_userdata))
		SaveData.player_name = "none"
		
		if debug_mode:
			message("Debug mode activated. You can toggle debug player movement with ALT + C, as well as use numerous debug helper features, by pressing 1, 2, 3, etc. while holding the ALT key.", 0, Vector2(0, -584), 16, 2)
			message_debug("Debug mode enabled.")
			Overlay.animation("white_fade_out", 2.0)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
		else:
			message("Debug mode disabled.")
			message_debug("Debug mode disabled.")
			Overlay.animation("black_fade_out", 2.0)
			Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
		
		#if get_node_or_null("/root/World"): # Execute only if a level is currently loaded.
		if Player : Globals.player_heal.emit(999)
	
	elif Input.is_action_just_pressed("debug_game_state"):
		gameState_debug = opposite_bool(gameState_debug)
		
		if gameState_debug:
			message("Debug game state activated. You now have access to (among other things) general debug commands triggered by pressing the NUMBER KEYS. The effect of each NUMBER KEY is context-sensitive, and changes most often when the main scene is changed (like entering a LEVEL from a MENU).", 0, Vector2(0, -640), 16, 2)
			message_debug("Debug game state is active.")
			Overlay.animation("white_fade_out", 2.0)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
		else:
			message("Debug game state disabled.")
			message_debug("Debug game state is inactive.")
			Overlay.animation("black_fade_out", 2.0)
			Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
	
	elif Input.is_action_just_pressed("debug_console"):
		get_tree().debug_collisions_hint = opposite_bool(get_tree().debug_collisions_hint)
		dm("Debug collision visibility has been set to: " + str(get_tree().debug_collisions_hint), clamp(int(get_tree().debug_collisions_hint) * 5, 1, 5))
		
		if is_instance_valid(World):
			if World.has_node("background"):
				World.get_node("background").queue_free()

func _input(event: InputEvent) -> void:
	handle_actions() # Handles global functions executed on triggering an action.
	
	if event is InputEventScreenTouch:
		if len(get_tree().get_nodes_in_group("mobile_touch_controls")) == 0:
			Globals.spawn_scenes(Overlay, "res://Other/Scenes/touch_controls.tscn", 1, Vector2(0, 0), -1)


func handle_actions():
	if Input.is_action_just_pressed("restart") and not gameState_typing:
		if not Input.is_action_pressed("alt"):
			if not (gameState_entityEditor and not Input.is_action_pressed("ctrl")):
				reload_level_scene(false)
	
	if Input.is_action_just_pressed("menu_start_screen"):
		change_main_scene(scene_start_screen)
	
	elif Input.is_action_just_pressed("menu") and not gameState_typing:
		handle_spawn_menu(true)
	
	elif Input.is_action_just_pressed("pause") and not gameState_typing:
		toggle_pause()
	
	elif Input.is_action_just_pressed("M"):
		toggle_mute()
	
	
	handle_debug_actions()
	handle_toggle_debug_movement()
	
	handle_debug_tools()
	
	
	if Input.is_action_just_pressed("quicksave"):
		SaveData.save_levelState(level_id, int(SaveData.slot_current))
	elif Input.is_action_just_pressed("quickload"):
		SaveData.load_levelState(level_id, int(SaveData.slot_current))
	
	
	elif Input.is_action_pressed("ctrl"):
		for x in range(10):
			if Input.is_action_just_pressed(str(x)):
				dm(str("Saving a quicksave (quicksave id: '%s')." % x))
				SaveData.save_levelState(level_id, x)
	
	elif Input.is_action_pressed("shift"):
		
		for x in range(10):
			if Input.is_action_just_pressed(str(x)):
				await Overlay.animation("black_fade_in", 1.0, false, true)
				
				dm(str("Loading a quicksave (quicksave id: '%s')." % x))
				SaveData.load_levelState(level_id, x)
				
				Overlay.animation("black_fade_out", 2.0, false, false)


func reassign_general():
	update_main_scene()
	
	if has_node("/root/World"):
		World = $/root/World
		if World.has_node("Player"):
			Player = World.get_node("Player")
	
	Overlay.reassign_general()
	
	return [World, Player]


var block_change_main_scene : bool = false

# Do not change the required type of the "scene_filepath" variable, as there may still be calls passing it as a [PackedScene].
func change_main_scene(scene_filepath, _instant : bool = false, anim_name : String = "black_fade_in", _anim_delay : float = 0.0):
	if block_change_main_scene : return
	block_change_main_scene = true
	
	if scene_filepath is PackedScene:
		var scene = scene_filepath.instantiate()
		scene_filepath = scene.scene_file_path
		scene.queue_free()
	
	#if debug_mode:
		#anim_name = "none"
		#instant = true
	
	Globals.message_debug("Changing the Main Scene to %s" % scene_filepath)
	
	if is_instance_valid(Player):
		Player.collision_main.shape.extents = Player.collision_size
	
	#if anim_name != "none" : await Overlay.animation(anim_name, 0.25, false, opposite_bool(instant), anim_delay)
	if anim_name != "none" : await Overlay.animation(anim_name, 0.25, false, true, 0, false, "res://Other/Scenes/transition_gears.tscn", 1.0, Vector2(0, 0))
	
	await get_tree().create_timer(0.25, true).timeout
	
	#Overlay.animation(anim_name, 1.0, true, opposite_bool(instant), anim_delay)
	
	main_scene_previous_filepath = main_scene_filepath
	main_scene_next_filepath = scene_filepath
	
	get_tree().change_scene_to_packed(load(scene_filepath))
	
	await get_tree().create_timer(0.25, true).timeout
	
	main_scene_changed.emit()
	
	block_change_main_scene = false


var block_online : bool = true
var block_recording : bool = true

var level_entity_count : int = -1

# Important gameplay-related properties.

# Player:
var player_health : int = 100

var player_position : Vector2 = Vector2(0, 0)
var player_velocity : Vector2 = Vector2(0, 0)
var player_velocity_last : Vector2 = Vector2(0, 0) # Last velocity before the player had stopped moving.

var player_direction_x : int = 0 # Only horizontal.
var player_direction_x_active : int = 1 # Can never be equal to 0 (standing still).
var player_direction_y : int = 0 # Only vertical.
var player_direction_y_active : int = -1 # Can never be equal to 0 (floating in place).

# Score:
var level_score : int = 0 # Current level's score.
var score_multiplier : int = 1 # Main score multiplier, increased by means other than the combo system. It affects both combo score as well as the actual score.
var combo_score : int = 0
var combo_streak : int = 0 # Combo starts on collecting a collectible, damaging an enemy or various other actions performed by the player. It lasts a different amount of time depending on the action that started/prolonged it. The combo can be prolonged if player performs another action while it's already active, resetting the combo timer.
var combo_tier : int = 1
var combo_multiplier : int = 1 # Increases by 1 every 5 collectibles collected (or other specific actions performed) by the player during a combo, up to 10. (x1 during 1-5, x2 during 6-10, x3 during 11-15, x4 during 16-20, x5 during 21-25, x6 during 26-30, x7 during 31-35, x8 during 36-40, x9 during 41-45, and finally x10 during 46-50. The final - x11

var level_collected_collectibles : int = 0 # Collectibles collected in the current level.
var level_collected_majorCollectibles_module : int = 0
var level_collected_majorCollectibles_key : int = 0
var level_killed_enemies : int = 0

# The word "total" refers to the current level set.
var total_score : int = 0 # Current save slot's total score, combined across all overworld segments and all of the overworld's level set levels.
var true_total_score : int = 0 # Score combined across every level set's total score.

var total_collected_collectibles : int = 0 # Collectibles collected in the current level set.
var total_collected_majorCollectibles_module : int = 0
var total_collected_majorCollectibles_key : int = 0
var total_killed_enemies : int = 0

var level_collectibles : int = 0 # Total collectible count at the start of a level, not updated ever again, and independent on player progress.
var level_majorCollectibles_module : int = 0
var level_majorCollectibles_key : int = 0
var level_enemies : int = 0

var left_level_collectibles : int = 0 # Total collectibles existing right now in the current level, counted on entering a level and updated occasionally during gameplay (for instance, when destroying a box containing collectibles).
var left_level_majorCollectibles_module : int = 0
var left_level_majorCollectibles_key : int = 0
var left_level_enemies : int = 0

var total_collectibles : int = 0 # Total collectible count at the start of a level, not updated ever again, and independent on player progress.
var total_majorCollectibles_module : int = 0
var total_majorCollectibles_key : int = 0
var total_enemies : int = 0

var left_total_collectibles : int = 0 # Total collectibles existing right now in the current level, counted on entering a level and updated occasionally during gameplay (for instance, when destroying a box containing collectibles).
var left_total_majorCollectibles_module : int = 0
var left_total_majorCollectibles_key : int = 0
var left_total_enemies : int = 0

# Entity Editor - [START]
var weapon_main : String = "res://Projectiles/tie_charged.tscn"
var weapon_secondary : String = "none" # The name of the secondary projectile, which there is a specific amount of, unlike the complex main projectile that can have an uncountable amount of variation.
var weapon : Dictionary = {"apply_default" : true} # All the property values needed to construct the main projectile.
# Note: At some point, the "weapon" variable should be renamed to "weapon_custom", which is more accurate.

var weapon_main_unlocks : Dictionary = {
	# [unlock state, min value, max value]
	"speed" : [false, 0, 400],
	"acceleration_multiplier_x" : [false, 0, 1.0],
	"ignore_gravity" : [false, -1, -1], # The min/max value doesn't apply to [bool] type properties.
	"on_timeout_change_ignore_gravity" : [false, -1, -1],
	"on_timeout_change_ignore_gravity_cooldown" : [false, 0.05, 4.0],
	"on_wall_bounce" : [false, -1, -1],
	"on_floor_bounce" : [false, -1, -1],
	"movement_type" : [false, "move_x", "normal"],
	"on_death_spawn_entity" : [false, -1, -1],
	"on_death_spawn_entity_scene_filepath" : [false, "res://Projectiles/bomb.tscn", "res://Projectiles/spiky_ball.tscn"],
	"on_death_spawn_entity_quantity" : [false, 0, 1],
	"on_death_spawn_entity_add_velocity" : [false, Vector2(-250, -250), Vector2(250, 250)],
	"on_death_spawn_entity_add_velocity_range" : [false, [Vector2(-250, -250), Vector2(250, 250)]],
	"on_hit_spawn_entity" : [false, -1, -1],
	"on_hit_spawn_entity_scene_filepath" : [false, "res://Projectiles/bomb.tscn", "res://Projectiles/spiky_ball.tscn"],
	"on_hit_spawn_entity_quantity" : [false, 0, 1],
	"on_hit_spawn_entity_add_velocity" : [false, Vector2(-250, -250), Vector2(250, 250)],
	"on_hit_spawn_entity_add_velocity_range" : [false, [Vector2(-250, -250), Vector2(250, 250)]],
	"on_timeout_death" : [false, -1, -1],
	"on_timeout_death_cooldown" : [false, 0.05, 4.0],
	"on_spawn_copy_direction_x_player" : [false, -1, -1],
	"on_spawn_copy_direction_x_active_player" : [false, -1, -1],
	"copy_direction_x_player" : [false, -1, -1],
	"copy_direction_x_active_player" : [false, -1, -1],
	"direction_x" : [false, -1.0, 1.0],
	"set_player_attack_cooldown_value" : [false, 2.0, 8.0],
	"on_spawn_max_speed" : [false, -1, -1],
	"always_max_speed" : [false, -1, -1],
	"breakable" : [false, -1, -1]
	}

@onready var l_available_property_name = ["speed", "acceleration_multiplier_x", "ignore_gravity", "on_timeout_change_ignore_gravity", "on_timeout_change_ignore_gravity_cooldown", "on_wall_bounce", "on_floor_bounce", "movement_type", "on_death_spawn_entity", "on_death_spawn_entity_scene_filepath", "on_death_spawn_entity_quantity", "on_death_spawn_entity_add_velocity", "on_death_spawn_entity_add_velocity_range", "on_hit_spawn_entity", "on_hit_spawn_entity_scene_filepath", "on_hit_spawn_entity_quantity", "on_hit_spawn_entity_add_velocity", "on_hit_spawn_entity_add_velocity_range", "on_timeout_death", "on_timeout_death_cooldown", "on_spawn_copy_direction_x_player", "on_spawn_copy_direction_x_active_player", "copy_direction_x_player", "copy_direction_x_active_player", "direction_x", "set_player_attack_cooldown_value", "on_spawn_max_speed", "always_max_speed", "breakable"]

@onready var l_speed_button_info : Dictionary = {"behavior_name" : "Movement Speed", "behavior_value" : 200, "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_acceleration_multiplier_x_button_info : Dictionary = {"behavior_name" : "Acceleration", "behavior_value" : 1.0, "behavior_value_step" : 0.1, "behavior_value_min" : 0.25, "behavior_value_max" : 10.0, "behavior_available_options" : ["none"]}

@onready var l_on_wall_bounce_button_info : Dictionary = {"behavior_name" : "Bounce off the ground", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_on_floor_bounce_button_info : Dictionary = {"behavior_name" : "Bounce off the walls", "behavior_value" : false, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}

@onready var l_ignore_gravity_button_info : Dictionary = {"behavior_name" : "Ignore Gravity", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_on_timeout_change_ignore_gravity_button_info : Dictionary = {"behavior_name" : "Fall after a delay", "behavior_value" : false, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_on_timeout_change_ignore_gravity_cooldown_button_info : Dictionary = {"behavior_name" : "Fall delay", "behavior_value" : 1.0, "behavior_value_step" : 0.25, "behavior_value_min" : 0, "behavior_value_max" : 4.0, "behavior_available_options" : ["none"]}

@onready var l_movement_type_button_info : Dictionary = {"behavior_name" : "Movement type", "behavior_value" : "move_x", "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : Globals.l_entity_movement_limited}

@onready var l_on_timeout_death_button_info : Dictionary = {"behavior_name" : "Destroy after a delay", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_on_timeout_death_cooldown_button_info : Dictionary = {"behavior_name" : "Destruction cooldown", "behavior_value" : 1, "behavior_value_step" : 4, "behavior_value_min" : 0.0, "behavior_value_max" : 12.0, "behavior_available_options" : ["none"]}

@onready var l_on_death_spawn_entity_button_info : Dictionary = {"behavior_name" : "Leave object after death", "behavior_value" : false, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_on_death_spawn_entity_scene_filepath_button_info : Dictionary = {"behavior_name" : "Chosen object", "behavior_value" : "res://Enemies/pursuitron.tscn", "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : Globals.l_entity}
@onready var l_on_death_spawn_entity_quantity_button_info : Dictionary = {"behavior_name" : "Object quantity", "behavior_value" : 1, "behavior_value_step" : 1, "behavior_value_min" : 0, "behavior_value_max" : 15, "behavior_available_options" : ["none"]}
@onready var l_on_death_spawn_entity_add_velocity_button_info : Dictionary = {"behavior_name" : "Object's throw direction", "behavior_value" : Vector2(0, 0), "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_on_death_spawn_entity_add_velocity_range_button_info : Dictionary = {"behavior_name" : "Object's throw variability range", "behavior_value" : [Vector2(-400, -400), Vector2(400, 400)], "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_on_death_spawn_entity_pos_offset_button_info : Dictionary = {"behavior_name" : "Object's relative position direction", "behavior_value" : Vector2(0, 0), "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_on_death_spawn_entity_pos_offset_range_button_info : Dictionary = {"behavior_name" : "Object's relative position variability range", "behavior_value" : [Vector2(-50, -600), Vector2(-400, 600)], "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}

@onready var l_on_hit_spawn_entity_button_info : Dictionary = {"behavior_name" : "Leave object after hit", "behavior_value" : false, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_on_hit_spawn_entity_scene_filepath_button_info : Dictionary = {"behavior_name" : "Chosen object", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : Globals.l_entity}
@onready var l_on_hit_spawn_entity_quantity_button_info : Dictionary = {"behavior_name" : "Object quantity", "behavior_value" : 1, "behavior_value_step" : 1, "behavior_value_min" : 0, "behavior_value_max" : 15, "behavior_available_options" : ["none"]}
@onready var l_on_hit_spawn_entity_add_velocity_button_info : Dictionary = {"behavior_name" : "Object's throw direction", "behavior_value" : Vector2(0, 0), "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_on_hit_spawn_entity_add_velocity_range_button_info : Dictionary = {"behavior_name" : "Object's throw variability range", "behavior_value" : [Vector2(0, 0), Vector2(0, 0)], "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_on_hit_spawn_entity_pos_offset_button_info : Dictionary = {"behavior_name" : "Object's relative position direction", "behavior_value" : Vector2(0, 0), "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_on_hit_spawn_entity_pos_offset_range_button_info : Dictionary = {"behavior_name" : "Object's relative position variability range", "behavior_value" : [Vector2(0, 0), Vector2(0, 0)], "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}

@onready var l_on_spawn_copy_direction_x_player_button_info : Dictionary = {"behavior_name" : "Start direction matches that of the player", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_on_spawn_copy_direction_x_active_player_button_info : Dictionary = {"behavior_name" : "But it cannot be inactive", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_copy_direction_x_player_button_info : Dictionary = {"behavior_name" : "Direction matches that of the player, at all times", "behavior_value" : false, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_copy_direction_x_active_player_button_info : Dictionary = {"behavior_name" : "But it cannot be inactive", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_direction_x_button_info : Dictionary = {"behavior_name" : "Start direction", "behavior_value" : 1, "behavior_value_step" : 1, "behavior_value_min" : -1, "behavior_value_max" : 1, "behavior_available_options" : ["none"]}

@onready var l_set_player_attack_cooldown_value_button_info : Dictionary = {"behavior_name" : "Spawn cooldown", "behavior_value" : 1.5, "behavior_value_step" : 0.1, "behavior_value_min" : 0.1, "behavior_value_max" : 4.0, "behavior_available_options" : ["none"]}

@onready var l_on_spawn_max_speed_button_info : Dictionary = {"behavior_name" : "Start at maximum speed", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_always_max_speed_button_info : Dictionary = {"behavior_name" : "Always at top speed", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}

@onready var l_breakable_button_info : Dictionary = {"behavior_name" : "Breakable and bouncy", "behavior_value" : false, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}

# Unused: - [START]
@onready var l_int_float_button_info : Dictionary = {"behavior_name" : "Movement Speed", "behavior_value" : 400, "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_bool_button_info : Dictionary = {"behavior_name" : "Leave object after hit", "behavior_value" : false, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : [true, false]}
@onready var l_Array_String_button_info : Dictionary = {"behavior_name" : "Chosen object", "behavior_value" : true, "behavior_value_step" : -1, "behavior_value_min" : -1, "behavior_value_max" : -1, "behavior_available_options" : Globals.l_entity}
@onready var l_Vector2_button_info : Dictionary = {"behavior_name" : "Object's relative position direction", "behavior_value" : Vector2(0, 0), "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
@onready var l_Array_Vector2_range_button_info : Dictionary = {"behavior_name" : "Object's relative position variability range", "behavior_value" : [Vector2(-50, -600), Vector2(-400, 600)], "behavior_value_step" : 25, "behavior_value_min" : -1000, "behavior_value_max" : 1000, "behavior_available_options" : ["none"]}
# Unused: - [END]

var choosen_movement_type = "move_x"
var choosen_family = "Player"

var weapon_blocked = false

func update_entity():
	Globals.weapon = {"apply_default" : true}
	
	for property_name in Globals.l_available_property_name:
		Globals.weapon.get_or_add(property_name, entity_editor_preview.get(property_name))

# Entity Editor - [END]

# Quickselect - [START] # Should be renamed to "inventory".
# ["example.tscn" (scene_filepath), 99 (quantity), 4 (rarity : 0-4), 100.0 (durability : 0.0-9999.9)]
var qs_collected_items : Array = []
var qs_l_collected_item_info : Array = [] # A simple list used just for performance reasons. It is updated inside the Player ("func update_inventory():") every 4 seconds, and any item duplicates are handled there as well.

# unused?
var qs_list_weapon_name : Array = ["tie_charged", "iceball_shard_small", "iceball_into_shards_on_timeout", "iceball_shards_on_landed", "fireball", "fireball_into_bomb", "fireball_into_bombs_over_time", "fire", "flamethrower", "saw", "boomerang", "bomb", "rocket", "saw_small"]

var qs_item_info_tie_charged : Dictionary = {"item_scene_filepath" : load("res://Projectiles/tie_charged.tscn"), "icon_rect" : Rect2(384.0, 256.0, 128, 128)}
var qs_item_saved_tie_charged : Dictionary = {"item_level" : -1} # Item level of -1 means that the item has not yet been unlocked for quickselect.
var qs_item_info_ice_shard : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_ice_shard : Dictionary = {"item_level" : -1}
var qs_item_info_ice_spiky_ball : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_ice_spiky_ball : Dictionary = {"item_level" : -1}
var qs_item_info_fireball : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_fireball : Dictionary = {"item_level" : -1}
var qs_item_info_fire : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_fire : Dictionary = {"item_level" : -1}
var qs_item_info_flamethrower : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_flamethrower : Dictionary = {"item_level" : -1}
var qs_item_info_saw : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_saw : Dictionary = {"item_level" : -1}
var qs_item_info_boomerang : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_boomerang : Dictionary = {"item_level" : -1}
var qs_item_info_bomb : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_bomb : Dictionary = {"item_level" : -1}
var qs_item_info_rocket : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_rocket : Dictionary = {"item_level" : -1}
var qs_item_info_saw_small : Dictionary = {"item_scene_filepath" : load("res://Projectiles/gear_chase_player_xy.tscn"), "icon_rect" : Rect2(384.0, 640.0, 64, 64)}
var qs_item_saved_saw_small : Dictionary = {"item_level" : -1}
# Quickselect - [END]

var gravity = 1.0

var level_time = 0.0 # Current level's playtime.
var level_time_seconds : int = 0
var level_time_minutes : int = 0
var level_time_hours : int = 0
var level_damage_taken = 0.0 # Current level's player damage.


# Signals:
# Combo streak extenders:
signal combo_refreshed(time)

signal entity_collected # 2 seconds.
signal entity_hit # 0.5 seconds.
signal entity_killed # 6 seconds. Should not apply if the death is a box being broken.

# These signals are emitted after an action related to the player is performed.
signal projectile_shot
signal projectile_charged
signal checkpoint_activated
signal exit_activated
signal powerUp_activated
signal transformation_activated
signal combo_reset
signal combo_reduced
signal score_reset
signal score_reduced
signal can_standUp # Used in the player dash logic.
signal max_scoreMultiplier_reached
signal max_score_reached
signal level_started
signal level_finished

signal collected_weapon
signal collected_secondary

# These signals are emitted after an action is performed.
signal HUD_update_general
signal levelState_saved # Only one level is saved here at a time. Level State refers to objects (and their state) inside of a level and other persistent aspects of it, to be restored when player comes back to an already visited overworld level, or loading a quicksave.
signal levelState_loaded
signal playerData_saved # Various otherworld player info like health, score, unlocks, etc.
signal playerData_loaded
signal levelSet_saved # Information about every Level Set in the game.
signal levelSet_loaded
signal gameState_changed
signal main_scene_changed
signal debug_refresh # Emitted on pressing the "`" key (spawn debug tools).
signal debug_display_messages_opened
signal debug_display_messages_closed
signal debug_display_values_opened
signal debug_display_values_closed
signal player_death
signal player_respawned
signal reset_puzzle_activated
signal reset_puzzle_finished

# Emitting these signals from anywhere will cause the game to perform an action.
signal player_damage(value)
signal player_kill
signal player_heal(value)
signal update_player_health

signal save_playerData
signal save_levelSet(levelSet_name)
signal save_levelState(levelState_name)

signal quicksave(slot_number : int)
signal quickload(slot_number : int)

signal play_music_random

signal combo_end
signal not_enough_score


var settings_quicksaves = false
var settings_volume_music = 0.75
var settings_volume_sfx = 0.5
var settings_level_object_active_range : int = 1000
var settings_chunk_entity_threshold : int = 250

var camera_add_zoom : Vector2 = Vector2(0.5, 0.5)
var camera_add_offset : Vector2 = Vector2(0, 0)


var save_player_position_x = player_position[0]
var save_player_position_y = player_position[1]
var save_level_score = level_score


# Background changes during gameplay.
signal trigger_bg_change_entered
signal trigger_bg_move_entered
signal bg_change_finished

var bg_main_filepath = d_backgrounds + "/bg_castle.png"
var bg_front_filepath = d_backgrounds + "/bg_empty.png"
var bg_front2_filepath = d_backgrounds + "/bg_empty.png"
var bg_back_filepath = d_backgrounds + "/bg_empty.png"
var bg_back2_filepath = d_backgrounds + "/bg_empty.png"

# These are used only for state save/load. - [START]
var bg_main_visible_filepath = d_backgrounds + "/bg_castle.png"
var bg_front_visible_filepath = d_backgrounds + "/bg_empty.png"
var bg_front2_visible_filepath = d_backgrounds + "/bg_empty.png"
var bg_back_visible_filepath = d_backgrounds + "/bg_empty.png"
var bg_back2_visible_filepath = d_backgrounds + "/bg_empty.png"

var bg_main_hidden_filepath = d_backgrounds + "/bg_castle.png"
var bg_front_hidden_filepath = d_backgrounds + "/bg_empty.png"
var bg_front2_hidden_filepath = d_backgrounds + "/bg_empty.png"
var bg_back_hidden_filepath = d_backgrounds + "/bg_empty.png"
var bg_back2_hidden_filepath = d_backgrounds + "/bg_empty.png"
# These are used only for state save/load. - [END]

var bg_main_offset_target = Vector2(0, 0)
var bg_front_offset_target = Vector2(0, 0)
var bg_front2_offset_target = Vector2(0, 0)
var bg_back_offset_target = Vector2(0, 0)
var bg_back2_target = Vector2(0, 0)

var bg_main_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_edge_black.png"
var bg_front_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"
var bg_front2_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"
var bg_back_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"
var bg_back2_edge_top_filepath = "res://Assets/Graphics/backgrounds/bg_empty.png"

var bg_main_repeat_y = false
var bg_front_repeat_y = false
var bg_front2_repeat_y = false
var bg_back_repeat_y = false
var bg_back2_repeat_y = true


# Main scene refers to the current root scene (the parent node at the top of the node tree).
@onready var main_scene = get_parent()
@onready var main_scene_filepath = main_scene.scene_file_path
@onready var main_scene_next_filepath = main_scene.scene_file_path
@onready var main_scene_previous_filepath = main_scene.scene_file_path


# World states:
var worldState_justStartedNewGame = false
var worldState_leftStartArea = false

# Game states:
var gameState_level = false
var gameState_levelSet_screen = false
var gameState_start_screen = false

var gameState_debug = true # This should only ever be equal to "true" if the game is currently being edited.

var gameState_typing = false # Should be true when the player is inputting text. Used to block the function of "letter" keys, like "P", used to pause the game.
var gameState_justStarted = true # This is only true if the game has been running for a few seconds in total.

var gameState_portalord : bool = false
var gameState_leaderlord : bool = false
var gameState_roguelord : bool = true

var gameState_tetronaut : bool = false
var gameState_entityEditor : bool = false
var gameState_memeMode : bool = false


# Debug:
var on_key_spawn_entity_filepath : String = "res://Collectibles/apple.tscn"
var on_key_spawn_entity_filepath_category : String = "Collectibles"
var on_key_spawn_entity_filepath_l_category : Array = ["Collectibles", "Enemies", "Boxes", "Projectiles", "Blocks"]
var on_key_spawn_entity_filepath_l_blocked : Array = []


# Sound effects manager should be the main way used to play short sounds. Note that each entity has its own sound manager, and that the world node has a single music manager, as well as one ambience manager.
# Use this signal to request a global sound effect to be played. For entities, call each entity's local "sfx_play(file, volume, pitch, fade)" function when you want it to play one or multiple sound effects.
signal sfx(file, volume, pitch)
signal sfx_combined(file1, volume1, pitch1, file2, volume2, pitch2, file3, volume3, pitch3, file4, volume4, pitch4) # Use this signal to create a global "combined" sound effect (see the sfx manager's "sfx_combined_play(file1, volume1, pitch1, fade1, file2, pitch2, etc.)" function to see how it's created.


# Inventory appears in the bottom left corner of the screen on collecting an active item. Only one can be selected at a time.
var inventory_selected = 1
var inventory_item_scene = null
var inventory_item_icon = null


# Message sign is an entity that when touched, causes a message box to appear on the screen.
signal sign_message_touched
var sign_message_text = "none"


# Level Set is the screen where you can select a level to play.
var levelSet_name = "Main Levels"
var levelSet_id = "MAIN"
var levelSet_nextLevel = -1 # This should have a value of the FURTHEST level finished in a Level Set + 1, so the game knows which level is the latest unlocked by the player (All levels up to this one will be unlocked on the Level Set screen).
var level_name = "none"
var level_id = "MAIN_1" # Each level ID follows this naming method: [LEVEL SET ID]_[LEVEL_ID].
var level_number = 1
var level_topRankScore = -1
var level_type = "none"


var load_playerData = true
var load_levelSet = true
var load_levelState = true


# Game modes:
var mode_challenge_active : bool = false
var mode_score_attack_active : bool = false
var mode_collect_note_active : bool = false


# Transition refers to a trigger that is usually placed at the borders of overworld levels to connect them. Note that the transition trigger needs to be named %"Transition[id]", and its id (int) has to match the id of the transition placed in another overworld level.
var transition_triggered = false # True if player has just left a level through a level transition (overworld areas are connected through transitions). The value is set back to false when starting a level, right after the level checks whether to spawn the player at a transition or a checkpoint/start point.
var transition_next = -1 # The player will be placed at the transition with this id (%"Transition[id]").
var transition_offset = Vector2(0, 0) # Spawn position offset.


# Debug:
var debug_mode : bool = false

var debug_show_unloader_range : bool = false
var debug_force_camera_zoom : bool = false
var debug_force_camera_zoom_value : float = -1.0
var debug_hide_screen_transitions : bool = false



var debug_magicProjectiles = false
var debug_deleteSaves = false

# Debug values displayed on the debug screen.
var test
var test2
var test3
var test4


# Recording:
var recording_autostart = false

var recorder_recording_active : bool = false
var recorder_playback_active : bool = false

signal recorder_started_recording
signal recorder_stopped_recording
signal recorder_started_playback
signal recorder_stopped_playback

# Alternative controls.
var mobile_touch_controls_active : bool = false

# Text displays:
# Only one message can be displayed at a time. Message display is located in the (global) Overlay node.
@onready var display_messages_queued : Array = []

signal messages_refresh # Forces all message displays to refresh when emitted.
signal messages_added
signal messages_removed
signal messages_debug_added
signal messages_debug_removed

func message(message_text, pause_duration : float = 0.0, message_add_pos : Vector2 = Vector2(0, 0), anim_hide_cooldown : float = 8.0, anim_speed_scale : float = 1.0, camera_target_offset : Vector2 = Vector2(64, 64), camera_target_zoom : Vector2 = Vector2(3, 3), camera_target_rotation : float = 10.0, camera_start_speed_multiplier : float = 0.01):
	#display_messages_queued.append(str(text))
	#messages_added.emit() # This is a signal from this script (Globals.gd).
	Overlay.reassign_general()
	Overlay.hud_display_messages.message_show(str(message_text), pause_duration, message_add_pos, anim_hide_cooldown, anim_speed_scale, camera_target_offset, camera_target_zoom, camera_target_rotation, camera_start_speed_multiplier)

# Debug display loads in only when this array has any value inside of it. The values will get added to the display's text container one after another, and when there are none to add anymore, it will disappear after a time.
@onready var display_messages_debug_queued : Array = ["Welcome to the debug message display!//99i//1.0s//8t", "All debug messages will be shown here for a while, as well as printed to the console.//99i//1.5s//8t"]
var display_messages_debug_active : bool = false

func message_debug(text, importance = "none", remove_cooldown : float = -1.0):
	if not display_messages_debug_active : return
	
	#if importance is String and importance == "debug":
	print("DM: " + str(text))
	
	display_messages_debug_queued.append(str(text) + str("[/BREAK/]%si" % importance) + str("[/BREAK/]%st" % remove_cooldown)) # Note that the "%s" is replaced by what is after the "%" at the end.
	Globals.messages_debug_added.emit()

func dm(text, importance = "none", remove_cooldown : float = -1.0): # This function clone is just for typing convenience.
	message_debug(text, importance, remove_cooldown)


# Lists (Array) of various entity properties, used for randomization purposes.
# These lists contain word based properties (String).

#@onready var list_weapon = ["basic", "short_shotDelay", "ice", "fire", "destructive_fast_speed", "veryFast_speed", "phaser"]
#@onready var list_secondaryWeapon = ["basic", "fast"]
#@onready var list_potion = ["rooster", "bird", "chicken"]


# Randomization:
#func randomize_everything():
	# Prepare lists:
	
	# Sprites:
	#l_sprite_entity = prepare_list_all("Assets/Graphics/sprites/packed/collectibles", [])
	#
	## Entities:
	#l_sprite_collectible = prepare_list_all("Collectibles", [])
	#l_sprite_enemy = prepare_list_all("Enemies", [])
	#l_sprite_box = prepare_list_all("Boxes", [])
	#l_sprite_block = prepare_list_all("Blocks", [])
	#l_sprite_projectile = prepare_list_all("Projectiles", ["charged", "lethalBall"])
	#
	#
	#l_entity = l_collectible + l_box + l_block + l_enemy + l_projectile
	
	
	##properties
	#collectibleScoreValue = randi_range(0, 25000)
	#give_score = applyRandom_falseTrue(1, 6)
	#animation_always = applyRandom_falseTrue(1, 4)
	#floating = applyRandom_falseTrue(1, 4)
	#is_key = applyRandom_falseTrue(3, 1)
	#collectable = applyRandom_falseTrue(1, 9)
	#loop_anim = applyRandom_fromList("list_loop_anim", -1)
	#hp = randi_range(1, 5)
	#damageValue = randi_range(0, 3)
	#is_shrineGem = applyRandom_falseTrue(1, 4)
	#shrineGem_destructible = applyRandom_falseTrue(2, 1)
	#shrineGem_giveScore = applyRandom_falseTrue(1, 4)
	#shrineGem_spawnItems = applyRandom_falseTrue(1, 5)
	#shrineGem_openPortal = applyRandom_falseTrue(4, 1)
	#shrineGem_particle_amount = randi_range(0, 300)
	#shrineGem_portal_level_ID = applyRandom_fromList("list_level_ID", -1)
	#shrineGem_level_filePath = str("res://Levels/", shrineGem_portal_level_ID, ".tscn")
	#shrineGem_is_finalLevel = applyRandom_falseTrue(7, 1)
	#shrineGem_checkpoint_offset = Vector2(randi_range(-320, 320), randi_range(-320, 320))
	#is_specialApple = applyRandom_fromList("list_special_apple_type", -1)
	#is_temporary_powerup = applyRandom_falseTrue(5, 1)
	#temporary_powerup = applyRandom_fromList("list_temporary_powerup", -1)
	#temporary_powerup_duration = randf_range(0.5, 15)
	#spawnedAmount = randi_range(1, 12)
	#item_posSpread = randi_range(-200, 200)
	#item_velSpread = randi_range(-600, 600)
	#item_scene = load(applyRandom_fromList("list_bonusBox_item_scene", -1))
	#is_gift = applyRandom_falseTrue(6, 1)
	#inventory_item_scene = preload("res://Other/Scenes/User Interface/Inventory/inventoryItem.tscn")
	#inventory_itemToSpawn = load(applyRandom_fromList("list_bonusBox_item_scene", -1))
	#inventory_texture_region = Rect2(0, 0, 0, 0)
	#is_weapon = applyRandom_falseTrue(3, 1)
	#is_SecondaryWeapon = applyRandom_falseTrue(3, 1)
	#weapon_type = applyRandom_fromList("list_weapon", -1)
	#attack_delay = randf_range(0.1, 3)
	#secondaryWeapon_type = applyRandom_fromList("list_secondaryWeapon", -1)
	#secondaryAttack_delay = randf_range(0.1, 3)
	#is_healthItem = applyRandom_falseTrue(4, 1)
	#rotting = applyRandom_falseTrue(5, 1)
	#fall_when_button_pressed = applyRandom_falseTrue(6, 1)
	#is_potion = applyRandom_falseTrue(7, 1)
	#transform_into = applyRandom_fromList("list_potion", -1)
	#SPEED = randi_range(-200, 1600)
	#SLOWDOWN = randi_range(-100, 800)
	#GRAVITY_SCALE = randi_range(-2, 4)
	#
	#
	#modulate.r = randf_range(0, 1)
	#modulate.g = randf_range(0, 1)
	#modulate.b = randf_range(0, 1)
	#modulate.a = randf_range(0.75, 1)
	#
	#sprite.sprite_frames = load(applyRandom_fromList("list_sprite", -1))
	#main_collision.get_shape().radius = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame).get_size().y / 2
	#sprite.material.set_shader_parameter("Shift_Hue", randf_range(0, 1))
	#if applyRandom_falseTrue(6, 1):
		#scale.x = randi_range(0.05, 2)
		#scale.y = scale.x
	#if applyRandom_falseTrue(4, 1) : sprite.material = null


func prepare_list_all(directory_path : String, exclude : Array):
	var dir_path = "res://" + directory_path
	var dir = DirAccess.open(dir_path)
	var list = []
	
	if dir != null:
		var filenames = dir.get_files()
		
		for filename in filenames:
			if not filename.ends_with(".import") and not filename.ends_with(".gd") and not filename.ends_with(".tmp") and not filename.ends_with(".uid"):
				list.append(dir_path + "/" + filename)
		
		var count = -1
		for exclusion in exclude:
			count += 1
			for filename in list:
				if filename.contains(exclude[count]):
					list.erase(filename)
	
	else:
		pass
	
	return list


func spawn_scenes(target : Node, filepath, quantity : int = 1, pos_offset : Vector2 = Vector2(0, 0), remove_cooldown : float = 10.0, add_modulate : Color = Color(0, 0, 0, 0), add_scale : Vector2 = Vector2(0.0, 0.0), add_z_index : int = 0, properties_name : Array = [], properties_value : Array = [], add_velocity : Vector2 = Vector2(0, 0), add_velocity_range : Array = [Vector2(0, 0), Vector2(0, 0)], pos_offset_range : Array = [Vector2(0, 0), Vector2(0, 0)], add_scale_range : Array = [Vector2(0.0, 0.0), Vector2(0.0, 0.0)], add_scale_range_equal : bool = true, spawn_cooldown : float = 0.0, spawn_cooldown_range : Array = [0.0, 0.0], master_node : Node = target):
	if not is_instance_valid(target) : return
	
	var spawned_nodes : Array
	
	for x in range(quantity):
		if spawn_cooldown : await get_tree().create_timer(spawn_cooldown, true).timeout
		if spawn_cooldown_range != [0.0, 0.0] : await get_tree().create_timer(randf_range(spawn_cooldown_range[0], spawn_cooldown_range[1])).timeout
		
		var node
		
		if filepath is String : node = load(filepath).instantiate()
		else : node = filepath.instantiate()
		
		if "master_node" in node : if master_node != target : node.master_node = master_node
		
		if pos_offset : node.position += pos_offset
		
		if pos_offset_range != [Vector2(0, 0), Vector2(0, 0)]:
			node.position.x += randi_range(pos_offset_range[0].x, pos_offset_range[1].x)
			node.position.y += randi_range(pos_offset_range[0].y, pos_offset_range[1].y)
		
		if add_velocity : node.velocity += add_velocity
		
		if add_velocity_range != [Vector2(0, 0), Vector2(0, 0)]:
			node.velocity.x += randi_range(add_velocity_range[0].x, add_velocity_range[1].x)
			node.velocity.y += randi_range(add_velocity_range[0].y, add_velocity_range[1].y)
		
		if add_scale : node.scale += add_scale
		
		if add_scale_range != [Vector2(0, 0), Vector2(0, 0)]:
			add_scale_range[0] *= node.scale
			add_scale_range[1] *= node.scale
			node.scale.x += randf_range(add_scale_range[0].x, add_scale_range[1].x)
			node.scale.y += randf_range(add_scale_range[0].y, add_scale_range[1].y)
		
		if add_scale_range_equal : node.scale.y = node.scale.x
		
		# What the hell is this...?
		#if is_instance_valid(node) and is_instance_valid(master_node) : if master_node.scale.x < 1.0 : node.scale /= 0.5
		
		if add_modulate != Color(0, 0, 0, 0) : node.modulate += add_modulate
		if add_z_index != 0 : node.z_index += add_z_index
		
		#print_stack()
		#if node.name != "homing_square" : print(node.name, " - ", add_scale_range)
		#if node.name != "homing_square" : print(add_scale)
		
		var y = -1
		for property_name in properties_name:
			y += 1
			
			node.set(properties_name[y], properties_value[y])
		
		if not is_instance_valid(target) : return
		
		target.call_deferred("add_child", node)
		
		spawned_nodes.append(node)
	
	
	if remove_cooldown != -1:
		spawn_scenes_delete(spawned_nodes, remove_cooldown)
	
	return spawned_nodes

func spawn_scenes_delete(p_spawned_nodes, p_remove_cooldown):
	if p_remove_cooldown : await get_tree().create_timer(p_remove_cooldown, true).timeout
	
	for node in p_spawned_nodes:
		if node:
			node.queue_free()


func anim_glow(target : Node, _f_material, _duration):
	var tween1 = Tween
	var tween2 = Tween
	var tween3 = Tween
	var tween4 = Tween
	
	var random_scale = randi_range(0.25, 2)
	
	target.material = material
	
	tween1 = get_tree().create_tween().bind_node(target).set_trans(Tween.TRANS_LINEAR)
	tween2 = get_tree().create_tween().bind_node(target).set_trans(Tween.TRANS_BACK)
	tween3 = get_tree().create_tween().bind_node(target).set_trans(Tween.TRANS_SPRING)
	tween4 = get_tree().create_tween().bind_node(target).set_trans(Tween.TRANS_LINEAR)

	tween1.tween_property(target, "position:x", randi_range(-2000, 2000), randf_range(2, 4))
	tween2.tween_property(target, "position:y", randi_range(1000, 2000), randf_range(1.5, 3))
	tween3.tween_property(target, "rotation_degrees", randi_range(-720, 720), randf_range(1, 2))
	tween4.tween_property(target, "scale", Vector2(random_scale, random_scale), randf_range(1, 2))
	tween1.tween_property(target, "visible", false, 0)


var mouse_pos = Vector2(0, 0)

func get_mouse_position():
	mouse_pos = get_global_mouse_position()


func list_files_in_dirpath(directory_path : String, exclude : Array):
	var dir_path = "res://" + directory_path
	var dir = DirAccess.open(dir_path)
	var list = []
	
	if dir != null:
		var filenames = dir.get_files()
		
		for filename in filenames:
			if not filename.ends_with(".import") and not filename.ends_with(".gd") and not filename.ends_with(".uid"):
				list.append(dir_path + "/" + filename)
		
		var count = -1
		for exclusion in exclude:
			count += 1
			for filename in list:
				if filename.contains(exclude[count]):
					list.erase(filename)
	
	return list


# General tools - [START]

func get_random_bool(chance_true : float = 50.0):
	return randf_range(0.0, 100.0) < chance_true # Returns "true" if the rolled number is smaller than the one provided.

func random_bool(false_probability, true_probability):
	var randomized_number = randf_range(-false_probability, true_probability)
	if randomized_number <= 0 : return false
	else : return true

func opposite_bool(start_bool):
	if start_bool:
		return false
	else:
		return true

# Below function is useless as its a repeat of "pick_random()".
func random_from_list(list_name, list_length): #list length of -1 will include everything.
	var list = get(str(list_name))
	var randomized_ID : int
	
	if list_length != -1:
		randomized_ID = randi_range(0, list_length)
	else:
		randomized_ID = randi_range(0, len(list) - 1)
	
	var randomized_property = list[randomized_ID]
	return randomized_property

# General tools - [END]


signal debug1
signal debug2
signal debug3
signal debug4

func handle_debug_actions():
	if not debug_mode and not gameState_debug : return
	
	if Input.is_action_pressed("alt"):
		
		Globals.debug_show_unloader_range = false
		Globals.debug_force_camera_zoom = false
		Globals.debug_force_camera_zoom_value = 1.0
		Globals.debug_hide_screen_transitions = false
		
		if Input.is_action_just_pressed("attack_secondary"):
			for projectile in get_files("res://Projectiles/"):
				Globals.qs_collected_items.append([str("res://Projectiles/" + projectile), -1, -1, -1])
		
		elif Input.is_action_just_pressed("restart"):
			reload_level_scene(true)
		
		elif Input.is_action_just_pressed("C"):
			Player.debug_movement = opposite_bool(Player.debug_movement)
			Player.camera.position_smoothing_speed = 1.0
		
		
		if is_instance_valid(World) and is_instance_valid(Player):
			if Input.is_action_just_pressed("move_up"):
				reload_scene_files_general()
				on_key_spawn_entity_filepath = get_file_last_modified()
				smo("Reloaded entity scene files.")
			
			elif Input.is_action_just_pressed("move_down"):
				on_key_spawn_entity()
			
			elif Input.is_action_just_pressed("move_left"):
			
				if on_key_spawn_entity_filepath_l_blocked != []:
					on_key_spawn_entity_filepath_l_blocked.clear()
					smo("The blocked file list has been reset (relevant for ALT + D).", 2, main_scene, Vector2(0, -640))
					smo("The entity category has been reset.", 6, main_scene, Vector2(0, -128))
				
				else:
					on_key_spawn_entity_filepath = get_file_random()
					on_key_spawn_entity()
			
			elif Input.is_action_just_pressed("move_right"):
				if on_key_spawn_entity_filepath_l_blocked == []:
					on_key_spawn_entity_filepath_category = "Collectibles"
					if get_random_bool(50):
						if get_random_bool(50) : on_key_spawn_entity_filepath_category = "Enemies"
						elif get_random_bool(75) : on_key_spawn_entity_filepath_category = "Boxes"
						elif get_random_bool(25) : on_key_spawn_entity_filepath_category = "Projectiles"
						else : on_key_spawn_entity_filepath_category = "Blocks"
					
					smo(on_key_spawn_entity_filepath_category)
				
				#print(on_key_spawn_entity_filepath_l_blocked)
				var number_attempts : int = 0
				while on_key_spawn_entity_filepath in on_key_spawn_entity_filepath_l_blocked or not on_key_spawn_entity_filepath_category in on_key_spawn_entity_filepath:
					on_key_spawn_entity_filepath = get_file_random()
					#print(on_key_spawn_entity_filepath)
					
					number_attempts += 1
					if number_attempts > 1000:
						smo("Not enough files left to choose from.")
						break
				
				on_key_spawn_entity_filepath_l_blocked.append(on_key_spawn_entity_filepath)
				smo(clean_up(on_key_spawn_entity_filepath), 4, main_scene, Vector2(0, -128))
		
		
		if Input.is_action_just_pressed("1"):
		
			if Input.is_action_pressed("shift"):
				delete_all_level_objects()
			
			else:
				delete_all_entities()
		
		elif Input.is_action_just_pressed("2"):
			if not target_camera:
				target_camera = get_tree().get_first_node_in_group("camera")
				dm("Reassigning the camera target node.")
				camera_manual_active = true
				target_camera.position_smoothing_enabled = false
			
			if camera_manual_active:
				camera_manual_active = false
				target_camera.position_smoothing_enabled = true
				target_camera.position = Vector2(0, 0)
			
			else:
				camera_manual_active = true
				target_camera.position_smoothing_enabled = false
			
			dm("Debug camera manual mode has been set to: " + str(camera_manual_active), clamp(int(camera_manual_active) * 5, 1, 5))
		
		elif Input.is_action_just_pressed("3"):
			if is_instance_valid(Overlay) and get_random_bool(50):
				if is_instance_valid(Overlay.HUD) : Overlay.HUD.visible = opposite_bool(Overlay.HUD.visible)
			if is_instance_valid(World) and get_random_bool(50):
				if is_instance_valid(World.tileset_main) : World.tileset_main.visible = opposite_bool(World.tileset_main.visible)
		
		elif Input.is_action_just_pressed("4"):
			if Engine.time_scale == 1.0:
				if get_random_bool(75):
					Engine.time_scale = randf_range(1.25, 4.0)
				else:
					Engine.time_scale = randf_range(0.1, 0.9)
			else:
				Engine.time_scale = 1.0
			
			spawn_message_object(str("Engine time scale has been set to: %s." % Engine.time_scale))
			
			if is_instance_valid(Overlay.hud_player_experience):
				Overlay.hud_player_experience.level_current = 0
				Overlay.hud_player_experience.on_level_next()
		
		elif Input.is_action_just_pressed("5"):
			Globals.level_score = randi_range(-100000, 999999)
			Overlay.hud_player_experience.on_level_next()
			qs_collected_items = []
		
		elif Input.is_action_just_pressed("6"):
			#levelSet_id = "all"
			#change_main_scene(scene_levelSet_screen)
			
			change_main_scene(load("res://Levels/debug.tscn"))
		
		elif Input.is_action_just_pressed("8"):
			if get_window().content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT:
				get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
				message(str("Display resolution is: %s. Scaling is disabled." % window_size))
			elif get_window().content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED:
				get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
				message(str("Display resolution is: %s. Scaling is enabled (canvas items)." % window_size))
			elif get_window().content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS:
				get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
				message(str("Display resolution is: %s. Scaling is enabled (viewport)." % window_size))
		
		elif Input.is_action_just_pressed("9"):
			if get_window().content_scale_factor == 1.0:
				get_window().content_scale_factor = 0.75
			elif get_window().content_scale_factor == 0.75:
				get_window().content_scale_factor = 0.5
			elif get_window().content_scale_factor == 0.5:
				get_window().content_scale_factor = 0.25
			elif get_window().content_scale_factor == 0.25:
				get_window().content_scale_factor = 1.25
			elif get_window().content_scale_factor == 1.25:
				get_window().content_scale_factor = 1.0
				
			message(str("Content scale factor set to: %s." % get_window().content_scale_factor))
		
		elif Input.is_action_just_pressed("0"):
			if ProjectSettings.get_setting("display/window/size/viewport_width") == 1280:
				ProjectSettings.set_setting("display/window/size/viewport_width", 1920)
				ProjectSettings.set_setting("display/window/size/viewport_height", 1080)
			
			elif ProjectSettings.get_setting("display/window/size/viewport_width") == 1920:
				ProjectSettings.set_setting("display/window/size/viewport_width", 1280)
				ProjectSettings.set_setting("display/window/size/viewport_height", 720)
			
			message(str("Resolution set to: %s." % str(ProjectSettings.get_setting("display/window/size/viewport_width")) + ", " + str(ProjectSettings.get_setting("display/window/size/viewport_height"))))
	
	
	# General debug function triggers (holding the ALT key is not required).
	if not Input.is_action_pressed("alt"):
		if Input.is_action_just_pressed("1"):
			debug1.emit()
		elif Input.is_action_just_pressed("2"):
			debug2.emit()
		elif Input.is_action_just_pressed("3"):
			debug3.emit()
		elif Input.is_action_just_pressed("4"):
			debug4.emit()

func set_pause(state : bool):
	get_tree().paused = state

func toggle_pause():
	get_tree().paused = opposite_bool(get_tree().paused)
	
	if get_tree().paused : Globals.message("Game paused.")
	else : Globals.message("Game resumed.")

@onready var window_size : Vector2 = Vector2(-1, -1)

func spawn_menu(menu_scene = scene_menu_main, l_disable_buttons : Array = ["none"], add_position : Vector2 = window_size * 0, button_size_multiplier : Vector2 = Vector2(1, 1)):
	if gameState_justStarted : update_player_info(true)
	else : update_player_info()
	
	if not gameState_justStarted and SaveData.player_name == "none" : Globals.spawn_scenes(Overlay, load("res://Other/Scenes/User Interface/Menus/menu_player_name.tscn"), 1, Vector2(0, 0), -1)
	else : spawn_scenes(Overlay, menu_scene, 1, add_position, -1, Color(0, 0, 0, 0), Vector2(0, 0), 0, ["l_disable_buttons", "button_size_multiplier"], [l_disable_buttons, button_size_multiplier])

func handle_spawn_menu(manual_request : bool = false):
	if len(get_tree().get_nodes_in_group("menu_main")) > 0:
		return
	
	if gameState_level and is_instance_valid(Globals.World):
		if manual_request : spawn_menu(scene_menu_main, ["continue", "start_new_game", "next_level", "retry", "select_level_set", "quit_game", "score_attack_mode", "settings", "close", "touch_controls"])
		elif Globals.World.level_finished : spawn_menu(scene_menu_main, ["resume", "start_new_game", "next_level", "retry", "select_level_set", "quit_to_main_menu", "quit_game", "score_attack_mode", "back_to_overworld", "settings", "close", "touch_controls"])
		return
	
	elif gameState_levelSet_screen:
		spawn_menu(scene_menu_main, ["settings", "leaderboard", "start_new_game", "continue", "level_set_screen", "next_level", "retry", "resume", "settings", "quit_game", "close", "touch_controls"], Vector2(window_size.x / -3.5, window_size.y / 2.5), Vector2(0.75, 0.75))
		return
	
	elif gameState_start_screen:
		spawn_menu(scene_menu_main, ["settings", "leaderboard", "resume", "level_set_screen", "next_level", "retry", "score_attack_mode", "back_to_overworld", "quit_to_main_menu", "close", "touch_controls"])
		return
	
	elif gameState_tetronaut:
		if manual_request : spawn_menu(scene_menu_main, ["settings", "leaderboard", "resume", "level_set_screen", "next_level", "retry", "score_attack_mode", "back_to_overworld", "quit_to_main_menu", "close", "touch_controls"])
		return
	
	elif gameState_memeMode:
		if manual_request : spawn_menu(scene_menu_main, ["settings", "leaderboard", "resume", "level_set_screen", "next_level", "retry", "score_attack_mode", "back_to_overworld", "quit_to_main_menu", "close", "touch_controls"])
		return


func set_gameState(disable_all : bool = true, level : bool = false, levelSet_screen : bool = false, start_screen : bool = false, typing : bool = false, justStarted : bool = false):
	if disable_all:
		gameState_level = false
		gameState_levelSet_screen = false
		gameState_start_screen = false
		gameState_typing = false
		gameState_justStarted = false
	
	gameState_level = level
	gameState_levelSet_screen = levelSet_screen
	gameState_start_screen = start_screen
	gameState_typing = typing
	gameState_justStarted = justStarted

func on_gameState_changed():
	await get_tree().create_timer(0.25, true).timeout
	
	on_key_spawn_entity_filepath = get_file_last_modified()
	
	update_main_scene()
	
	spawn_camera_if_none()
	
	dm(str("Game State has changed: Level - %s, Start screen - %s, Level Set screen - %s, Debug - %s" % [gameState_level, gameState_start_screen, gameState_levelSet_screen, gameState_debug]), "ORANGE")
	print("Game state has changed.")
	
	handle_spawn_menu(false)
	
	create_directories()
	reload_lists_general()
	
	await get_tree().create_timer(2.5, true).timeout
	
	handle_spawn_menu()
	
	await get_tree().create_timer(2.5, true).timeout
	
	update_recordings_best()

# Constant global refresh timers:

signal refreshed0_5
signal refreshed1_0
signal refreshed2_0
signal refreshed4_0

func refresh0_5():
	await get_tree().create_timer(0.5, false).timeout
	refreshed0_5.emit()
	refresh0_5()

func refresh1_0():
	await get_tree().create_timer(1.0, false).timeout
	refreshed1_0.emit()
	refresh1_0()

func refresh2_0():
	await get_tree().create_timer(2.0, false).timeout
	refreshed2_0.emit()
	refresh2_0()

func refresh4_0():
	await get_tree().create_timer(4.0, false).timeout
	refreshed4_0.emit()
	refresh4_0()

func on_refreshed0_5():
	if debug_mode:
		var fps_display : Label = Label.new()
		fps_display.text = str(Engine.get_frames_per_second())
		fps_display.scale *= 4.0
		fps_display.position.x += 256
		fps_display.position.y += 96
		fps_display.z_index = 1001
		if not is_instance_valid(main_scene) : Globals.add_child(fps_display)
		else : main_scene.add_child(fps_display)
		await await_timer(0.5)
		if is_instance_valid(fps_display) : fps_display.queue_free()

func on_refreshed1_0():
	pass

func on_refreshed2_0():
	pass

func on_refreshed4_0():
	if not node_exists("await_hud"):
		spawn_scenes(main_scene, load("res://Other/Scenes/User Interface/Debug/await_HUD.tscn"), 1, Vector2(0, 0), -1)
		spawn_scenes(main_scene, load("res://Other/Scenes/User Interface/Debug/await_recorder.tscn"), 1, Vector2(0, 0), -1)
		spawn_scenes(main_scene, load("res://Other/Scenes/User Interface/Debug/await_debug.tscn"), 1, Vector2(0, 0), -1)
		spawn_scenes(main_scene, load("res://Other/Scenes/await_quickselect.tscn"), 1, Vector2(0, 0), -1)


var camera_manual_active = false

var zoom_multiplier : float = 1.0
var target_camera : Camera2D
var next_reassign_camera : bool = true

func handle_zoom(delta):
	if target_camera:
		if camera_manual_active:
			if is_instance_valid(Player):
				target_camera.position = lerp(target_camera.position, Player.get_local_mouse_position(), delta * 4)
			else:
				target_camera.position = lerp(target_camera.position, get_tree().current_scene.get_local_mouse_position(), delta * 4)
	
	if Input.is_action_pressed("zoom_out"):
		
		Player.camera.speed_multiplier = -0.1
		
		if next_reassign_camera:
			target_camera = get_tree().get_first_node_in_group("camera")
			message_debug("Reassigning the camera target node.")
		
		target_camera.zoom.x = move_toward(target_camera.zoom.x, 0.1, 0.01 * delta * 100 * zoom_multiplier)
		target_camera.zoom.y = move_toward(target_camera.zoom.y, 0.1, 0.01 * delta * 100 * zoom_multiplier)
		
		if target_camera.zoom.x < 0.25:
			zoom_multiplier = 0.25
			
		elif target_camera.zoom.x < 0.5:
			zoom_multiplier = 0.35
			
		elif target_camera.zoom.x < 0.75:
			zoom_multiplier = 0.5
			
		elif target_camera.zoom.x > 1.2:
			zoom_multiplier = 1.5
			
		else:
			zoom_multiplier = 1
		
		message_debug(str(target_camera.zoom.x) + " is the current zoom. " + str(zoom_multiplier) + " is the current zoom_multiplier")
	
	
	elif Input.is_action_pressed("zoom_in"):
		
		Player.camera.speed_multiplier = -0.1
		
		if next_reassign_camera:
			target_camera = get_tree().get_first_node_in_group("camera")
			message_debug("Reassigning the camera target node.")
		
		target_camera.zoom.x = move_toward(target_camera.zoom.x, 8, 0.01 * delta * 100 * zoom_multiplier)
		target_camera.zoom.y = move_toward(target_camera.zoom.y, 8, 0.01 * delta * 100 * zoom_multiplier)
		
		if target_camera.zoom.x < 0.25:
			zoom_multiplier = 0.25
			
		elif target_camera.zoom.x < 0.5:
			zoom_multiplier = 0.35
			
		elif target_camera.zoom.x < 0.75:
			zoom_multiplier = 0.5
			
		elif target_camera.zoom.x > 1.2:
			zoom_multiplier = 1.5
			
		else:
			zoom_multiplier = 1
		
		message_debug(str(target_camera.zoom.x) + " is the current zoom. " + str(zoom_multiplier) + " is the current zoom_multiplier.")
	
	
	elif Input.is_action_pressed("zoom_reset"):
		target_camera = get_tree().get_first_node_in_group("camera")
		Globals.message_debug("Camera zoom reset.")
		target_camera.zoom.x = 1
		target_camera.zoom.y = 1


func handle_toggle_debug_movement():
	if Input.is_action_just_pressed("debug_cheat"):
		if Globals.debug_mode:
			Player.debug_movement = Globals.opposite_bool(Player.debug_movement)
			Globals.dm("Debug movement status: " + str(Player.debug_movement))


func get_filepath(file):
	if file is String and file == "none" : return "none"
	if file == null : return "null"
	
	else:
		if file is Resource : return file.get_path()
		elif file is String:
			if load(file) != null:
				return load(file).get_path()


func reload_level_scene(keep_player_pos : bool = false):
	for entity in get_tree().get_nodes_in_group("menu_entity_editor_behavior_button") + get_tree().get_nodes_in_group("entity"):
		if not entity.is_in_group("entity_editor_preview"):
			entity.queue_free()
	
	for loader in get_nodes("loader") + get_nodes("loader_chunk"):
		loader.queue_free()
	
	await Overlay.animation("black_fade_in", 0.25, false, true, 0, false, "res://Other/Scenes/transition_gears.tscn", 1.0, Vector2(0, 0))
	
	if is_instance_valid(World):
		reload_scene_files_general()
		
		load_levelSet = false
		load_levelState = false
		load_playerData = false
		
		var previous_player_pos : Vector2 = Vector2(0, 0)
		
		if is_instance_valid(Player):
			previous_player_pos = Player.position
		else:
			previous_player_pos = Vector2(0, 0)
		
		#World.get_tree().reload_current_scene()
		get_tree().reload_current_scene()
		
		await get_tree().create_timer(5.0, false).timeout
		
		if keep_player_pos : Player.position = previous_player_pos
		
		load_levelSet = true
		load_levelState = true
		load_playerData = true
	
	else:
		get_tree().reload_current_scene()
		await get_tree().create_timer(0.25, false).timeout
	
	main_scene_changed.emit()
	if not is_instance_valid(World) : Overlay.screen_hide()


func is_node_valid(target_node : Node, valid_group_names : Array = ["player_hitbox", "entity_hitbox", "player_projectile"]):
	var target_entity : Node
	if is_instance_valid(target_node.get_parent()) : target_entity = target_node.get_parent()
	else : return
	
	if target_node.is_in_group("scan_patrolling_vision") : return false
	
	var valid = false
	
	for group_name in valid_group_names:
		if target_node.is_in_group(group_name) : valid = true
	
	if "effect_thrownAway_active" in target_entity:
		if target_entity.effect_thrownAway_active:
			valid = false
	
	if valid : return true
	else : return false

func is_node_valid_player(target_node : Node, valid_group_names : Array = ["player_hitbox"]):
	return is_node_valid(target_node, valid_group_names)


func is_node_valid_entity(target_node : Node, valid_group_names : Array = ["entity_hitbox"]):
	return is_node_valid(target_node, valid_group_names)

func set_mouse_mode(state : bool = true):
	if state : Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else : Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN


func reload_node(target : Node):
	var target_filepath : String = target.scene_file_path
	var target_parent : Node = target.get_parent()
	var new_node = load(target_filepath).instantiate()
	
	target_parent.add_child(new_node)
	target.queue_free()


func update_player_info(show_message : bool = false):
	var filepath_player_info = dirpath_userdata + "/" + "player_info.json"
	if FileAccess.file_exists(filepath_player_info):
		var file = FileAccess.open(filepath_player_info, FileAccess.READ)
		while file.get_position() < file.get_length():
			var json = JSON.new()
			var json_line = file.get_line() # A "line" in this case refers to the entirety of json's contents.
			var parse_result = json.parse(json_line)
			if not parse_result == OK:
				print("JSON Parse Error: ", json.get_error_message(), " in ", json_line, " at line ", json.get_error_line())
				continue
			
			
			var data = json.get_data()
			
			SaveData.player_name = data["name"]
		
		await get_tree().create_timer(randf_range(2, 4), true).timeout
		
		if show_message : message("Welcome back, " + SaveData.player_name + "!", 0, Vector2(0, 0), 8, 4)


func spawn_camera_if_none():
	if len(get_tree().get_nodes_in_group("camera")) <= 0:
		var new_camera = Camera2D.new()
		new_camera.add_to_group("camera")
		main_scene.add_child(new_camera)
		#new_camera.zoom = Vector2(0.75, 0.75)
		if "size" in main_scene : new_camera.offset = main_scene.size / 2
		new_camera.enabled = true


func update_window_size(handle_scaling : bool = false):
	window_size = get_viewport().get_visible_rect().size
	
	if Globals.gameState_justStarted : await get_tree().create_timer(1.5, true).timeout
	
	if handle_scaling:
		if Vector2(DisplayServer.screen_get_size()) == Vector2(1920, 1080):
			message(str("Display resolution is: %s. Scaling is disabled." % Vector2(DisplayServer.screen_get_size())))
			get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		else:
			message(str("Display resolution is: %s. Scaling is enabled." % Vector2(DisplayServer.screen_get_size())))
			get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT


func get_files(dirpath : String, keyword : String = "none"):
	var list_filename : Array = []
	
	if ResourceLoader.list_directory(dirpath) != null:
		for filename in ResourceLoader.list_directory(dirpath):
			if not filename.ends_with(".import") and not filename.ends_with(".gd") and not filename.ends_with(".tmp") and not filename.ends_with(".uid"):
				if keyword == "none":
					list_filename.append(filename)
				else:
					if keyword in filename:
						list_filename.append(filename)
	
	print(list_filename)
	return list_filename

func filepath_to_data(filepath : String):
	if not ResourceLoader.exists(filepath):
		print("Couldn't find the file: " + filepath + ".")
		return
	
	var file = FileAccess.open(filepath, FileAccess.READ)
	var file_data = file.get_as_text()
	
	return str_to_var(file_data)


func update_main_scene():
	main_scene = get_tree().current_scene
	if main_scene.scene_file_path : main_scene_filepath = main_scene.scene_file_path


func save_file(filepath : String, data, make_readable : bool = false):
	var file = FileAccess.open(filepath, FileAccess.WRITE)
	
	var json_contents
	
	if make_readable:
		json_contents = JSON.stringify(data, "\t")
	else:
		json_contents = JSON.stringify(data)
	
	file.store_line(json_contents)


func get_number_of_similar(filename_part : String):
	var number_similar : int = 0
	
	for filename in get_files(d_recordings_local):
		if filename_part in filename:
			number_similar += 1
	
	return number_similar


func node_exists(group_name : String):
	if len(get_tree().get_nodes_in_group(group_name)) > 0 : return true
	else : return false


#func restart_level():
	#pass
	#get_tree().call_group("entity", "queue_free")
	#get_tree().call_group("persistent", "queue_free")
	#get_tree().paused = true
	#
	#reset_values_level()
	#
	#await Overlay.animation("black_fade_in", 1.0, false, true)
	#
	#get_tree().reload_current_scene()

func reset_values_level():
	level_score = 0
	combo_score = 0
	combo_tier = 1
	combo_streak = 0
	player_health = World.player_start_health


func get_recording_level_best_score(f_level_id : String, player_name : String = SaveData.player_name):
	var recording_level_best_score_filepath : String = "none"
	var level_best_score : int = 0
	
	for entry_filename in Globals.get_files(Globals.d_recordings_local):
		if not player_name + "_" + f_level_id in entry_filename : continue
		
		var entry_filepath : String = Globals.d_recordings_local + "/" + entry_filename
		var entry_filedata = Globals.filepath_to_data(entry_filepath)
		var entry_data : Array = [entry_filedata[0]["player_name"], entry_filedata[-1]["level_score"], entry_filedata[-1]["level_time"], entry_filedata[-1]["level_damage_taken"], randi_range(1, 999)]
		
		if entry_data[1] > level_best_score:
			level_best_score = entry_data[1]
			recording_level_best_score_filepath = entry_filepath
	
	return recording_level_best_score_filepath


func create_directories():
	var dir = DirAccess.open("user://")
	
	# Save data:
	dir.make_dir("saves")
	
	dir = DirAccess.open("user://saves")
	dir.make_dir("slot_" + SaveData.slot_current)
	
	dir = DirAccess.open("user://saves/slot_" + SaveData.slot_current)
	dir.make_dir("playerData")
	dir.make_dir("levelSet")
	dir.make_dir("levelState")
	
	# Recordings:
	dir = DirAccess.open("user://")
	dir.make_dir("recordings")
	
	dir = DirAccess.open("user://recordings")
	dir.make_dir("local")
	dir.make_dir("online")
	
	dir = DirAccess.open("user://recordings/local")
	dir.make_dir("best")


func delete_file(filepath : String):
	DirAccess.remove_absolute(filepath)


func suffix_increase(text : String, add_value : int = 1, ignore_underscore : bool = false):
	for x in range(1, 101):
		if text.ends_with(str(x)):
			if add_value == 0: # The value equal to 0 will remove the suffix.
				text = text.trim_suffix(str(x))
			else:
				text = text.trim_suffix(str(x)) + str(x + add_value)
			
			if ignore_underscore : return text
			else:
				if text.ends_with("_"):
					return text.trim_suffix("_")
				else:
					return text
	
	print("Suffix couldn't be increased, because the given String (%s) does not end with a number between 1 and 100." % text)
	return "none"

func get_suffix(text : String, type : String = "int"):
	if type == "int":
		for x in range(1, 101):
			if text.ends_with(str(x)):
				return str(x)
	
	return "none"

# Im so sorry for this...
func set_nodes(target_node : Node, node_type, state_active : bool):
	update_main_scene()
	
	if node_type == Timer:
		for node in target_node.get_children():
			if node is Timer : node.paused = opposite_bool(state_active)
			for sub_node in node.get_children():
				if sub_node is Timer : node.paused = opposite_bool(state_active)
				for sub_sub_node in sub_node.get_children():
					if sub_sub_node is Timer : node.paused = opposite_bool(state_active)
					for sub_sub_sub_node in sub_sub_node.get_children():
						if sub_sub_sub_node is Timer : node.paused = opposite_bool(state_active)
	
	if node_type == Button:
		for node in target_node.get_children():
			if node is Button : node.disabled = opposite_bool(state_active)
			for sub_node in node.get_children():
				if sub_node is Button : sub_node.disabled = opposite_bool(state_active)
				for sub_sub_node in sub_node.get_children():
					if sub_sub_node is Button : sub_sub_node.disabled = opposite_bool(state_active)
					for sub_sub_sub_node in sub_sub_node.get_children():
						if sub_sub_sub_node is Button : sub_sub_sub_node.disabled = opposite_bool(state_active)


func update_recordings_best():
	if block_recording : return
	if block_online : return
	if gameState_debug : return
	
	for filename in get_files(d_recordings_local_best):
		delete_file(d_recordings_local_best + "/" + filename)
	
	for f_levelSet_id in l_levelSet_id:
		for f_level_number in range(1, SaveData.get("info_" + f_levelSet_id)[1] + 1):
			var f_level_id = f_levelSet_id + "_" + str(level_number)
			
			var recording_level_best_score_filepath : String = get_recording_level_best_score(f_level_id)
			if recording_level_best_score_filepath == "none" : continue
			
			var recording_level_best_score_filedata = filepath_to_data(recording_level_best_score_filepath)
			save_file(recording_level_best_score_filepath.replace("recordings/local", "recordings/local/best"), recording_level_best_score_filedata)


func dirpath_to_server(dirpath : String, server_route : String = "upload"):
	if block_online : return
	
	#print("Sending files from '%s' to server, with route '%s'." % [dirpath, server_route])
	for filename in get_files(dirpath):
		#print(str("Uploading file to server: '%s'" % filename))
		
		var filepath = dirpath + "/" + filename
		var file := FileAccess.open(filepath, FileAccess.READ)
		var content := file.get_buffer(file.get_length())
		
		var http := HTTPRequest.new()
		add_child(http)
		
		var boundary := "----GodotBoundary123"
		var headers := PackedStringArray([
			"Content-Type: multipart/form-data; boundary=" + boundary
		])
		
		var body_parts := []
		body_parts.append("--" + boundary + "\r\n")
		body_parts.append("Content-Disposition: form-data; name=\"file\"; filename=\"%s\"\r\n" % filename.replace(".json", ""))
		body_parts.append("Content-Type: application/json\r\n\r\n")
		body_parts.append(content)
		body_parts.append("\r\n--" + boundary + "--\r\n")
		
		var final_body := PackedByteArray()
		for part in body_parts:
			if typeof(part) == TYPE_STRING:
				final_body += part.to_utf8_buffer()
			elif typeof(part) == TYPE_PACKED_BYTE_ARRAY:
				final_body += part
		
		http.request_raw(str("https://gameplay-recording-downloader.onrender.com/%s") % server_route, headers, HTTPClient.METHOD_POST, final_body)


const BASE_URL := "https://gameplay-recording-downloader.onrender.com"
const LIST_URL := BASE_URL + "/leaderboard/list"
const FILE_BASE_URL := BASE_URL + "/leaderboard/"

var pending_files: Array = []
var current_index := 0

func server_to_dirpath(dirpath : String):
	if block_online : return
	
	#print("Downloading files from server to '%s'." % dirpath)
	
	DirAccess.make_dir_recursive_absolute(dirpath)
	
	var http := HTTPRequest.new()
	add_child(http)
	
	http.request_completed.connect(_on_list_received.bind(http))
	
	var err := http.request(LIST_URL)
	if err != OK:
		push_error("Could not request leaderboard list")


func _on_list_received(_result, response_code, _headers, body, http: HTTPRequest) -> void:
	if response_code != 200:
		push_error("Leaderboard list request failed")
		http.queue_free()
		return
	
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	
	if typeof(parsed) == TYPE_DICTIONARY:
		pending_files = parsed.keys()
	elif typeof(parsed) == TYPE_ARRAY:
		pending_files = parsed
	else:
		push_error("Unexpected leaderboard list format")
		http.queue_free()
		return
	
	http.queue_free()
	
	current_index = 0
	_download_next()


func _download_next() -> void:
	if current_index >= pending_files.size():
		print("Leaderboard sync complete")
		return
		
	var filename: String = pending_files[current_index]
	
	var http := HTTPRequest.new()
	add_child(http)
	
	http.download_file = dirpath_recordings + "/online/" + filename
	http.request_completed.connect(_on_file_downloaded.bind(http))
	
	var err := http.request(FILE_BASE_URL + filename)
	
	if err != OK:
		push_error("Failed to start download: " + filename)
		http.queue_free()
		current_index += 1
		_download_next()


func _on_file_downloaded(_result, response_code, _headers, _body, http: HTTPRequest) -> void:
	http.queue_free()
	
	if not current_index >= len(pending_files):
		if response_code == 200:
			pass
			#print("Downloaded: ", pending_files[current_index])
		else:
			push_error("Failed: " + pending_files[current_index])
	
	current_index += 1
	_download_next()


func handle_debug_tools():
	if Input.is_action_pressed("LMB"):
		if Input.is_action_pressed("RMB"):
			if Overlay.has_node("debug_display_messages"):
				Overlay.get_node("debug_display_messages").delete_messages()
		
		else:
			if Overlay.has_node("debug_display_messages"):
				Overlay.get_node("debug_display_messages").message_start_following_mouse()
			
			if Overlay.has_node("debug_display_messages"):
				Overlay.get_node("debug_display_messages").refresh_messages()
	
	elif Input.is_action_pressed("RMB"):
		if Overlay.has_node("debug_display_messages"):
			Overlay.get_node("debug_display_messages").delete_messages(true)


func spawn_message_object(message_text = "message", message_anim_speed : float = 8.0, target : Node = main_scene, add_position : Vector2 = Player.position, add_scale : Vector2 = Vector2(0, 0), spawn_delay : float = 0.0):
	if spawn_delay : await get_tree().create_timer(spawn_delay, true).timeout
	#if not is_inside_tree() : return
	
	message_text = str(message_text)
	
	var message_object = load("res://Other/Scenes/message_object.tscn").instantiate()
	message_object.add_position = add_position
	message_object.add_scale = add_scale
	message_object.message_text = message_text
	message_object.message_anim_speed = message_anim_speed
	target.add_child(message_object)

func smo(message_text = "message", message_anim_speed : float = 8.0, target : Node = main_scene, add_position : Vector2 = Globals.player_position, add_scale : Vector2 = Vector2(0, 0), spawn_delay : float = 0.0):
	spawn_message_object(message_text, message_anim_speed, target, add_position, add_scale, spawn_delay)


func reload_scene_files_general():
	ResourceLoader.load(World.scene_file_path, "PackedScene", 2)
	ResourceLoader.load("res://Other/Scenes/entity_base.tscn", "PackedScene", 2)
	ResourceLoader.load("res://Other/Scenes/player.tscn", "PackedScene", 2)
	ResourceLoader.load("res://Other/Scenes/on_offscreen_spawn_await_onscreen.tscn", "PackedScene", 2)
	ResourceLoader.load("res://Other/Scenes/on_onscreen_spawn_master_node.tscn", "PackedScene", 2)
	ResourceLoader.load("res://Other/Scenes/entity_editor_preview.tscn", "PackedScene", 2)
	
	for scene in Globals.l_entity:
		ResourceLoader.load(scene, "PackedScene", 2)

# Roguelord - [START]
var player_level : int = 1
var player_experience : int = 0
var world_evolution : float = 0.01
var next_level_filepath : String = "none"
# Roguelord - [END]


func delete_all_entities():
	for entity in get_tree().get_nodes_in_group("entity"):
		if not entity.is_in_group("entity_editor_preview"):
			entity.queue_free()

func delete_all_level_objects():
	for level_object in get_tree().get_nodes_in_group("entity") + get_tree().get_nodes_in_group("level_object") + get_tree().get_nodes_in_group("menu_entity_editor_behavior_button") + get_tree().get_nodes_in_group("shrine_portal") + get_tree().get_nodes_in_group("particle"):
		if not level_object.is_in_group("entity_editor_preview"):
			level_object.queue_free()

func reload_lists_general():
	#qs_list_weapon_name = await get_files("res://Projectiles", "rocket")
	qs_list_weapon_name = await get_files("res://Projectiles")
	await get_tree().create_timer(1.5, true).timeout
	for weapon_name in qs_list_weapon_name:
		qs_list_weapon_name[qs_list_weapon_name.find(weapon_name)] = weapon_name.replace(".tscn", "")
	
	# Sprites:
	l_sprite_entity = prepare_list_all("Assets/Graphics/sprites/packed/collectibles", [])
	
	# Entities:
	l_collectible = prepare_list_all("Collectibles", [])
	l_enemy = prepare_list_all("Enemies", [])
	l_box = prepare_list_all("Boxes", [])
	l_sprite_block = prepare_list_all("Blocks", [])
	l_projectile = prepare_list_all("Projectiles", ["charged", "lethalBall"])
	
	await get_tree().create_timer(0.5, true).timeout
	
	l_entity = l_collectible + l_box + l_block + l_enemy + l_projectile


func effect_melee_freeze(duration : float = 0.25):
	for entity in get_tree().get_nodes_in_group("entity"):
		entity.block_movement = true
	
	Globals.Player.camera.effect((Player.position - Globals.player_position) * 2, Vector2(1.25, 1.25), randi_range(-5, 5), 4)
	
	await get_tree().create_timer(duration, true).timeout
	
	for entity in get_tree().get_nodes_in_group("entity"):
		entity.block_movement = false
	
	if "level_type" in main_scene : Player.camera.effect(Vector2(0, 0), Vector2(1, 1), 0, 1)


func on_debug1():
	pass

func on_debug2():
	pass

func on_debug3():
	pass

func on_debug4():
	debug_spawn_message_object_level_object_count()

func debug_spawn_message_object_level_object_count():
	if not is_instance_valid(Player) : return
	
	spawn_message_object("Entities: " + str(get_node_count("entity")) + " (" + str(len(get_tree().get_nodes_in_group("loader"))) + " loaders, " + str(len(get_tree().get_nodes_in_group("loader_chunk"))) + " loader chunks.", 1.0, main_scene, Player.camera.position + Player.position)
	spawn_message_object("Total nodes in the scene tree: " + str(get_tree().get_node_count()), 2.5, main_scene, Player.camera.position + Player.position + Vector2(0, 128), Vector2(-0.5, -0.5))

func unloader_spawn_message_object():
	await get_tree().create_timer(randf_range(0.25, 0.5), false).timeout
	Globals.spawn_message_object("Removed an entity and spawned a loader on offscreen. " + str(get_node_count("entity")), 1.0, Globals.main_scene, Globals.Player.camera.position + Globals.Player.position + Vector2(0, randi_range(-128, 128)))

func loader_spawn_message_object():
	await get_tree().create_timer(randf_range(0.25, 0.5), false).timeout
	Globals.spawn_message_object("Spawned an entity on onscreen. " + str(get_node_count("entity")), 1.0, Globals.main_scene, Globals.Player.camera.position + Globals.Player.position + Vector2(0, randi_range(-128, 128)))


#func get_entity_count(): # useless
	#return Globals.main_scene.get_child_count() - len(get_tree().get_nodes_in_group("message_object"))

func get_node_count(target_group_name : String = "none"):
	if target_group_name == "none" : return len(get_nodes())
	else : return len(get_tree().get_nodes_in_group(target_group_name))

var l_node_group_all : Array = []

func get_nodes(target_group_name : String = "none"):
	if target_group_name == "none":
		var nodes : Array
		for node_group in l_node_group_all: # not made yet
			nodes += get_tree().get_nodes_in_group(node_group)
		
		return nodes
	
	else : return get_tree().get_nodes_in_group(target_group_name)


func await_timer(duration : float):
	await get_tree().create_timer(duration, true).timeout
	return


func back_to_overworld():
	var saved_level = SaveData.saved_last_level_filepath
	
	if saved_level == "none":
		if Globals.gameState_debug or Globals.debug_mode:
			saved_level = "res://Levels/overworld_infected_glades.tscn"
		else:
			return
	
	await Overlay.animation("black_fade_in", 1.0, false, true)
	Globals.transition_triggered = false
	get_tree().change_scene_to_packed(load(saved_level))


func is_list_null(list : Array):
	for property in list:
		if (property is int and property == -1) or (property is float and property == -1) or (property is String and property == "none") or property == null : continue
		else : return false
	
	return true


func simulate_input(f_name : String, f_pressed : bool = true):
	if f_pressed:
		Input.action_press(f_name)
	else:
		Input.action_release(f_name)
		
		print("Simulated an input: ", f_name)


func get_file_last_modified(l_dirpath : Array = ["res://Collectibles/", "res://Enemies/", "res://Boxes/", "res://Projectiles/", "res://Blocks/"]):
	var last_modified_time : int = -1
	var last_modified_filepath : String = "none"
	
	for dirpath in l_dirpath:
		for filename in get_files(dirpath):
			var filepath : String = dirpath + filename
			var modified_time : int = FileAccess.get_modified_time(filepath)
			
			if modified_time >= last_modified_time:
				last_modified_time = modified_time
				last_modified_filepath = filepath
				
				print(last_modified_time, "(", last_modified_filepath, ")")
	
	print("Found last modified file at: ")
	print(last_modified_filepath)
	print(last_modified_time)
	
	return last_modified_filepath

func get_file_random(l_dirpath : Array = ["res://Collectibles/", "res://Enemies/", "res://Boxes/", "res://Projectiles/", "res://Blocks/"]):
	var l_filepath_all : Array = []
	
	for dirpath in l_dirpath:
		for filename in get_files(dirpath):
			
			if dirpath == "res://Blocks/":
				if get_random_bool(75):
					continue
			
			var filepath : String = dirpath + filename
			l_filepath_all.append(filepath)
	
	return l_filepath_all.pick_random()

func toggle_mute():
	if get_random_bool(75):
		if settings_volume_music == 0.0:
			settings_volume_music = randf_range(0.1, 1.0)
		else:
			settings_volume_music = 0.0
	
	if get_random_bool(75):
		if settings_volume_sfx == 0.0:
			settings_volume_sfx = randf_range(0.1, 1.0)
		else:
			settings_volume_sfx = 0.0
	
	smo(str("Music: ", settings_volume_music, ", SFX: ", settings_volume_sfx))


func on_key_spawn_entity():
	var spawned_scenes : Array = await spawn_scenes(World, on_key_spawn_entity_filepath, 1, Player.position + Vector2(randi_range(-256, 256), randi_range(-256, 64)), 30)
	for scene in spawned_scenes:
		scene.add_to_group("level_object")


func get_random_rarity():
	var item_rarity : int = 0
	var rarity_set : bool = false
	
	while not rarity_set:
		if get_random_bool(25) : item_rarity += 1 ; rarity_set = false
		else : rarity_set = true
		if item_rarity >= 4 : break
	
	return item_rarity


func clean_up(value):
	if value is String:
		var l_redundant_text : Array = [".tscn", "res://Collectibles/", "res://Enemies/", "res://Boxes/", "res://Projectiles/"]
		for redundant_text in l_redundant_text:
			value = value.replace(redundant_text, "")
	
	return value
