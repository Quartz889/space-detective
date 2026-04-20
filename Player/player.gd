extends CharacterBody2D

const SPEED = 80.0
const FOOTSTEP_DELAY = 0.35 

@onready var player_sprite = $sprite
@onready var boot_anim = $AnimationPlayer
@onready var footsteps = $feet

var footstep_timer = 0.0

func _ready() -> void:
	boot_anim.play("fade_in")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var direction := Input.get_vector("walk_left", "walk_right", "walk_jump", "walk_down")
	
	if Input.is_action_pressed("walk_left"):
		player_sprite.flip_h = true
	elif Input.is_action_pressed("walk_right"):
		player_sprite.flip_h = false
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		player_sprite.play("walk")
		
		footstep_timer -= delta
		if footstep_timer <= 0:
			play_footstep()
			footstep_timer = FOOTSTEP_DELAY
	else:
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)
		player_sprite.play("stand")
		footstep_timer = 0

	move_and_slide()

func play_footstep():
	if footsteps:
		footsteps.pitch_scale = randf_range(0.9, 1.1)
		footsteps.play()
		print("Step played!")
