class_name EnemyEntity
extends CharacterBody2D

signal enemy_died(enemy: EnemyEntity, pos: Vector2, by_sun: bool, drop_blood: bool)
signal window_attacked(opening_idx: int)
signal floating_text(pos: Vector2, msg: String, color: Color)

var kind: String = "vampire" # vampire, vampire_f, cortman, sleeper, society
var sprite: Sprite2D
var speech_label: Label

var hp: float = 2.0
var max_hp: float = 2.0
var speed: float = 48.0
var anim_time: float = 0.0
var facing: Vector2 = Vector2.DOWN
var stun_timer: float = 0.0
var attack_timer: float = 0.0
var target_opening: int = -1
var bang_timer: float = 0.0
var shout_timer: float = 2.0
var sun_burn: float = 0.0
var is_sleeping: bool = false
var sleeper_frame: int = 0
var shoot_timer: float = 1.6

var world_ref: Node = null

const CORTMAN_SHOUTS := [
	"— Sai de casa, Neville!",
	"— Abra a porta, Robert!",
	"— Hoje você não escapa!",
	"— Venha conversar aqui fora!"
]
const VAMPIRESS_SHOUTS := [
	"— Robert... estamos com frio...",
	"— Venha até a janela, querido...",
	"— Por que nos deixa aqui fora?"
]

func setup(k: String, world: Node, sleep_mode: bool = false) -> void:
	kind = k
	world_ref = world
	is_sleeping = sleep_mode
	target_opening = randi() % 6

	collision_layer = 4
	collision_mask = 2 | 4

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.5
	col.shape = shape
	add_child(col)

	sprite = Sprite2D.new()
	sprite.position = Vector2(0, -3)
	add_child(sprite)

	speech_label = Label.new()
	speech_label.position = Vector2(-65, -24)
	speech_label.custom_minimum_size = Vector2(130, 14)
	speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speech_label.add_theme_font_size_override("font_size", 6)
	speech_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	speech_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	speech_label.add_theme_constant_override("outline_size", 2)
	speech_label.visible = false
	speech_label.z_index = 25
	add_child(speech_label)

	_apply_kind_visuals()

func _apply_kind_visuals() -> void:
	if is_sleeping:
		sprite.texture = SpriteHelper.tex("res://assets/sprites/sleepers.png")
		sprite.hframes = 4
		sleeper_frame = randi() % 2
		sprite.frame = sleeper_frame
		hp = 1.0
		max_hp = 1.0
		speed = 0.0
		return

	sprite.hframes = 9
	match kind:
		"cortman":
			sprite.texture = SpriteHelper.tex("res://assets/sprites/cortman.png")
			hp = 4.0
			max_hp = 4.0
			speed = 56.0
		"vampire_f":
			sprite.texture = SpriteHelper.tex("res://assets/sprites/vampire_f.png")
			hp = 2.0
			max_hp = 2.0
			speed = 52.0
		"society":
			sprite.texture = SpriteHelper.tex("res://assets/sprites/society.png")
			hp = 2.5
			max_hp = 2.5
			speed = 62.0
		_:
			sprite.texture = SpriteHelper.tex("res://assets/sprites/vampire.png")
			hp = 2.0
			max_hp = 2.0
			speed = 48.0

func wake_up() -> void:
	if not is_sleeping:
		return
	is_sleeping = false
	kind = "vampire_f" if sleeper_frame == 1 else "vampire"
	_apply_kind_visuals()
	_say("¡!", 1.2)

func _say(txt: String, dur: float = 2.6) -> void:
	speech_label.text = txt
	speech_label.visible = true
	get_tree().create_timer(dur).timeout.connect(func(): if is_instance_valid(speech_label): speech_label.visible = false)

