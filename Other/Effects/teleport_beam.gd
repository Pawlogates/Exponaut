extends Node2D

var fade_out : bool = false
@onready var sfx_manager: Node2D = $sfx_manager

func _ready() -> void:
	await Globals.await_timer(randf_range(0.05, 0.25))
	visible = true
	sfx_manager.sfx_play(Globals.sfx_medium_effect3, randf_range(0.9, 1.1), randf_range(0.9, 1.1))
	await Globals.await_timer(0.5)
	fade_out = true

func _physics_process(delta: float) -> void:
	if fade_out:
		modulate.a -= 0.01
