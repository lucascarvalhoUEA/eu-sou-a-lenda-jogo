extends Node

signal stats_changed
signal toast_message(text: String, color: Color)
signal story_card(title: String, subtitle: String, body: String, quote: String)
signal game_over_triggered(reason: String)
signal victory_triggered

const TILE_SIZE := 16
const ITEMS_TEX_PATH := "res://assets/sprites/items.png"
const FURNITURE_TEX_PATH := "res://assets/sprites/furniture.png"
const TILES_TEX_PATH := "res://assets/sprites/tiles.png"

# Modo de jogo: "campaign" (4 atos do livro) ou "survival"
var game_mode: String = "campaign"
var is_paused: bool = false
var is_modal_open: bool = false

# Tempo e clima
var day: int = 1
var hour: float = 6.25 # 06:15
var is_cloudy: bool = false
var dusk_warned: bool = false
var storm_intensity: float = 0.0

# Status do Robert Neville
var max_hp: float = 100.0
var hp: float = 100.0
var max_stamina: float = 100.0
var stamina: float = 100.0
var max_sanity: float = 100.0
var sanity: float = 90.0
var battery: float = 100.0
var flashlight_on: bool = false
var drunk_timer: float = 0.0
var player_noise: float = 0.0
var is_sneaking: bool = false

# Inventário (fiel à rotina de Neville)
var stakes: int = 5
var wood: int = 4
var garlic: int = 3
var fuel: int = 2
var food: int = 2
var ammo: int = 8
var blood_samples: int = 0
var whiskey: int = 2
var records_played: int = 0
var active_slot: int = 1 # 1: Estaca, 2: Pistola, 3: Comida, 4: Uísque

# Estado da Casa na Cimarron Street
var generator_fuel: float = 65.0 # 0..100
var generator_on: bool = true
var phonograph_timer: float = 0.0
var bowl_filled: bool = false
var garlic_harvest_ready: bool = true

# 6 aberturas da casa: idx 0..4 janelas, idx 5 porta principal
var opening_boards: Array[int] = [2, 2, 2, 1, 2, 3]
var opening_garlic: Array[bool] = [true, false, true, false, false, true]

# Progresso narrativo e científico (Ato I - IV)
var act: int = 1
var vampires_staked: int = 0
var sun_kills: int = 0
var bodies_burned: int = 0
var society_killed: int = 0

var disc_sun: bool = false
var disc_lymph: bool = false
var disc_vampiris: bool = false
var disc_garlic: bool = false
var disc_cross: bool = false
var disc_mutation: bool = false

# Arcos de personagens
var dog_stage: int = 0 # 0: longe, 1: tigela cheia, 2: amigo, 3: voltou doente, 4: morreu
var dog_trust: int = 0
var ruth_stage: int = 0 # 0: ausente, 1: no bosque, 2: em casa, 3: revelada/bilhete
var crypt_visited: bool = false
var act4_started: bool = false
var game_finished: bool = false

var sfx_streams: Dictionary = {}
var sfx_players: Array[AudioStreamPlayer] = []
var wind_player: AudioStreamPlayer

func _ready() -> void:
	_load_audio()

func _load_audio() -> void:
	var names := ["hammer", "stake", "gunshot", "step", "hurt", "vamp_die", "pickup", "music_chord", "dusk_bell", "bark", "discovery", "night_wind"]
	for n in names:
		var path := "res://assets/audio/%s.wav" % n
		if ResourceLoader.exists(path):
			sfx_streams[n] = load(path)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		sfx_players.append(p)
	wind_player = AudioStreamPlayer.new()
	wind_player.volume_db = -18.0
	add_child(wind_player)

func play_sfx(name: String, vol_db: float = -4.0, pitch: float = 1.0) -> void:
	if not sfx_streams.has(name):
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = sfx_streams[name]
			p.volume_db = vol_db
			p.pitch_scale = pitch
			p.play()
			return

