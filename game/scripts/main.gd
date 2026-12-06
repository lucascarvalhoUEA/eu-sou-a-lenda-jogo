extends Node2D

const TS := 16

var player: PlayerController
var hud: GameHUD
var canvas_mod: CanvasModulate
var house_light: PointLight2D
var lamp_light: PointLight2D
var fire_light: PointLight2D

var enemies: Array[EnemyEntity] = []
var projectiles: Array[Dictionary] = []
var interactables: Array[Dictionary] = []
var opening_sprites: Array[Dictionary] = []

var dog_npc: StoryNPC
var ruth_npc: StoryNPC

var spawn_timer: float = 0.0
var night_wind_timer: float = 1.0
var crypt_vampire_spawned: bool = false
var society_cars_spawned: bool = false
var bullet_layer: Node2D

# Posições das 6 aberturas da casa de Neville (tiles)
const OPENING_TILES := [
	Vector2(12, 13), # 0: Janela Oeste-Oficina
	Vector2(12, 19), # 1: Janela Oeste-Quarto
	Vector2(15, 21), # 2: Janela Sul-Esquerda
	Vector2(25, 21), # 3: Janela Sul-Direita
	Vector2(28, 17), # 4: Janela Leste-Sala
	Vector2(21, 21), # 5: Porta Principal
]
const OPENING_OUT_OFF := [
	Vector2(-18, 0),
	Vector2(-18, 0),
	Vector2(0, 18),
	Vector2(0, 18),
	Vector2(18, 0),
	Vector2(0, 18),
]
const OPENING_IN_OFF := [
	Vector2(18, 0),
	Vector2(18, 0),
	Vector2(0, -18),
	Vector2(0, -18),
	Vector2(-18, 0),
	Vector2(0, -18),
]

func _ready() -> void:
	WorldBuilder.build_world(self)
	_setup_lighting()
	_setup_openings()
	_setup_furniture_and_loot()
	_setup_player()
	_setup_npcs()

	bullet_layer = Node2D.new()
	bullet_layer.z_index = 15
	bullet_layer.draw.connect(_draw_projectiles)
	add_child(bullet_layer)

	hud = GameHUD.new()
	hud.world_ref = self
	hud.resume_requested.connect(func(): GameState.is_paused = false)
	hud.restart_requested.connect(_restart_game)
	hud.menu_requested.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	hud.continue_survival_requested.connect(_switch_to_survival)
	add_child(hud)

	_spawn_day_sleepers()

	if GameState.game_mode == "campaign":
		GameState.story_card.emit(
			"ATO I — JANEIRO DE 1976",
			"Cimarron Street, Los Angeles",
			"Cinco meses após a praga, Robert Neville é o último homem normal na cidade. Durante o dia, você precisa caçar vampiros em coma, recolher suprimentos e consertar as tábuas e o alho da casa.\n\nQuando o sol se puser às 18:00, Ben Cortman e a turba estarão na rua.",
			"\"Um homem pode se acostumar a tudo, se não tiver outro jeito.\""
		)

	if OS.get_cmdline_user_args().has("--snap-game"):
		_run_visual_snapshot()

func _run_visual_snapshot() -> void:
	await get_tree().create_timer(0.25).timeout
	hud.modal_panel.visible = false
	GameState.is_modal_open = false
	await get_tree().create_timer(0.25).timeout
	get_viewport().get_texture().get_image().save_png("C:/Users/lucas/.gemini/antigravity/brain/14f61295-ead6-4c35-a434-ca1e9dfbde75/scratch/snap_day.png")
	# Testa transição noturna com lanterna + Cortman na rua
	player.position = Vector2(21 * TS, 22 * TS)
	GameState.hour = 21.0
	GameState.flashlight_on = true
	player.aim_dir = Vector2(1.0, 0.25).normalized()
	_on_nightfall()
	for e in enemies:
		if is_instance_valid(e) and e.kind == "cortman":
			e.position = Vector2(26 * TS, 24 * TS)
			e._say("— Sai de casa, Neville!", 5.0)
	await get_tree().create_timer(0.45).timeout
	get_viewport().get_texture().get_image().save_png("C:/Users/lucas/.gemini/antigravity/brain/14f61295-ead6-4c35-a434-ca1e9dfbde75/scratch/snap_night.png")
	get_tree().quit()

func _restart_game() -> void:
	GameState.reset_game(GameState.game_mode)
	get_tree().reload_current_scene()

func _switch_to_survival() -> void:
	GameState.game_mode = "survival"
	GameState.hp = 100.0
	GameState.sanity = 85.0
	GameState.game_finished = false
	GameState.notify("Modo Sobrevivência Livre ativado! Boa sorte na Cimarron Street.", Color(0.6, 1.0, 0.7))

