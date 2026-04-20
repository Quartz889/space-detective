extends CanvasLayer

@export var anomaly_scene: PackedScene
@onready var wave_line = $Line2D
@onready var spawn_timer = $Timer

@export var hit_threshold: float = 70.0
var hits = 0
var judgment_line_x: float = 0.0
var requesting_door = null

@onready var loop = $loop
@onready var good = $good
@onready var bad = $bad

func _ready():
	if has_node("JudgmentLine"):
		judgment_line_x = $JudgmentLine.position.x
	spawn_timer.timeout.connect(_on_timer_timeout)
	hide()

func start_minigame():
	hits = 0
	show()
	get_tree().paused = true
	spawn_anomaly()
	spawn_timer.start(1.5)
	loop.play(0)

func _process(_delta):
	if not visible: return
	var screen_size = get_viewport().get_visible_rect().size
	var center_y = screen_size.y / 2.0

	var points = []
	for x in range(0, int(screen_size.x) + 100, 20):
		points.append(Vector2(x, _wave_y(x, center_y)))
	wave_line.points = points

	for anomaly in get_tree().get_nodes_in_group("Anomalies"):
		if is_instance_valid(anomaly):
			anomaly.position.y = _wave_y(anomaly.position.x, center_y)

func _wave_y(x: float, center_y: float) -> float:
	var t = Time.get_ticks_msec() * 0.005
	return sin(x * 0.02 + t) * 60.0 + center_y

func _on_timer_timeout():
	if visible:
		spawn_anomaly()
		spawn_timer.start(randf_range(1.2, 2.2))

func spawn_anomaly():
	if not anomaly_scene: return
	var a = anomaly_scene.instantiate()
	a.add_to_group("Anomalies")
	a.position.x = 0
	add_child(a)

func _input(event):
	if not visible: return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()

		var closest = null
		var min_dist = 9999.0
		for a in get_tree().get_nodes_in_group("Anomalies"):
			var d = abs(a.position.x - judgment_line_x)
			if d < min_dist:
				min_dist = d
				closest = a

		if closest and min_dist <= hit_threshold:
			hits += 1
			closest.queue_free()
			good.play(0)
			if hits >= 4:
				_win()
		else:
			bad.play(0)

func _win():
	print("calling on_minigame_won on door: ", requesting_door.name if requesting_door else "NULL")
	spawn_timer.stop()
	if requesting_door and is_instance_valid(requesting_door):
		requesting_door.on_minigame_won()
	queue_free()