func _physics_process(delta: float) -> void:
	if GameState.is_paused or GameState.is_modal_open or GameState.game_finished:
		velocity = Vector2.ZERO
		return

	if stun_timer > 0.0:
		stun_timer -= delta
		velocity = velocity.lerp(Vector2.ZERO, 8.0 * delta)
		move_and_slide()
		return

	attack_timer = maxf(0.0, attack_timer - delta)

	# Verifica luz solar do dia
	if kind != "society" and not GameState.is_night():
		var indoors: bool = world_ref != null and world_ref.is_point_indoors(global_position)
		if not indoors:
			sun_burn += delta
			sprite.modulate = Color(1.0, 0.45, 0.2) if int(sun_burn * 12) % 2 == 0 else Color.WHITE
			if sun_burn >= 0.9:
				_die(true)
				return
		else:
			sun_burn = maxf(0.0, sun_burn - delta)

	if is_sleeping:
		_process_sleeper()
		return

	if kind == "society":
		_process_society(delta)
		return

	_process_vampire(delta)

func _process_sleeper() -> void:
	if world_ref == null or not is_instance_valid(world_ref.player):
		return
	var p: Node2D = world_ref.player
	var d := global_position.distance_to(p.global_position)
	# Só acorda se Neville fizer muito barulho perto (correr ou atirar)
	if d < GameState.player_noise * 0.72 and not GameState.is_sneaking and d < 78.0:
		wake_up()

func _process_vampire(delta: float) -> void:
	if world_ref == null or not is_instance_valid(world_ref.player):
		return
	var p: Node2D = world_ref.player
	var p_in_house: bool = world_ref.is_point_in_neville_house(p.global_position)
	var self_in_house: bool = world_ref.is_point_in_neville_house(global_position)

	# Falas de Cortman / Vampiras
	shout_timer -= delta
	if shout_timer <= 0.0:
		shout_timer = randf_range(5.5, 10.0)
		if kind == "cortman" and global_position.distance_to(p.global_position) < 220.0:
			_say(CORTMAN_SHOUTS[randi() % CORTMAN_SHOUTS.size()], 2.8)
		elif kind == "vampire_f" and p_in_house and not self_in_house and global_position.distance_to(p.global_position) < 180.0:
			_say(VAMPIRESS_SHOUTS[randi() % VAMPIRESS_SHOUTS.size()], 2.4)

	if self_in_house or not p_in_house:
		# Persegue Neville diretamente
		var dir := (p.global_position - global_position)
		if dir.length() > 11.0:
			facing = dir.normalized()
			velocity = facing * speed
			move_and_slide()
			_animate(delta)
		else:
			velocity = Vector2.ZERO
			if attack_timer <= 0.0:
				attack_timer = 1.05
				if p.invuln_timer <= 0.0:
					GameState.damage_player(14.0 if kind == "cortman" else 10.0, "Os infectados romperam a defesa na Cimarron Street.")
					p.add_shake(4.0)
					p.invuln_timer = 0.45
	else:
		# Neville está trancado em casa: ataca abertura alvo (janela ou porta)
		var win_pos: Vector2 = world_ref.get_opening_outside_pos(target_opening)
		var to_win := win_pos - global_position
		if to_win.length() > 10.0:
			facing = to_win.normalized()
			velocity = facing * speed * 0.9
			move_and_slide()
			_animate(delta)
		else:
			velocity = Vector2.ZERO
			# Alho repele!
			if GameState.opening_garlic[target_opening]:
				if not GameState.disc_garlic:
					GameState.disc_garlic = true
					floating_text.emit(global_position, "O alho os afasta!", Color(0.7, 1.0, 0.7))
				# Procura outra janela sem alho
				target_opening = _pick_unguarded_opening()
				stun_timer = 0.9
				velocity = -facing * 35.0
				return

			if GameState.opening_boards[target_opening] <= 0:
				# Abertura arrombada — entra na casa!
				global_position = world_ref.get_opening_inside_pos(target_opening)
				return

			bang_timer -= delta
			if bang_timer <= 0.0:
				bang_timer = 2.6 if kind != "cortman" else 1.8
				window_attacked.emit(target_opening)
				GameState.play_sfx("hammer", -9.0, 0.65)
				p.add_shake(1.2)

