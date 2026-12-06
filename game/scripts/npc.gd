class_name StoryNPC
extends CharacterBody2D

var npc_type: String = "dog" # "dog" ou "ruth"
var sprite: Sprite2D
var label: Label
var anim_time: float = 0.0
var home_pos: Vector2 = Vector2.ZERO
var bowl_pos: Vector2 = Vector2.ZERO
var world_ref: Node = null

func setup(kind: String, origin: Vector2, bowl: Vector2, world: Node) -> void:
	npc_type = kind
	home_pos = origin
	bowl_pos = bowl
	world_ref = world
	global_position = origin

	collision_layer = 8
	collision_mask = 2

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.0
	col.shape = shape
	add_child(col)

	sprite = Sprite2D.new()
	if kind == "dog":
		sprite.texture = SpriteHelper.tex("res://assets/sprites/dog.png")
		sprite.hframes = 4
	else:
		sprite.texture = SpriteHelper.tex("res://assets/sprites/ruth.png")
		sprite.hframes = 9
	sprite.position = Vector2(0, -3)
	add_child(sprite)

	label = Label.new()
	label.position = Vector2(-60, -22)
	label.custom_minimum_size = Vector2(120, 14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.72))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	label.add_theme_constant_override("outline_size", 2)
	z_index = 20
	add_child(label)

func _physics_process(delta: float) -> void:
	if GameState.is_paused or GameState.is_modal_open or GameState.game_finished:
		velocity = Vector2.ZERO
		return
	if world_ref == null or not is_instance_valid(world_ref.player):
		return

	if npc_type == "dog":
		_process_dog(delta)
	else:
		_process_ruth(delta)

func _process_dog(delta: float) -> void:
	if GameState.act < 2 or GameState.dog_stage >= 4:
		visible = false
		return
	visible = true
	var p: Node2D = world_ref.player

	if GameState.dog_stage == 3:
		# Doente ao lado da casa
		sprite.frame = 3
		label.text = "Cachorro (doente)"
		velocity = Vector2.ZERO
		return

	var target := bowl_pos if GameState.bowl_filled else home_pos
	if GameState.dog_stage == 2:
		target = p.global_position + Vector2(-18, 12)
		label.text = "Companheiro"
	else:
		label.text = "Cão vira-lata"

	# Se não é amigo ainda e Neville corre perto, recua assustado
	var dist_p := global_position.distance_to(p.global_position)
	if GameState.dog_stage < 2 and dist_p < 46.0 and GameState.player_noise > 100.0:
		var away := (global_position - p.global_position).normalized()
		velocity = away * 75.0
		sprite.flip_h = away.x < 0.0
		move_and_slide()
		_animate_dog(delta)
		return

	var to_t := target - global_position
	if to_t.length() > 12.0:
		var dir := to_t.normalized()
		velocity = dir * 48.0
		sprite.flip_h = dir.x < 0.0
		move_and_slide()
		_animate_dog(delta)
	else:
		velocity = Vector2.ZERO
		sprite.frame = 0

func _animate_dog(delta: float) -> void:
	anim_time += delta * 7.0
	sprite.frame = int(anim_time) % 3

func _process_ruth(delta: float) -> void:
	if GameState.act < 3 or GameState.ruth_stage >= 3:
		visible = false
		return
	visible = true
	var p: Node2D = world_ref.player

	if GameState.ruth_stage <= 1:
		label.text = "Mulher de branco"
		velocity = Vector2.ZERO
		sprite.frame = 0
	elif GameState.ruth_stage == 2:
		label.text = "Ruth"
		var target: Vector2 = world_ref.get_neville_living_room_pos()
		if global_position.distance_to(p.global_position) > 36.0 and not world_ref.is_point_in_neville_house(global_position):
			target = p.global_position + Vector2(14, 10)
		var to_t: Vector2 = target - global_position
		if to_t.length() > 10.0:
			var dir: Vector2 = to_t.normalized()
			velocity = dir * 64.0
			move_and_slide()
			_animate_human(dir, delta)
		else:
			velocity = Vector2.ZERO
			sprite.frame = 0

func _animate_human(dir: Vector2, delta: float) -> void:
	var row := 0
	if absf(dir.x) > absf(dir.y):
		row = 6
		sprite.flip_h = dir.x < 0.0
	elif dir.y < 0.0:
		row = 3
		sprite.flip_h = false
	else:
		row = 0
		sprite.flip_h = false
	anim_time += delta * 6.5
	sprite.frame = row + (int(anim_time) % 2 + 1)
