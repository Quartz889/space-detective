extends Camera2D

@export var transition_time: float = 0.5
@export var camera_zoom: Vector2 = Vector2(2.5, 2.5) # 2.0 is 2x zoom
var current_room: Area2D

func _ready():
	zoom = camera_zoom
	position_smoothing_enabled = true

func update_bounds(room_area: Area2D, collision_shape: CollisionShape2D):
	if current_room == room_area:
		return 
	
	var shape = collision_shape.shape as RectangleShape2D
	if not shape: return
	if current_room:
		fade_room_light(current_room, false)
	fade_room_light(room_area, true)
	
	current_room = room_area
	
	var room_size = shape.size
	var target_pos = collision_shape.global_position
	
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(self, "global_position", target_pos, transition_time)
	
	tween.tween_property(self, "zoom", camera_zoom, transition_time)
	
	tween.tween_property(self, "limit_left", int(target_pos.x - room_size.x / 2), transition_time)
	tween.tween_property(self, "limit_right", int(target_pos.x + room_size.x / 2), transition_time)
	tween.tween_property(self, "limit_top", int(target_pos.y - room_size.y / 2), transition_time)
	tween.tween_property(self, "limit_bottom", int(target_pos.y + room_size.y / 2), transition_time)

func fade_room_light(room: Area2D, active: bool):
	var target_energy = 1.2 if active else 0.0
	var tween = create_tween().set_parallel(true)
	
	for child in room.get_children():
		if child is PointLight2D:
			tween.tween_property(child, "energy", target_energy, transition_time)
