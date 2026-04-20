extends Area2D

@export var minigame_scene: PackedScene
@onready var anim = $AnimatedSprite2D
@onready var m_pass = $winner

var check_for_input = false
var is_activated = false
var is_busy = false

var player = null

func _ready():
	print("Door ready, anim path: ", anim.get_path())
	anim.animation_finished.connect(_on_animation_finished)

func _process(_delta):
	if is_activated or is_busy: return
	if check_for_input and Input.is_action_just_pressed("ui_accept"):
		if not Globals.has_seen_interact_tutorial or not Globals.has_seen_side_door_tutorial:
			if not Globals.has_seen_interact_tutorial: Globals.has_seen_interact_tutorial = true
			if not Globals.has_seen_side_door_tutorial and self.get_node_or_null("side") != null: Globals.has_seen_side_door_tutorial = true
			player.get_node("AnimationPlayer").play("hide_tutorial")
		_start_minigame()

func _start_minigame():
	print("_start_minigame called on: ", get_path())
	if not minigame_scene: return
	is_busy = true
	var instance = minigame_scene.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.requesting_door = self
	instance.start_minigame()

func on_minigame_won():
	print("on_minigame_won called on: ", name, " at path: ", get_path())
	m_pass.play(0)
	await get_tree().create_timer(0.5).timeout
	get_tree().paused = false
	is_activated = true
	print("playing open on anim: ", anim.get_path())
	anim.play("open")

func _on_animation_finished():
	print("animation_finished fired on: ", get_path())
	if anim.animation == "open":
		print("freeing: ", get_parent().get_path())
		get_parent().queue_free()

func _on_body_entered(body):
	if body.is_in_group("Player"):
		check_for_input = true
		player = body
		if not Globals.has_seen_interact_tutorial and not Globals.tutorial_start_played:
			Globals.tutorial_start_played = true
			body.get_node("AnimationPlayer").play("show_tutorial")
		if not Globals.has_seen_side_door_tutorial and not Globals.tutorial_side_door_played and self.get_node_or_null("side") != null and Globals.has_seen_interact_tutorial and Globals.tutorial_start_played:
			Globals.tutorial_side_door_played = true
			body.get_node("AnimationPlayer").play("show_tutorial")

func _on_body_exited(body):
	if body.is_in_group("Player"):
		check_for_input = false
