extends Node2D

@onready var animation_all: AnimationPlayer = $hint/animation_all

func _ready() -> void:
	if is_in_group("hint_scroll_down"):
		if len(get_tree().get_nodes_in_group("hint_scroll_down")) >= 2:
			queue_free()
	
	animation_all.play("general/loop_up_down_slight")
	animation_all.advance(position.x / 100)

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("tab") or Input.is_action_just_pressed("alt"):
		queue_free()