func _setup_lighting() -> void:
	canvas_mod = CanvasModulate.new()
	canvas_mod.color = Color.WHITE
	add_child(canvas_mod)

	# Luz da sala (ligada ao gerador)
	house_light = PointLight2D.new()
	house_light.texture = SpriteHelper.tex("res://assets/sprites/light.png")
	house_light.position = Vector2(20 * TS, 16 * TS)
	house_light.texture_scale = 2.6
	house_light.energy = 0.85
	house_light.color = Color(1.0, 0.82, 0.55)
	add_child(house_light)

	# Poste da calçada (ligado ao gerador!)
	lamp_light = PointLight2D.new()
	lamp_light.texture = SpriteHelper.tex("res://assets/sprites/light.png")
	lamp_light.position = Vector2(23 * TS, 22 * TS)
	lamp_light.texture_scale = 1.9
	lamp_light.energy = 1.0
	lamp_light.color = Color(1.0, 0.90, 0.65)
	add_child(lamp_light)

	# Brasa da Vala de Fogo
	fire_light = PointLight2D.new()
	fire_light.texture = SpriteHelper.tex("res://assets/sprites/light.png")
	fire_light.position = Vector2(6.5 * TS, 6.5 * TS)
	fire_light.texture_scale = 1.8
	fire_light.energy = 1.1
	fire_light.color = Color(1.0, 0.45, 0.16)
	add_child(fire_light)

func _setup_openings() -> void:
	for i in range(6):
		var pos: Vector2 = OPENING_TILES[i] * TS + Vector2(8, 8)
		var is_door := (i == 5)
		var sp := Sprite2D.new()
		sp.texture = SpriteHelper.tex("res://assets/sprites/door.png" if is_door else "res://assets/sprites/window.png")
		sp.hframes = 5 if is_door else 4
		sp.position = pos
		sp.z_index = 5
		add_child(sp)

		var gsp := Sprite2D.new()
		gsp.texture = SpriteHelper.item_icon(1) # alho
		gsp.scale = Vector2(0.75, 0.75)
		gsp.position = pos + Vector2(6, -6)
		gsp.z_index = 6
		add_child(gsp)

		opening_sprites.append({"sprite": sp, "garlic": gsp, "is_door": is_door})
		_add_interactable(pos, 26.0, "opening", i, "Pregar Tábua / Alho")
	_refresh_openings_visuals()

func _refresh_openings_visuals() -> void:
	for i in range(6):
		var d := opening_sprites[i]
		var sp: Sprite2D = d.sprite
		var gsp: Sprite2D = d.garlic
		var max_f := 4 if d.is_door else 3
		sp.frame = clampi(GameState.opening_boards[i], 0, max_f)
		gsp.visible = GameState.opening_garlic[i]

func _setup_furniture_and_loot() -> void:
	# Mobília dentro da casa de Neville
	_place_prop(Vector2(14, 12), 1, "workbench", "Oficina: Afiar Estacas (1 Mad -> 2 Est)")
	_place_prop(Vector2(20, 12), 0, "microscope", "Laboratório: Analisar Sangue no Microscópio")
	_place_prop(Vector2(26, 12), 2, "generator", "Gerador: Abastecer com Gasolina")
	_place_prop(Vector2(13, 18), 4, "bed", "Cama: Dormir / Descansar até Amanhecer")
	_place_prop(Vector2(16, 17), 7, "fridge", "Despensa: Pegar Ração e Munição")
	_place_prop(Vector2(19, 17), 3, "phonograph", "Vitrola: Tocar Beethoven (+Sanidade)")
	_place_prop(Vector2(21, 18), 8, "")
	_place_prop(Vector2(25, 17), 9, "bar", "Mini-Bar: Pegar Uísque")
	_place_prop(Vector2(17, 7), 13, "garlic_patch", "Estufa: Colher Alho")

	# Tigela do cachorro na calçada
	var bowl_pos := Vector2(19 * TS + 8, 22 * TS + 8)
	var bsp := Sprite2D.new()
	bsp.texture = SpriteHelper.furniture_icon(10)
	bsp.position = bowl_pos
	bsp.z_index = 4
	add_child(bsp)
	_add_interactable(bowl_pos, 24.0, "bowl", bsp, "Encher Tigela do Cachorro (1 Comida)")

	# Vala de Fogo
	_add_interactable(Vector2(6.5 * TS, 6.5 * TS), 34.0, "ash_pit", 0, "Vala de Fogo: Queimar Restos (+Sanidade)")

	# Cripta de Virgínia (Cemitério)
	_place_prop(Vector2(63, 9), 14, "crypt", "Cripta de Virgínia: Inspecionar")

	# Sofá vermelho na casa do Cortman (referência fiel ao livro!)
	_place_prop(Vector2(46, 14), 8, "")

	# Geladeiras / Prateleiras do Mercado & Sears
	_place_prop(Vector2(45, 32), 7, "")
	_place_prop(Vector2(48, 32), 5, "")
	_place_prop(Vector2(55, 32), 5, "")
	_place_prop(Vector2(58, 35), 7, "")

	# Caixas de suprimentos espalhadas (Sears, Cortman, Casas Queimadas, Terreno)
	var crates := [
		Vector2(8, 16),   # Casas incendiadas
		Vector2(43, 13),  # Casa do Cortman
		Vector2(49, 18),  # Casa do Cortman
		Vector2(44, 38),  # Sears / Mercado
		Vector2(50, 35),  # Sears / Mercado
		Vector2(57, 38),  # Sears / Mercado
		Vector2(59, 32),  # Sears / Mercado
		Vector2(15, 35),  # Bosque
		Vector2(56, 12),  # Cemitério
	]
	for idx in range(crates.size()):
		_place_prop(crates[idx], 12, "crate", "Vasculhar Suprimentos", idx)

