class_name PlayerController
extends CharacterBody2D

signal attacked_area(origin: Vector2, dir: Vector2, radius: float, is_stake: bool)
signal bullet_fired(origin: Vector2, dir: Vector2)
signal interact_requested(player_pos: Vector2)

var sprite: Sprite2D
var cone_light: PointLight2D
var self_light: PointLight2D
var stake_fx: Sprite2D
var camera: Camera2D
var prompt_label: Label

var anim_time: float = 0.0
var facing_dir: Vector2 = Vector2.DOWN
var aim_dir: Vector2 = Vector2.DOWN
var dash_timer: float = 0.0
var dash_cooldown: float = 0.0
var dash_dir: Vector2 = Vector2.ZERO
var invuln_timer: float = 0.0
var attack_cooldown: float = 0.0
var step_timer: float = 0.0
var shake_strength: float = 0.0
var using_joy_aim: bool = false

var nearby_interactable: Node = null

func _ready() -> void:
	collision_layer = 1
	collision_mask = 2 # colide com paredes/mobília

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.5
	col.shape = shape
	add_child(col)

	sprite = Sprite2D.new()
	sprite.texture = SpriteHelper.tex("res://assets/sprites/neville.png")
	sprite.hframes = 9
	sprite.vframes = 1
	sprite.position = Vector2(0, -3)
	add_child(sprite)

	stake_fx = Sprite2D.new()
	stake_fx.texture = SpriteHelper.item_icon(0)
	stake_fx.visible = false
	stake_fx.z_index = 5
	add_child(stake_fx)

	# Luz suave ao redor de Neville
	self_light = PointLight2D.new()
	self_light.texture = SpriteHelper.tex("res://assets/sprites/light.png")
	self_light.texture_scale = 0.75
	self_light.energy = 0.45
	self_light.color = Color(1.0, 0.92, 0.78)
	add_child(self_light)

	# Lanterna direcional
	cone_light = PointLight2D.new()
	cone_light.texture = SpriteHelper.tex("res://assets/sprites/flashlight_cone.png")
	cone_light.offset = Vector2(88, 0)
	cone_light.energy = 1.25
	cone_light.color = Color(1.0, 0.95, 0.80)
	cone_light.enabled = false
	add_child(cone_light)

	camera = Camera2D.new()
	camera.zoom = Vector2(1.45, 1.45)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)

	prompt_label = Label.new()
	prompt_label.position = Vector2(-55, -24)
	prompt_label.custom_minimum_size = Vector2(110, 14)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 7)
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.65))
	prompt_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	prompt_label.add_theme_constant_override("outline_size", 2)
	prompt_label.z_index = 30
	add_child(prompt_label)

func add_shake(amount: float) -> void:
	shake_strength = maxf(shake_strength, amount)