func _pick_unguarded_opening() -> int:
	var candidates: Array[int] = []
	for i in range(6):
		if not GameState.opening_garlic[i]:
			candidates.append(i)
	if candidates.is_empty():
		return randi() % 6
	return candidates[randi() % candidates.size()]

func _process_society(delta: float) -> void:
	# Homens de preto: caçam vampiros mortos OU Neville!
	var target: Node2D = null
	var best_d := 99999.0
	if world_ref != null:
		for e in world_ref.enemies:
			if is_instance_valid(e) and e != self and e.kind != "society":
				var d := global_position.distance_to(e.global_position)
				if d < best_d:
					best_d = d
					target = e
		if target == null and is_instance_valid(world_ref.player):
			target = world_ref.player

	if target == null:
		return

	var dir := target.global_position - global_position
	var dist := dir.length()
	if dist > 48.0:
		facing = dir.normalized()
		velocity = facing * speed
		move_and_slide()
		_animate(delta)
	else:
		velocity = Vector2.ZERO
		facing = dir.normalized()
		if attack_timer <= 0.0:
			attack_timer = 1.25
			if target == world_ref.player:
				if world_ref.player.invuln_timer <= 0.0:
					GameState.damage_player(16.0, "Você caiu diante da Nova Sociedade.")
					world_ref.player.add_shake(4.5)
					world_ref.player.invuln_timer = 0.45
			elif target.has_method("take_bullet"):
				target.take_stake(facing, true)

	# Disparo à distância se Neville estiver no campo aberto
	shoot_timer -= delta
	if shoot_timer <= 0.0 and target == world_ref.player and dist < 170.0 and dist > 38.0:
		shoot_timer = 2.4
		if world_ref.has_method("spawn_enemy_bullet"):
			world_ref.spawn_enemy_bullet(global_position, facing)

func _animate(delta: float) -> void:
	var row := 0
	if absf(facing.x) > absf(facing.y):
		row = 6
		sprite.flip_h = facing.x < 0.0
	elif facing.y < 0.0:
		row = 3
		sprite.flip_h = false
	else:
		row = 0
		sprite.flip_h = false
	anim_time += delta * 6.5
	sprite.frame = row + (int(anim_time) % 2 + 1)

func take_stake(dir: Vector2, silent_force: bool = false) -> void:
	if is_sleeping:
		_die(false)
		return
	var dmg := 2.0 if GameState.disc_vampiris else 1.0
	if silent_force:
		dmg = 2.0
	hp -= dmg
	stun_timer = 0.35
	velocity = dir * 95.0
	_flash_hit()
	if hp <= 0.0:
		_die(false)

func take_bullet(dir: Vector2) -> void:
	if is_sleeping:
		wake_up()
	if kind == "society":
		hp -= 1.25
		stun_timer = 0.25
		velocity = dir * 70.0
		_flash_hit()
		if hp <= 0.0:
			_die(false)
		return

	# Fiel ao livro (Cap. 11/17): o bacilo fecha os ferimentos de bala com cola orgânica!
	stun_timer = 0.85
	velocity = dir * 115.0
	_flash_hit()
	floating_text.emit(global_position, "Bala selada! Use estaca!", Color(1.0, 0.72, 0.35))

func _flash_hit() -> void:
	sprite.modulate = Color(1.5, 0.35, 0.35)
	get_tree().create_timer(0.12).timeout.connect(func(): if is_instance_valid(sprite): sprite.modulate = Color.WHITE)

func _die(by_sun: bool) -> void:
	GameState.play_sfx("vamp_die", -5.0, randf_range(0.85, 1.15))
	var drop_blood := (kind != "society")
	enemy_died.emit(self, global_position, by_sun, drop_blood)
	queue_free()
