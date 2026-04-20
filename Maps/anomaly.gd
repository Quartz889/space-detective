extends Area2D

@export var speed: float = 450.0

func _process(delta):
	position.x += speed * delta
	
	if position.x > 1300:
		queue_free()