func _physics_process(delta: float) -> void:
	if GameState.is_paused or GameState.is_modal_open or GameState.game_finished:
		velocity = Vector2.ZERO
		return

	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	invuln_timer = maxf(0.0, invuln_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	GameState.drunk_timer = maxf(0.0, GameState.drunk_timer - delta)

	_update_aim()
	_handle_movement(delta)
	_handle_actions()
	_update_flashlight(delta)
	_update_animation(delta)
	_update_camera(delta)

func _update_aim() -> void:
	var rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if Vector2(rx, ry).length() > 0.28:
		using_joy_aim = true
		aim_dir = Vector2(rx, ry).normalized()
	elif not using_joy_aim:
		var m := get_global_mouse_position()
		if m.distance_to(global_position) > 2.0:
			aim_dir = (m - global_position).normalized()
	if Input.get_last_mouse_velocity().length() > 8.0:
		using_joy_aim = false

func _handle_movement(delta: float) -> void:
	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if GameState.drunk_timer > 0.0 and input_vec.length() > 0.1:
		var wobble := sin(Time.get_ticks_msec() * 0.008) * 0.35
		input_vec = input_vec.rotated(wobble)

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity = dash_dir * 235.0
		GameState.player_noise = 120.0
		move_and_slide()
		return

	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0.0 and GameState.stamina >= 20.0:
		dash_dir = input_vec.normalized() if input_vec.length() > 0.1 else aim_dir
		dash_timer = 0.17
		dash_cooldown = 0.72
		invuln_timer = 0.22
		GameState.stamina = maxf(0.0, GameState.stamina - 20.0)
		GameState.play_sfx("step", -2.0, 1.35)
		GameState.stats_changed.emit()
		return

	var want_sneak := Input.is_action_pressed("sneak")
	var want_sprint := Input.is_action_pressed("sprint") and not want_sneak and input_vec.length() > 0.1 and GameState.stamina > 2.0
	GameState.is_sneaking = want_sneak

	var speed := 80.0
	if want_sneak:
		speed = 44.0
		GameState.player_noise = 16.0 if input_vec.length() > 0.1 else 6.0
		GameState.stamina = minf(GameState.max_stamina, GameState.stamina + 18.0 * delta)
	elif want_sprint:
		speed = 132.0
		GameState.player_noise = 145.0
		GameState.stamina = maxf(0.0, GameState.stamina - 24.0 * delta)
	else:
		GameState.player_noise = 68.0 if input_vec.length() > 0.1 else 8.0
		GameState.stamina = minf(GameState.max_stamina, GameState.stamina + 16.0 * delta)

	velocity = input_vec.normalized() * speed
	move_and_slide()

	if input_vec.length() > 0.1:
		facing_dir = input_vec.normalized()
		step_timer -= delta * (1.6 if want_sprint else (0.6 if want_sneak else 1.0))
		if step_timer <= 0.0:
			step_timer = 0.34
			if not want_sneak:
				GameState.play_sfx("step", -14.0 if not want_sprint else -9.0, randf_range(0.9, 1.15))

func _handle_actions() -> void:
	for i in range(1, 5):
		if Input.is_key_pressed(KEY_1 + i - 1):
			if GameState.active_slot != i:
				GameState.active_slot = i
				GameState.stats_changed.emit()

	if Input.is_action_just_pressed("flashlight"):
		if GameState.battery > 0.0:
			GameState.flashlight_on = not GameState.flashlight_on
			GameState.play_sfx("pickup", -10.0, 1.5 if GameState.flashlight_on else 1.1)
			GameState.stats_changed.emit()

	if Input.is_action_just_pressed("interact"):
		interact_requested.emit(global_position)

	if Input.is_action_just_pressed("attack"):
		match GameState.active_slot:
			1:
				_do_stake_attack()
			2:
				_do_pistol_shot()
			3:
				_use_food()
			4:
				_use_whiskey()

	if Input.is_action_just_pressed("shoot"):
		_do_pistol_shot()

func _do_stake_attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.36
	GameState.play_sfx("stake", -3.0, randf_range(0.92, 1.08))
	stake_fx.visible = true
	stake_fx.position = aim_dir * 13.0
	stake_fx.rotation = aim_dir.angle() + PI * 0.25
	attacked_area.emit(global_position + aim_dir * 13.0, aim_dir, 20.0, true)
	add_shake(1.8)
	get_tree().create_timer(0.14).timeout.connect(func(): if is_instance_valid(stake_fx): stake_fx.visible = false)

func _do_pistol_shot() -> void:
	if attack_cooldown > 0.0:
		return
	if GameState.ammo <= 0:
		GameState.notify("Sem munição! Use a estaca ou procure na Despensa/Sears.", Color(1.0, 0.45, 0.4))
		attack_cooldown = 0.3
		return
	attack_cooldown = 0.42
	GameState.ammo -= 1
	GameState.player_noise = 260.0
	GameState.play_sfx("gunshot", -1.0, randf_range(0.95, 1.05))
	bullet_fired.emit(global_position + aim_dir * 8.0, aim_dir)
	add_shake(3.5)
	GameState.stats_changed.emit()

func _use_food() -> void:
	if GameState.food <= 0:
		GameState.notify("Sem comida! Vasculhe a Despensa ou o Mercado.", Color(1.0, 0.6, 0.4))
		return
	if GameState.hp >= GameState.max_hp:
		GameState.notify("Saúde já está completa.")
		return
	GameState.food -= 1
	GameState.hp = minf(GameState.max_hp, GameState.hp + 35.0)
	GameState.play_sfx("pickup", -4.0, 0.9)
	GameState.notify("Comeu conserva da despensa (+35 Saúde).", Color(0.6, 1.0, 0.65))
	GameState.stats_changed.emit()

func _use_whiskey() -> void:
	if GameState.whiskey <= 0:
		GameState.notify("Sem uísque no bolso. Veja o Mini-bar da sala.", Color(1.0, 0.6, 0.4))
		return
	GameState.whiskey -= 1
	GameState.add_sanity(28.0)
	GameState.drunk_timer = 7.0
	GameState.play_sfx("pickup", -4.0, 0.75)
	GameState.notify("Um gole de uísque acalma os nervos (+28 Sanidade).", Color(0.95, 0.78, 0.45))

func _update_flashlight(delta: float) -> void:
	cone_light.rotation = aim_dir.angle()
	if GameState.flashlight_on:
		GameState.battery = maxf(0.0, GameState.battery - 2.6 * delta)
		if GameState.battery <= 0.0:
			GameState.flashlight_on = false
			GameState.notify("Bateria da lanterna descarregada! Recarregue em casa com o gerador.", Color(1.0, 0.5, 0.35))
	cone_light.enabled = GameState.flashlight_on and GameState.battery > 0.0

func _update_animation(delta: float) -> void:
	var row_offset := 0
	if absf(facing_dir.x) > absf(facing_dir.y):
		row_offset = 6
		sprite.flip_h = facing_dir.x < 0.0
	elif facing_dir.y < 0.0:
		row_offset = 3
		sprite.flip_h = false
	else:
		row_offset = 0
		sprite.flip_h = false

	if velocity.length() > 6.0:
		anim_time += delta * (11.0 if velocity.length() > 100.0 else 7.0)
		var f := int(anim_time) % 2 + 1
		sprite.frame = row_offset + f
	else:
		sprite.frame = row_offset

	if invuln_timer > 0.0 and int(Time.get_ticks_msec() / 50.0) % 2 == 0:
		sprite.modulate = Color(1.0, 0.45, 0.45, 0.85)
	elif GameState.is_sneaking:
		sprite.modulate = Color(0.72, 0.78, 0.88, 0.92)
	else:
		sprite.modulate = Color.WHITE

func _update_camera(delta: float) -> void:
	if shake_strength > 0.0:
		camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
		shake_strength = maxf(0.0, shake_strength - 14.0 * delta)
	else:
		camera.offset = Vector2.ZERO
