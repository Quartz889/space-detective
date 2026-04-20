@tool
extends Area2D

@export_group("Clue Data")
@export var data: ClueData 
@export var is_note: bool = false

@export_group("Quick Settings")
@export_multiline var quick_text: String = ""
@export var quick_image: Texture2D

@export_group("Manual Scaling")
@export var use_manual_scale: bool = false
@export var sprite_scale: Vector2 = Vector2(1.0, 1.0)
@export var sprite_offset: Vector2 = Vector2(0.0, 0.0)

@onready var hitbox = $CollisionShape2D

var player_in_range: bool = false
var scanner_ref = null

func _ready():
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
	apply_visuals()

func _process(_delta):
	if Engine.is_editor_hint():
		apply_visuals()

func apply_visuals():
	var sprite = get_node_or_null("Sprite2D")
	var col_shape = get_node_or_null("CollisionShape2D")
	
	if sprite and quick_image:
		sprite.texture = quick_image
		
		if use_manual_scale:
			sprite.scale = sprite_scale
			sprite.position = sprite_offset
		else:
			sprite.scale = Vector2(1, 1)
			sprite.position = Vector2.ZERO

	if not use_manual_scale:
		sync_hitbox_to_image(sprite, col_shape)

func sync_hitbox_to_image(sprite, col_shape):
	if sprite and sprite.texture and col_shape:
		if col_shape.shape is RectangleShape2D:
			var image_size = sprite.texture.get_size()
			
			col_shape.shape.size = image_size
			
			col_shape.position = sprite.position

func apply_manual_scale():
	var sprite = get_node_or_null("Sprite2D")
	if sprite:
		sprite.scale = sprite_scale
		sprite.position = sprite_offset

func apply_sprite_scaling():
	var sprite = get_node_or_null("Sprite2D")
	var col_shape = get_node_or_null("CollisionShape2D")
	
	if sprite and col_shape and col_shape.shape is RectangleShape2D:
		var tex = sprite.texture
		if tex:
			sprite.scale = Vector2(1, 1)
			sprite.position = col_shape.position

func _on_body_entered(body):
	if body.is_in_group("Player"):
		player_in_range = true
		scanner_ref = body.get_node_or_null("Scanner")
		if not is_note: check_and_pickup()
		if not Globals.has_seen_interact_tutorial and not Globals.tutorial_start_played:
			Globals.tutorial_start_played = true
			body.get_node("AnimationPlayer").play("show_tutorial")

func _on_body_exited(body):
	if body.is_in_group("Player"):
		player_in_range = false

func _unhandled_input(event):
	if Engine.is_editor_hint(): return
	if is_note and player_in_range:
		if scanner_ref and scanner_ref.clue_list.size() > scanner_ref.current_clue_index:
			if scanner_ref.clue_list[scanner_ref.current_clue_index] != self: return 

		if event.is_action_pressed("ui_accept"):
			Globals.has_seen_interact_tutorial = true
			var note_manager = get_tree().get_first_node_in_group("NoteUI")
			if note_manager:
				read_note(note_manager)
				get_viewport().set_input_as_handled()

func read_note(manager):
	var final_data = data
	if not final_data:
		final_data = ClueData.new()
		final_data.clue_text = quick_text
		final_data.clue_image = quick_image
		
	manager.show_note(final_data, self)

func check_and_pickup():
	if scanner_ref and scanner_ref.clue_list.size() > scanner_ref.current_clue_index:
		if scanner_ref.clue_list[scanner_ref.current_clue_index] == self:
			scanner_ref.clue_picked_up()
			queue_free()
