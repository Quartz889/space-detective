extends Node2D

@export var paranoia_increase_rate: float = 25.0
@export var paranoia_decay_rate: float = 4.0
@export var max_paranoia: float = 100.0

@export_group("Lethal Thresholds")
@export var silent_stalk_threshold: float = 40.0
@export var aggressive_threshold: float = 65.0

@onready var sfx_click = $AudioStreamPlayer2D
@onready var sfx_warn = $warning
@onready var timer = $Timer
@onready var paranoia = $CanvasLayer/ProgressBar
@onready var vignette = $CanvasLayer/ColorRect
@onready var heart = $heart
@onready var pointer = $arrow

var monster = null
var paranoia_meter: float = 0.0
var clue_list: Array = []
var current_clue_index: int = 0
var is_playing_paranoia = false
var is_silent_attack = false

func _ready():
	clue_list = get_tree().get_nodes_in_group("Clue")
	clue_list.sort_custom(func(a, b): return a.name < b.name)
	monster = get_tree().get_first_node_in_group("Monster")
	pointer.top_level = true 
	pointer.hide()
	timer.one_shot = true

func _process(delta):
	if Input.is_action_pressed("scan"):
		start_scan()
		var mult = 1.0 + (paranoia_meter / 50.0)
		paranoia_meter = min(paranoia_meter + (paranoia_increase_rate * mult * delta), max_paranoia)
		
		if monster and monster.has_method("hunt_player"):
			monster.hunt_player(global_position, paranoia_meter >= aggressive_threshold)
		
		if timer.is_stopped():
			start_next_click_sequence()
	else:
		paranoia_meter = max(paranoia_meter - (paranoia_decay_rate * delta), 0)
		timer.stop()
		sfx_click.stop()
		if paranoia_meter <= 0: pointer.hide()
	paranoia.value = paranoia_meter
	if pointer.visible:
		process_pointer_logic()
	
	if paranoia_meter >= 15 and paranoia_meter < 100:
		begin_warning()
	elif paranoia_meter < 15:
		heart.stop()
		is_playing_paranoia = false
	
	update_clue_highlights()
	update_vignette()

func start_scan():
	pointer.show()
	get_tree().create_timer(0.1).timeout.connect(func(): if !Input.is_action_pressed("scan"): pointer.hide())

func process_pointer_logic():
	if current_clue_index < clue_list.size():
		var target = clue_list[current_clue_index]
		if is_instance_valid(target):
			pointer.show()
			pointer.global_position = global_position
			var target_angle = global_position.angle_to_point(target.global_position)
			pointer.global_rotation = target_angle
			
			pointer.global_scale = Vector2(1, 1)
			
			var direction_vector = Vector2.from_angle(target_angle)
			pointer.global_position += direction_vector * 50
	else:
		pointer.hide()

func update_vignette():
	if vignette and vignette.material:
		var v_intensity = remap(paranoia_meter, 0, 100, 0.0, 1.2)
		var v_softness = remap(paranoia_meter, 0, 100, 0.6, 0.2)
		vignette.material.set_shader_parameter("intensity", v_intensity)
		vignette.material.set_shader_parameter("softness", v_softness)

func begin_warning():
	if not is_playing_paranoia:
		sfx_warn.play(0)
		heart.play(0)
		is_playing_paranoia = true

func start_next_click_sequence():
	var clue_dist = 10000.0
	var monster_dist = 10000.0
	var is_detecting_monster = false

	if current_clue_index < clue_list.size():
		clue_dist = global_position.distance_to(clue_list[current_clue_index].global_position)

	if monster and monster.modulate.a > 0.01:
		monster_dist = global_position.distance_to(monster.global_position)
		if monster_dist < 400.0 and paranoia_meter > silent_stalk_threshold:
			is_silent_attack = true
		else:
			is_silent_attack = false
		if monster_dist < clue_dist:
			is_detecting_monster = true

	if is_silent_attack and is_detecting_monster:
		timer.start(0.5) 
		return

	var final_dist = min(clue_dist, monster_dist)
	var jitter = randf_range(-0.2, 0.2) * (paranoia_meter / 30.0)
	var panic_multiplier = remap(paranoia_meter, 0, 100, 1.0, 0.3)
	
	timer.wait_time = clamp((final_dist / 500.0) * panic_multiplier + jitter, 0.02, 1.0)
	var dist_normalized = clamp(final_dist / 800.0, 0.0, 1.0)
	sfx_click.volume_db = linear_to_db(pow(1.0 - dist_normalized, 1.2))
	sfx_click.pitch_scale = randf_range(0.2, 0.4) if is_detecting_monster else 1.0
	sfx_click.play()
	timer.start()

func update_clue_highlights():
	var vision_impairment = clamp(1.0 - (paranoia_meter / 80.0), 0.0, 1.0)
	for i in range(clue_list.size()):
		var clue = clue_list[i]
		if not is_instance_valid(clue): continue
		var sprite = clue.get_node_or_null("Sprite2D")
		if not sprite: sprite = clue.get_node_or_null("Sprite")
		if sprite and sprite.material:
			var is_target = (i == current_clue_index)
			sprite.material.set_shader_parameter("active", is_target)
			if is_target:
				var d = global_position.distance_to(clue.global_position)
				var flicker = randf_range(0.0, 1.0) if paranoia_meter > 50 else 1.0
				var f = 1.0 - clamp((d - 100.0) / (400.0 - 100.0), 0.0, 1.0)
				sprite.material.set_shader_parameter("proximity_fade", f * flicker * vision_impairment)
			else:
				sprite.material.set_shader_parameter("proximity_fade", 0.0)

func clue_picked_up():
	current_clue_index += 1
	if current_clue_index == 15:
		var goon = get_tree().get_first_node_in_group("goon")
		if goon: goon.get_node("CollisionShape2D").disabled = false
	update_clue_highlights()
