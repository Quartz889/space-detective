extends Control

var current_line : Line2D
var drawing : bool = false

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				start_line(get_local_mouse_position())
				drawing = true
			else:
				drawing = false
				current_line = null

	if event is InputEventMouseMotion and drawing:
		if current_line:
			current_line.add_point(get_local_mouse_position())

func start_line(pos):
	current_line = Line2D.new()
	# Set the look of the signature
	current_line.width = 2.0
	current_line.default_color = Color.BLACK
	current_line.round_precision = 8
	current_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	current_line.end_cap_mode = Line2D.LINE_CAP_ROUND
	current_line.joint_mode = Line2D.LINE_JOINT_ROUND
	current_line.antialiased = true
	
	add_child(current_line)
	current_line.add_point(pos)