func _place_prop(tile: Vector2, furn_idx: int, interact_kind: String, label_txt: String = "", extra: Variant = 0) -> void:
	var pos := tile * TS + Vector2(8, 8)
	var sp := Sprite2D.new()
	sp.texture = SpriteHelper.furniture_icon(furn_idx)
	sp.position = pos
	sp.z_index = 4
	add_child(sp)
	if interact_kind != "":
		_add_interactable(pos, 26.0, interact_kind, {"sprite": sp, "used": false, "extra": extra}, label_txt)

func _add_interactable(pos: Vector2, radius: float, kind: String, data: Variant, label_txt: String) -> void:
	interactables.append({
		"pos": pos,
		"radius": radius,
		"kind": kind,
		"data": data,
		"label": label_txt,
	})

func _setup_player() -> void:
	player = PlayerController.new()
	player.position = Vector2(20 * TS, 18 * TS)
	player.z_index = 10
	player.attacked_area.connect(_on_player_attack)
	player.bullet_fired.connect(_on_player_shoot)
	player.interact_requested.connect(_on_player_interact)
	add_child(player)

func _setup_npcs() -> void:
	var bowl_pos := Vector2(19 * TS + 8, 22 * TS + 8)
	dog_npc = StoryNPC.new()
	dog_npc.setup("dog", Vector2(14 * TS, 34 * TS), bowl_pos, self)
	dog_npc.z_index = 9
	add_child(dog_npc)
	_add_interactable(bowl_pos, 32.0, "dog_npc", dog_npc, "Acalmar / Fazer Carinho no Cachorro")

	ruth_npc = StoryNPC.new()
	ruth_npc.setup("ruth", Vector2(12 * TS, 37 * TS), bowl_pos, self)
	ruth_npc.z_index = 9
	add_child(ruth_npc)

func _process(delta: float) -> void:
	if GameState.is_paused or GameState.is_modal_open or GameState.game_finished:
		return

	_update_time_and_climate(delta)
	_update_generator_and_sanity(delta)
	_update_spawning(delta)
	_update_projectiles(delta)
	_update_prompt()
	_check_story_triggers()

func _update_time_and_climate(delta: float) -> void:
	var prev_night := GameState.is_night()
	var rate := (12.0 / 75.0) if not prev_night else (12.0 / 55.0)
	GameState.hour += rate * delta

	if GameState.hour >= 24.0:
		GameState.hour -= 24.0
		GameState.day += 1
		GameState.dusk_warned = false
		GameState.is_cloudy = (GameState.day % 2 == 0)
		_on_new_day()

	if not GameState.dusk_warned and GameState.hour >= 16.5 and GameState.hour < 18.0:
		GameState.dusk_warned = true
		GameState.play_sfx("dusk_bell", -4.0)
		var msg := "O céu nublado engana — já vai escurecer! Volte para a Cimarron Street!" if GameState.is_cloudy else "16:30 — Falta pouco para o pôr do sol! Corra para casa!"
		GameState.notify(msg, Color(1.0, 0.55, 0.3))

	var now_night := GameState.is_night()
	if not prev_night and now_night:
		GameState.play_sfx("dusk_bell", -2.0, 0.85)
		GameState.notify("18:00 — Anoiteceu! Ben Cortman e os vampiros estão lá fora!", Color(1.0, 0.3, 0.3))
		_on_nightfall()
	elif prev_night and not now_night:
		GameState.notify("06:00 — O sol nasceu sobre Los Angeles!", Color(1.0, 0.92, 0.55))
		_on_sunrise()

	# Iluminação dinâmica
	var target_col := Color(0.98, 0.96, 0.91)
	if GameState.is_cloudy and not now_night:
		target_col = Color(0.76, 0.78, 0.80)
	if GameState.hour >= 16.0 and GameState.hour < 18.0:
		var t := (GameState.hour - 16.0) / 2.0
		target_col = target_col.lerp(Color(0.86, 0.48, 0.36), clampf(t * 1.4, 0.0, 1.0))
		if t > 0.6:
			target_col = target_col.lerp(Color(0.11, 0.12, 0.20), (t - 0.6) / 0.4)
	elif now_night:
		target_col = Color(0.11, 0.12, 0.20)
	elif GameState.hour >= 6.0 and GameState.hour < 7.0:
		var t := GameState.hour - 6.0
		target_col = Color(0.18, 0.16, 0.24).lerp(target_col, t)

	canvas_mod.color = canvas_mod.color.lerp(target_col, 3.0 * delta)
	GameState.stats_changed.emit()

