extends TouchScreenButton

var is_button_pressed = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_pressed() -> void:
	is_button_pressed = true
	modulate.a = 0.5


func _on_released() -> void:
	is_button_pressed = false
	modulate.a = 1.0


func _on_button_pressed() -> void:
	Globals.simulate_input(action, true)
	await Globals.await_timer(0.25)
	Globals.simulate_input(action, false)
	await Globals.await_timer(0.5)
	Globals.set_mouse_mode(true)


func _on_button_mouse_entered() -> void:
	for node in get_children():
		if node is Label:
			node.visible = true


func _on_button_mouse_exited() -> void:
	for node in get_children():
		if node is Label:
			node.visible = false
