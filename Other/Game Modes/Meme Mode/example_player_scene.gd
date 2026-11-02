extends Node2D

@onready var animplayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animplayer = get_node("AnimationPlayer")

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(_delta: float) -> void:
	#pass