func _update_generator_and_sanity(delta: float) -> void:
	if GameState.generator_on and GameState.generator_fuel > 0.0:
		GameState.generator_fuel = maxf(0.0, GameState.generator_fuel - 0.75 * delta)
		if GameState.generator_fuel <= 0.0:
			GameState.generator_on = false
			GameState.notify("O gerador parou! A casa e o poste da rua ficaram às escuras!", Color(1.0, 0.4, 0.35))
	house_light.enabled = GameState.generator_on and GameState.generator_fuel > 0.0
	lamp_light.enabled = GameState.generator_on and GameState.generator_fuel > 0.0

	if GameState.phonograph_timer > 0.0:
		GameState.phonograph_timer -= delta
		GameState.add_sanity(2.8 * delta)

	# Recarrega bateria dentro de casa com gerador ligado
	if is_point_in_neville_house(player.global_position) and GameState.generator_on:
		GameState.battery = minf(100.0, GameState.battery + 8.0 * delta)

	# Sanidade cai devagar à noite no escuro/silêncio
	if GameState.is_night() and GameState.phonograph_timer <= 0.0:
		var drain := 0.85 if is_point_in_neville_house(player.global_position) else 1.55
		GameState.sanity = maxf(0.0, GameState.sanity - drain * delta)
		if GameState.sanity < 20.0:
			player.add_shake(0.6)

	# Vento noturno atmosférico
	if GameState.is_night():
		night_wind_timer -= delta
		if night_wind_timer <= 0.0:
			night_wind_timer = 5.5
			GameState.play_sfx("night_wind", -15.0)

func _update_spawning(delta: float) -> void:
	if not GameState.is_night():
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		var max_e := 6 + GameState.day * 2
		if GameState.act == 4 and GameState.act4_started:
			max_e = 10
		if enemies.size() < max_e:
			if GameState.act == 4 and GameState.act4_started:
				_spawn_night_enemy("society" if randf() < 0.65 else "vampire")
			else:
				_spawn_night_enemy("vampire_f" if randf() < 0.38 else "vampire")
		spawn_timer = 6.0 if GameState.act < 4 else 4.2

func _on_new_day() -> void:
	# Reabastece estufa, geladeira, bar e algumas caixas
	GameState.garlic_harvest_ready = true
	for it in interactables:
		if it.kind in ["fridge", "bar", "crate"]:
			it.data.used = false
			if it.data.has("sprite") and it.kind == "crate":
				it.data.sprite.modulate = Color.WHITE

func _on_sunrise() -> void:
	_spawn_day_sleepers()
	# Avanço de Atos fiel ao livro
	if GameState.game_mode == "campaign":
		if GameState.act == 1 and (GameState.day >= 2 or GameState.disc_sun):
			GameState.act = 2
			GameState.story_card.emit(
				"ATO II — MARÇO DE 1976",
				"Ciência Contra Superstição",
				"Após sobreviver às primeiras noites e descobrir que a luz solar pulveriza os infectados, Neville decide investigar a causa da praga.\n\n• Encha a tigela na calçada para conquistar o Cachorro.\n• Leve Amostras de Sangue ao Microscópio no Laboratório!",
				"\"O primeiro passo era conseguir um microscópio.\""
			)
		elif GameState.act == 2 and GameState.disc_vampiris and GameState.day >= 3:
			if GameState.dog_stage == 2:
				GameState.dog_stage = 3
				GameState.play_sfx("bark", -6.0, 0.7)
				GameState.notify("O cachorro voltou doente... de língua escura e olhos vidrados.", Color(0.95, 0.55, 0.5))

func _on_nightfall() -> void:
	# Garante Ben Cortman à noite
	var has_cortman := false
	for e in enemies:
		if is_instance_valid(e) and e.kind == "cortman":
			has_cortman = true
	if not has_cortman and GameState.act < 4:
		_spawn_night_enemy("cortman")

	if GameState.game_mode == "campaign" and GameState.act == 4 and not GameState.act4_started:
		GameState.act4_started = true
		if not society_cars_spawned:
			society_cars_spawned = true
			for cx in [30, 32]:
				var car := Sprite2D.new()
				car.texture = SpriteHelper.tex("res://assets/sprites/cars.png")
				car.hframes = 4
				car.frame = 3 # carro preto dos homens da nova sociedade!
				car.position = Vector2(cx * TS, 25 * TS)
				car.z_index = 4
				add_child(car)
				var cl := PointLight2D.new()
				cl.texture = SpriteHelper.tex("res://assets/sprites/flashlight_cone.png")
				cl.position = Vector2(-12, 0)
				cl.rotation = PI
				cl.color = Color(0.85, 0.92, 1.0)
				cl.energy = 1.4
				car.add_child(cl)
		GameState.story_card.emit(
			"ATO IV — JANEIRO DE 1979",
			"A Nova Sociedade",
			"Carros pretos com holofotes invadem a Cimarron Street. Os Homens de Preto caçam tanto os mortos-vivos (incluindo Ben Cortman) quanto Robert Neville.\n\nResista ao cerco final!",
			"\"Novas sociedades são sempre primitivas.\""
		)
		for i in range(4):
			_spawn_night_enemy("society")

func _spawn_day_sleepers() -> void:
	var spots := [
		Vector2(44 * TS, 16 * TS), # Casa Cortman
		Vector2(48 * TS, 14 * TS), # Casa Cortman
		Vector2(45 * TS, 36 * TS), # Mercado / Sears
		Vector2(55 * TS, 36 * TS), # Sears fundo
		Vector2(57 * TS, 32 * TS), # Sears
	]
	for s in spots:
		var e := EnemyEntity.new()
		e.setup("sleeper", self, true)
		e.position = s
		e.z_index = 9
		e.enemy_died.connect(_on_enemy_died)
		e.window_attacked.connect(_on_window_attacked)
		e.floating_text.connect(_spawn_floating_text)
		add_child(e)
		enemies.append(e)