func reset_game(mode: String = "campaign") -> void:
	game_mode = mode
	is_paused = false
	is_modal_open = false
	day = 1
	hour = 6.25
	is_cloudy = false
	dusk_warned = false
	storm_intensity = 0.0

	hp = 100.0
	stamina = 100.0
	sanity = 90.0
	battery = 100.0
	flashlight_on = false
	drunk_timer = 0.0
	player_noise = 0.0
	is_sneaking = false

	stakes = 5
	wood = 4
	garlic = 3
	fuel = 2
	food = 2
	ammo = 8
	blood_samples = 0
	whiskey = 2
	records_played = 0
	active_slot = 1

	generator_fuel = 65.0
	generator_on = true
	phonograph_timer = 0.0
	bowl_filled = false
	garlic_harvest_ready = true

	opening_boards = [2, 2, 2, 1, 2, 3]
	opening_garlic = [true, false, true, false, false, true]

	act = 1
	vampires_staked = 0
	sun_kills = 0
	bodies_burned = 0
	society_killed = 0

	disc_sun = false
	disc_lymph = false
	disc_vampiris = false
	disc_garlic = false
	disc_cross = false
	disc_mutation = false

	dog_stage = 0
	dog_trust = 0
	ruth_stage = 0
	crypt_visited = false
	act4_started = false
	game_finished = false
	stats_changed.emit()

func is_night() -> bool:
	return hour >= 18.0 or hour < 6.0

func is_dusk() -> bool:
	return hour >= 16.5 and hour < 18.0

func get_time_string() -> String:
	var h := int(floor(hour)) % 24
	var m := int(floor((hour - floor(hour)) * 60.0))
	return "%02d:%02d" % [h, m]

func get_act_label() -> String:
	if game_mode == "survival":
		return "SOBREVIVÊNCIA — CIMARRON ST."
	match act:
		1: return "ATO I: JANEIRO DE 1976"
		2: return "ATO II: MARÇO–ABRIL DE 1976"
		3: return "ATO III: JUNHO DE 1978"
		_: return "ATO IV: JANEIRO DE 1979"

func get_daily_checklist() -> Array[String]:
	var list: Array[String] = []
	if game_mode == "survival":
		list.append("• Manter tábuas e alho nas janelas")
		list.append("• Abastecer gerador (%d%%)" % int(generator_fuel))
		list.append("• Caçar vampiros ao dia (%d mortos)" % (vampires_staked + sun_kills))
		list.append("• Sobreviver ao pôr do sol (18:00)")
		return list

	match act:
		1:
			list.append("[%s] Afie estacas na Oficina (E)" % ("X" if vampires_staked > 0 or stakes >= 6 else " "))
			list.append("[%s] Descubra a Cripta a Leste (Sol)" % ("X" if disc_sun else " "))
			list.append("[%s] Pregue tábuas & alho até 18:00" % ("X" if _house_fortified() else " "))
		2:
			list.append("[%s] Encha a tigela do cachorro (calçada)" % ("X" if dog_stage >= 1 else " "))
			list.append("[%s] Analise sangue no Microscópio (%d/2)" % ["X" if disc_vampiris else " ", (1 if disc_lymph else 0) + (1 if disc_vampiris else 0)])
			list.append("[%s] Sobreviva ao cerco de Cortman" % ("X" if day >= 3 else " "))
		3:
			list.append("[%s] Investigue o Bosque ao Sudoeste (Ruth)" % ("X" if ruth_stage >= 2 else " "))
			list.append("[%s] Analise o sangue de Ruth no Lab" % ("X" if disc_mutation else " "))
		4:
			list.append("[!] Os Homens de Preto chegaram!")
			list.append("• Resista ao cerco na Cimarron St.")
	return list

func _house_fortified() -> bool:
	var ok := 0
	for b in opening_boards:
		if b >= 2:
			ok += 1
	return ok >= 5

func notify(text: String, color: Color = Color(0.95, 0.92, 0.82)) -> void:
	toast_message.emit(text, color)

func add_sanity(amount: float) -> void:
	sanity = clampf(sanity + amount, 0.0, max_sanity)
	stats_changed.emit()

func damage_player(amount: float, reason: String = "Você não resistiu ao cerco na Cimarron Street.") -> void:
	if game_finished:
		return
	hp = maxf(0.0, hp - amount)
	play_sfx("hurt", -2.0)
	stats_changed.emit()
	if hp <= 0.0:
		if game_mode == "campaign" and act == 4 and act4_started:
			# No livro, Neville é baleado e capturado no cerco final — leva ao epílogo da cela!
			trigger_ending()
		else:
			game_over_triggered.emit(reason)

func trigger_ending() -> void:
	if game_finished:
		return
	game_finished = true
	victory_triggered.emit()
