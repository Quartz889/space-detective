extends CharacterBody2D

@export var speed: float = 120.0
@export var paranoia_threshold: float = 70.0
@export var retreat_distance: float = 200.0
@export var teleport_distance: float = 400.0

@onready var nav_agent = $NavigationAgent2D
@onready var collision_shape = $CollisionShape2D
@onready var sprite = $Sprite2D

var player = null
var retreat_target = Vector2.ZERO
var is_active = false

func _ready():
	player = get_tree().get_first_node_in_group("Player")
	modulate.a = 0 
	collision_shape.set_deferred("disabled", true)

func _physics_process(_delta):
	if not player: return

	var scanner = player.get_node_or_null("Scanner")
	if not scanner: return
	
	var current_paranoia = scanner.paranoia_meter

	if current_paranoia >= paranoia_threshold:
		is_active = true
		chase_player(current_paranoia)
	else:
		if is_active:
			start_retreat()
		process_retreat()

func chase_player(paranoia_val):
	if collision_shape.disabled:
		collision_shape.set_deferred("disabled", false)
		
	modulate.a = lerp(modulate.a, 1.0, 0.05)
	nav_agent.target_position = player.global_position
	_move_to_target(paranoia_val / 50.0)

func process_retreat():
	modulate.a = lerp(modulate.a, 0.0, 0.08)
	
	if modulate.a > 0.05:
		_move_to_target(0.8) 
	else:
		if not collision_shape.disabled:
			collision_shape.set_deferred("disabled", true)
			
		if velocity != Vector2.ZERO:
			teleport_to_hiding_spot()
			velocity = Vector2.ZERO

func teleport_to_hiding_spot():
	var random_angle = randf_range(0.0, TAU)
	var random_dir = Vector2(cos(random_angle), sin(random_angle))
	global_position += random_dir * teleport_distance

func _move_to_target(speed_multiplier):
	if not nav_agent.is_navigation_finished():
		var next_path_pos = nav_agent.get_next_path_position()
		var direction = global_position.direction_to(next_path_pos)
		velocity = direction * speed * speed_multiplier
		
		if player.position.x < self.position.x:
			sprite.flip_h = true
		else:
			sprite.flip_h = false
		
		move_and_slide()

func start_retreat():
	is_active = false
	var away_dir = (global_position - player.global_position).normalized()
	retreat_target = global_position + (away_dir * retreat_distance)
	nav_agent.target_position = retreat_target


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and modulate.a > 0.5:
		get_tree().reload_current_scene()