func _spawn_night_enemy(kind: String) -> void:
	var spawns := [
		Vector2(5 * TS, 24 * TS),
		Vector2(36 * TS, 3 * TS),
		Vector2(36 * TS, 42 * TS),
		Vector2(48 * TS, 24 * TS),
	]
	var e := EnemyEntity.new()
	e.setup(kind, self, false)
	e.position = spawns[randi() % spawns.size()] + Vector2(randf_range(-16, 16), randf_range(-16, 16))
	e.z_index = 10
	e.enemy_died.connect(_on_enemy_died)
	e.window_attacked.connect(_on_window_attacked)
	e.floating_text.connect(_spawn_floating_text)
	add_child(e)
	enemies.append(e)

func _on_window_attacked(idx: int) -> void:
	if GameState.opening_boards[idx] > 0:
		GameState.opening_boards[idx] -= 1
		_refresh_openings_visuals()
		if GameState.opening_boards[idx] == 0:
			GameState.notify("ALERTA! Arrombaram uma janela/porta da casa!", Color(1.0, 0.25, 0.25))
		else:
			GameState.notify("Estão batendo nas tábuas da janela!", Color(1.0, 0.65, 0.35))

func _on_enemy_died(enemy: EnemyEntity, pos: Vector2, by_sun: bool, drop_blood: bool) -> void:
	enemies.erase(enemy)
	# Marca visual: monte de pó se pelo sol, ou corpo com estaca
	var corpse := Sprite2D.new()
	corpse.texture = SpriteHelper.tex("res://assets/sprites/sleepers.png")
	corpse.hframes = 4
	corpse.frame = 3 if by_sun else 2
	corpse.position = pos
	corpse.z_index = 3
	add_child(corpse)

	if by_sun:
		GameState.sun_kills += 1
		if not GameState.disc_sun:
			GameState.disc_sun = true
			GameState.play_sfx("discovery", -3.0)
			GameState.story_card.emit(
				"DESCOBERTA CIENTÍFICA!",
				"A Luz do Sol Mata",
				"Ao expor o vampiro à luz solar direta, ele se desfez em pó em segundos! Tudo está ligado ao sangue e à fotossensibilidade do microrganismo.",
				"\"A luz do sol! ... O relógio estava parado.\""
			)
	elif enemy.kind == "society":
		GameState.society_killed += 1
		if GameState.game_mode == "campaign" and GameState.act == 4 and GameState.society_killed >= 5:
			# No clímax, após derrotar a vanguarda, Neville acaba cercado pela multidão final
			GameState.trigger_ending()
	else:
		GameState.vampires_staked += 1

	if drop_blood and GameState.blood_samples < 4:
		GameState.blood_samples += 1
		_spawn_floating_text(pos, "+1 Amostra de Sangue", Color(0.95, 0.45, 0.5))

	GameState.stats_changed.emit()

func _on_player_attack(origin: Vector2, dir: Vector2, radius: float, is_stake: bool) -> void:
	if is_stake and GameState.stakes <= 0:
		# Ainda permite golpear com o martelo para empurrar, mas avisa!
		GameState.notify("Sem estacas afiadas! Vá à Bancada da Oficina.", Color(1.0, 0.55, 0.4))
	var hit_any := false
	for e in enemies.duplicate():
		if is_instance_valid(e) and e.global_position.distance_to(origin) <= radius + 6.0:
			hit_any = true
			if e.is_sleeping and GameState.stakes > 0:
				GameState.stakes -= 1
				e.take_stake(dir)
			elif GameState.stakes > 0:
				e.take_stake(dir)
			else:
				# Empurrão de martelo
				e.stun_timer = 0.45
				e.velocity = dir * 90.0
	if hit_any:
		GameState.stats_changed.emit()

func _on_player_shoot(origin: Vector2, dir: Vector2) -> void:
	projectiles.append({"pos": origin, "vel": dir * 320.0, "life": 0.9, "from_player": true})

func spawn_enemy_bullet(origin: Vector2, dir: Vector2) -> void:
	GameState.play_sfx("gunshot", -7.0, 0.85)
	projectiles.append({"pos": origin, "vel": dir * 210.0, "life": 1.1, "from_player": false})

func _update_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var pr: Dictionary = projectiles[i]
		pr.pos += pr.vel * delta
		pr.life = float(pr.life) - delta
		var remove: bool = float(pr.life) <= 0.0
		if pr.from_player:
			for e in enemies.duplicate():
				if is_instance_valid(e) and e.global_position.distance_to(pr.pos) < 10.0:
					e.take_bullet(pr.vel.normalized())
					remove = true
					break
		else:
			if player.global_position.distance_to(pr.pos) < 9.0:
				if player.invuln_timer <= 0.0:
					GameState.damage_player(16.0, "Baleado pelos Homens de Preto na Cimarron Street.")
					player.add_shake(4.0)
				remove = true
		if remove:
			projectiles.remove_at(i)
	bullet_layer.queue_redraw()

func _draw_projectiles() -> void:
	for pr in projectiles:
		var col := Color(1.0, 0.9, 0.4) if pr.from_player else Color(1.0, 0.35, 0.3)
		bullet_layer.draw_circle(pr.pos, 2.0, col)

