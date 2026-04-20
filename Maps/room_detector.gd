extends Area2D


@onready var light = $PointLight2D


func _ready():
	body_entered.connect(_on_body_entered)
	var shape = $CollisionShape2D.shape as RectangleShape2D
	if shape and light:
		var tex_size = light.texture.get_size()
		light.scale = shape.size / tex_size
		light.energy = 0


func _on_body_entered(body):
	if body.is_in_group("Player"):
		var camera = get_viewport().get_camera_2d()
		if camera and camera.has_method("update_bounds"):
			camera.update_bounds(self, $CollisionShape2D) 