func _update_prompt() -> void:
	var best := _find_nearest_interactable(player.global_position)
	if best.is_empty():
		# Verifica Ruth no mundo
		if ruth_npc.visible and player.global_position.distance_to(ruth_npc.global_position) < 28.0:
			player.prompt_label.text = "[E] Falar com Ruth" if GameState.ruth_stage <= 1 else "[E] Testar Alho em Ruth"
		else:
			player.prompt_label.text = ""
	else:
		player.prompt_label.text = "[E] " + best.label

func _find_nearest_interactable(pos: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 9999.0
	for it in interactables:
		var d := pos.distance_to(it.pos)
		if d <= it.radius and d < best_d:
			if it.kind == "dog_npc" and (GameState.act < 2 or GameState.dog_stage == 0 or GameState.dog_stage >= 4):
				continue
			best_d = d
			best = it
	return best

func _on_player_interact(pos: Vector2) -> void:
	# Primeiro verifica Ruth
	if ruth_npc.visible and pos.distance_to(ruth_npc.global_position) < 30.0:
		_interact_ruth()
		return

	var it := _find_nearest_interactable(pos)
	if it.is_empty():
		return

	match it.kind:
		"opening":
			_interact_opening(int(it.data))
		"workbench":
			if GameState.wood >= 1:
				GameState.wood -= 1
				GameState.stakes += 2
				GameState.play_sfx("hammer", -4.0, 1.15)
				GameState.notify("Afiou 2 Estacas no torno da oficina! (-1 Madeira)", Color(0.75, 0.95, 0.7))
			else:
				GameState.notify("Precisa de 1 Madeira! Procure no Mercado/Sears.", Color(1.0, 0.6, 0.4))
		"microscope":
			_interact_microscope()
		"generator":
			if GameState.fuel >= 1:
				GameState.fuel -= 1
				GameState.generator_fuel = minf(100.0, GameState.generator_fuel + 45.0)
				GameState.generator_on = true
				GameState.play_sfx("pickup", -3.0, 0.8)
				GameState.notify("Gerador abastecido! Luz da casa e poste restaurados.", Color(0.7, 1.0, 0.7))
			else:
				GameState.notify("Sem gasolina! Vasculhe o Mercado ou as casas.", Color(1.0, 0.6, 0.4))
		"bed":
			if GameState.hour >= 20.5 or GameState.hour < 5.0:
				GameState.hour = 5.5
				GameState.hp = minf(100.0, GameState.hp + 35.0)
				GameState.add_sanity(20.0)
				GameState.play_sfx("pickup", -5.0, 0.7)
				GameState.notify("Você dormiu com tampões de ouvido até as 05:30.", Color(0.8, 0.9, 1.0))
			else:
				GameState.notify("Só é seguro dormir à noite (após 20:30)!", Color(1.0, 0.75, 0.4))
		"fridge":
			if not it.data.used:
				it.data.used = true
				GameState.food += 1
				GameState.ammo += 3
				GameState.play_sfx("pickup")
				GameState.notify("Pegou +1 Ração e +3 Munições da despensa (ex-quarto de Kathy).", Color(0.75, 0.95, 0.75))
			else:
				GameState.notify("Despensa já verificada hoje. Volte amanhã!")
		"phonograph":
			GameState.phonograph_timer = 18.0
			GameState.records_played += 1
			GameState.play_sfx("music_chord", -3.0)
			GameState.add_sanity(18.0)
			GameState.notify("Tocando Beethoven na vitrola... (+Sanidade)", Color(0.85, 0.85, 1.0))
		"bar":
			if not it.data.used:
				it.data.used = true
				GameState.whiskey += 1
				GameState.play_sfx("pickup")
				GameState.notify("Pegou +1 garrafa de Uísque no mini-bar.", Color(0.95, 0.78, 0.45))
			else:
				GameState.notify("Já pegou uísque hoje.")
		"garlic_patch":
			if GameState.garlic_harvest_ready:
				GameState.garlic_harvest_ready = false
				GameState.garlic += 2
				GameState.play_sfx("pickup")
				GameState.notify("Colheu +2 colares de alho da estufa!", Color(0.75, 1.0, 0.7))
			else:
				GameState.notify("A estufa precisa de um dia para crescer mais alho.")
		"bowl":
			if not GameState.bowl_filled:
				if GameState.food >= 1:
					GameState.food -= 1
					GameState.bowl_filled = true
					var bsp: Sprite2D = it.data
					bsp.texture = SpriteHelper.furniture_icon(11)
					if GameState.dog_stage == 0:
						GameState.dog_stage = 1
					GameState.play_sfx("pickup")
					GameState.notify("Colocou carne na tigela cercada de alho na calçada.", Color(0.8, 0.95, 0.7))
				else:
					GameState.notify("Precisa de 1 Comida para a tigela!", Color(1.0, 0.65, 0.4))
			else:
				GameState.notify("A tigela já está cheia esperando pelo cachorro.")
		"dog_npc":
			_interact_dog()
		"ash_pit":
			GameState.bodies_burned += 1
			GameState.add_sanity(12.0)
			GameState.play_sfx("pickup", -5.0, 0.75)
			GameState.notify("Vala de Fogo — lembrança amarga de Kathy, mas mantém a rua limpa.", Color(1.0, 0.65, 0.35))
		"crypt":
			_interact_crypt()
		"crate":
			_interact_crate(it.data)
	GameState.stats_changed.emit()

func _interact_opening(idx: int) -> void:
	var max_b := 4 if idx == 5 else 3
	if GameState.opening_boards[idx] < max_b:
		if GameState.wood >= 1:
			GameState.wood -= 1
			GameState.opening_boards[idx] += 1
			GameState.play_sfx("hammer", -3.0)
			_refresh_openings_visuals()
			GameState.notify("Pregou uma tábua na abertura (%d/%d)." % [GameState.opening_boards[idx], max_b], Color(0.85, 0.95, 0.75))
		else:
			GameState.notify("Sem madeira! Busque caixas no Mercado/Sears.", Color(1.0, 0.55, 0.4))
	elif not GameState.opening_garlic[idx]:
		if GameState.garlic >= 1:
			GameState.garlic -= 1
			GameState.opening_garlic[idx] = true
			GameState.play_sfx("pickup", -4.0)
			_refresh_openings_visuals()
			GameState.notify("Pendurou um colar de alho!", Color(0.75, 1.0, 0.75))
		else:
			GameState.notify("Sem alho! Colha na estufa atrás da casa.", Color(1.0, 0.65, 0.4))
	else:
		GameState.notify("Janela totalmente fortificada com tábuas e alho!")

func _interact_microscope() -> void:
	if GameState.ruth_stage == 2 and not GameState.disc_mutation:
		GameState.disc_mutation = true
		GameState.ruth_stage = 3
		GameState.play_sfx("discovery", -2.0)
		GameState.act = 4
		GameState.story_card.emit(
			"ATO III — A REVELAÇÃO DE RUTH",
			"\"Bactérias também podem ser mutantes.\"",
			"Ao analisar o sangue de Ruth no microscópio, você vê o bacilo — ela foge deixando um bilhete:\n\n\"Robert, sou uma espiã. Você matou meu marido. Os infectados vivos controlam o germe com pílulas e formaram uma Nova Sociedade. Saia da sua casa, vá para as montanhas...\"",
			"\"Saia da sua casa, vá para as montanhas, salve-se.\""
		)
		return

	if GameState.blood_samples <= 0:
		GameState.notify("Sem amostras de sangue! Mate vampiros para coletar.", Color(1.0, 0.65, 0.4))
		return

	GameState.blood_samples -= 1
	GameState.play_sfx("discovery", -3.0)
	if not GameState.disc_lymph:
		GameState.disc_lymph = true
		GameState.story_card.emit(
			"DESCOBERTA CIENTÍFICA (1/2)",
			"Teoria dos Germes & Esporos",
			"As tempestades de poeira espalham esporos que entram por feridas. Nos mortos-vivos, o germe produz uma cola orgânica que fecha ferimentos de bala — por isso pistolas apenas os atordoam!",
			"\"O primeiro passo era conseguir um microscópio.\""
		)
	elif not GameState.disc_vampiris:
		GameState.disc_vampiris = true
		GameState.story_card.emit(
			"DESCOBERTA CIENTÍFICA (2/2)",
			"\"Eu te nomeio Vampiris!\"",
			"Você isolou o bacilo anaeróbio! Ele odeia oxigênio: por isso a estaca funciona — não pelo coração, mas porque abre o corpo ao ar, transformando o bacilo em parasita que devora o hospedeiro!\n\n[BÔNUS: Suas estacas agora eliminam vampiros com 1 golpe!]",
			"\"O vampiro era real. Apenas sua verdadeira história nunca havia sido contada.\""
		)
	else:
		GameState.add_sanity(10.0)
		GameState.notify("Amostra catalogada. O bacilo Vampiris reage imediatamente à luz UV (+10 Sanidade).", Color(0.7, 1.0, 0.85))

func _interact_dog() -> void:
	if GameState.dog_stage == 1:
		if GameState.is_sneaking or player.velocity.length() < 20.0:
			GameState.dog_trust += 1
			GameState.play_sfx("bark", -5.0, 1.1)
			if GameState.dog_trust >= 2:
				GameState.dog_stage = 2
				GameState.add_sanity(25.0)
				GameState.story_card.emit(
					"UM COMPANHEIRO NA SOLIDÃO",
					"Sombras de Ândrocles",
					"Após dias falando baixo com ele na calçada, o vira-lata marrom e branco finalmente aceita sua mão e o segue. É a primeira vez em quase um ano que você não está sozinho.",
					"\"Um ano é um longo tempo para viver no silêncio.\""
				)
			else:
				GameState.notify("Você conversa calmo com o cachorro... Ele parece confiar um pouco mais. (Fale mais uma vez)", Color(0.85, 0.95, 0.75))
		else:
			GameState.notify("Aproxime-se devagar (C para esgueirar) para não assustar o cão!")
	elif GameState.dog_stage == 2:
		GameState.play_sfx("bark", -6.0, 1.2)
		GameState.add_sanity(5.0)
		GameState.notify("O cachorro abana o rabo ao seu lado (+5 Sanidade).", Color(0.8, 0.95, 0.8))
	elif GameState.dog_stage == 3:
		GameState.dog_stage = 4
		GameState.story_card.emit(
			"O PESO DA ESPERANÇA",
			"\"Em uma semana o cachorro estava morto.\"",
			"O vira-lata voltou infectado, tentando cavar a terra para se enterrar. Neville passou a noite acalmando-o antes que sucumbisse. A esperança também cobra seu preço.\n\n[ATO III desbloqueado ao amanhecer — explore o Bosque ao Sudoeste!]",
			"\"Eles não eram invencíveis.\""
		)
		if GameState.game_mode == "campaign" and GameState.act < 3:
			GameState.act = 3

func _interact_ruth() -> void:
	if GameState.ruth_stage <= 1:
		GameState.ruth_stage = 2
		GameState.play_sfx("discovery", -4.0)
		GameState.story_card.emit(
			"ATO III — JUNHO DE 1978",
			"Encontro com Ruth",
			"Uma mulher ruiva de vestido branco sujo caminha sob a luz do sol! Ela diz se chamar Ruth e ter vindo de Inglewood.\n\nLeve-a para sua casa e examine uma amostra do sangue dela no Microscópio do Laboratório (ou converse com ela lá dentro).",
			"\"Não posso julgá-lo.\""
		)
	elif GameState.ruth_stage == 2:
		GameState.notify("Ruth se recusa a cheirar o alho... Analise o sangue dela no Microscópio do Laboratório!", Color(1.0, 0.72, 0.45))

func _interact_crypt() -> void:
	if not GameState.crypt_visited:
		GameState.crypt_visited = true
		if not crypt_vampire_spawned:
			crypt_vampire_spawned = true
			var e := EnemyEntity.new()
			e.setup("vampire", self, false)
			e.position = Vector2(61 * TS, 9 * TS)
			e.z_index = 10
			e.enemy_died.connect(_on_enemy_died)
			e.window_attacked.connect(_on_window_attacked)
			e.floating_text.connect(_spawn_floating_text)
			add_child(e)
			enemies.append(e)
			GameState.notify("A Cripta de Virgínia está aberta! Um vampiro saiu lá de dentro — empurre-o para a luz do sol!", Color(1.0, 0.78, 0.4))
	else:
		GameState.add_sanity(8.0)
		GameState.notify("Caixão selado de Virgínia, protegido com alho.", Color(0.85, 0.85, 0.92))

func _interact_crate(d: Dictionary) -> void:
	if d.used:
		GameState.notify("Caixa já vasculhada.")
		return
	d.used = true
	d.sprite.modulate = Color(0.55, 0.55, 0.55)
	GameState.play_sfx("pickup")
	var r := int(d.extra) % 4
	match r:
		0:
			GameState.wood += 2
			GameState.food += 1
			GameState.notify("Encontrou +2 Madeiras e +1 Comida!", Color(0.75, 0.95, 0.7))
		1:
			GameState.fuel += 1
			GameState.ammo += 3
			GameState.notify("Encontrou +1 Gasolina e +3 Munições!", Color(0.75, 0.95, 0.7))
		2:
			GameState.wood += 1
			GameState.garlic += 2
			GameState.notify("Encontrou +1 Madeira e +2 Alhos!", Color(0.75, 0.95, 0.7))
		_:
			GameState.ammo += 4
			GameState.whiskey += 1
			GameState.notify("Encontrou +4 Munições e +1 Uísque!", Color(0.75, 0.95, 0.7))

func _check_story_triggers() -> void:
	if GameState.game_mode == "campaign" and GameState.act == 2 and GameState.disc_vampiris and GameState.dog_stage == 0 and GameState.day >= 3:
		GameState.act = 3
		GameState.notify("Junho de 1978 — Alguém foi vista caminhando sob o sol no Bosque ao Sudoeste!", Color(0.95, 0.85, 0.45))

func _spawn_floating_text(pos: Vector2, msg: String, color: Color) -> void:
	var l := Label.new()
	l.text = msg
	l.position = pos + Vector2(-45, -20)
	l.custom_minimum_size = Vector2(90, 14)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 7)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	l.add_theme_constant_override("outline_size", 2)
	l.z_index = 40
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 18.0, 1.3)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.3)
	tw.tween_callback(l.queue_free)

# --- Helpers espaciais ---
func is_point_in_neville_house(p: Vector2) -> bool:
	var tx := p.x / TS
	var ty := p.y / TS
	return tx >= 12.2 and tx <= 28.0 and ty >= 10.2 and ty <= 21.0

func is_point_indoors(p: Vector2) -> bool:
	var tx := p.x / TS
	var ty := p.y / TS
	if is_point_in_neville_house(p):
		return true
	if tx >= 41.2 and tx <= 51.0 and ty >= 11.2 and ty <= 21.0:
		return true # Casa Cortman
	if tx >= 42.2 and tx <= 61.0 and ty >= 29.2 and ty <= 41.0:
		return true # Sears / Mercado
	if tx >= 60.2 and tx <= 65.0 and ty >= 6.2 and ty <= 12.0:
		return true # Cripta
	return false

func get_opening_outside_pos(idx: int) -> Vector2:
	return OPENING_TILES[idx] * TS + Vector2(8, 8) + OPENING_OUT_OFF[idx]

func get_opening_inside_pos(idx: int) -> Vector2:
	return OPENING_TILES[idx] * TS + Vector2(8, 8) + OPENING_IN_OFF[idx]

func get_neville_living_room_pos() -> Vector2:
	return Vector2(21 * TS, 18 * TS)
