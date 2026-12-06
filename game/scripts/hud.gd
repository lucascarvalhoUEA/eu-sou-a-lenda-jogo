class_name GameHUD
extends CanvasLayer

signal resume_requested
signal restart_requested
signal menu_requested
signal continue_survival_requested

var hp_bar: ProgressBar
var stam_bar: ProgressBar
var san_bar: ProgressBar
var bat_label: Label

var time_label: Label
var act_label: Label
var checklist_label: Label
var toast_label: Label
var toast_timer: float = 0.0

var slot_panels: Array[PanelContainer] = []
var slot_counts: Array[Label] = []

var modal_panel: PanelContainer
var modal_title: Label
var modal_sub: Label
var modal_body: Label
var modal_quote: Label
var modal_btn: Button
var modal_btn2: Button

var journal_panel: PanelContainer
var journal_text: RichTextLabel
var minimap_ctrl: Control

var world_ref: Node = null

func _ready() -> void:
	layer = 10
	_build_hud()
	_build_modals()
	GameState.stats_changed.connect(_refresh)
	GameState.toast_message.connect(_show_toast)
	GameState.story_card.connect(_show_story_card)
	GameState.game_over_triggered.connect(_show_game_over)
	GameState.victory_triggered.connect(_show_victory)
	_refresh()

func _process(delta: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_label.visible = false
	if journal_panel.visible and minimap_ctrl != null:
		minimap_ctrl.queue_redraw()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("journal") and not modal_panel.visible:
		journal_panel.visible = not journal_panel.visible
		GameState.is_paused = journal_panel.visible
		if journal_panel.visible:
			_refresh_journal()
	elif event.is_action_pressed("pause_game"):
		if journal_panel.visible:
			journal_panel.visible = false
			GameState.is_paused = false
		elif not modal_panel.visible:
			_show_pause_menu()

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- Superior Esquerdo: Status de Neville ---
	var left_box := _make_panel(Vector2(8, 8), Vector2(158, 66))
	root.add_child(left_box)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 2)
	left_box.add_child(lv)

	hp_bar = _add_bar(lv, "SAÚDE", Color(0.82, 0.18, 0.18))
	stam_bar = _add_bar(lv, "VIGOR", Color(0.25, 0.72, 0.35))
	san_bar = _add_bar(lv, "SANIDADE", Color(0.32, 0.56, 0.88))

	bat_label = Label.new()
	bat_label.add_theme_font_size_override("font_size", 8)
	bat_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.55))
	lv.add_child(bat_label)

	# --- Superior Centro: Relógio & Ato ---
	var top_c := _make_panel(Vector2(215, 8), Vector2(210, 36))
	root.add_child(top_c)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 1)
	top_c.add_child(tv)

	time_label = Label.new()
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_font_size_override("font_size", 11)
	time_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.72))
	tv.add_child(time_label)

	act_label = Label.new()
	act_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	act_label.add_theme_font_size_override("font_size", 8)
	act_label.add_theme_color_override("font_color", Color(0.8, 0.82, 0.86))
	tv.add_child(act_label)

	# --- Superior Direito: Lista do Dia de Neville ---
	var right_box := _make_panel(Vector2(452, 8), Vector2(180, 74))
	root.add_child(right_box)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 2)
	right_box.add_child(rv)

	var rtitle := Label.new()
	rtitle.text = "LISTA DO DIA (E = Interagir | Tab = Mapa)"
	rtitle.add_theme_font_size_override("font_size", 7)
	rtitle.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42))
	rv.add_child(rtitle)

	checklist_label = Label.new()
	checklist_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	checklist_label.add_theme_font_size_override("font_size", 7)
	checklist_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.88))
	rv.add_child(checklist_label)

	# --- Toast / Citação no Rodapé Superior ---
	toast_label = Label.new()
	toast_label.position = Vector2(90, 290)
	toast_label.custom_minimum_size = Vector2(460, 22)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	toast_label.add_theme_font_size_override("font_size", 9)
	toast_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.98))
	toast_label.add_theme_constant_override("outline_size", 3)
	toast_label.visible = false
	root.add_child(toast_label)

	# --- Hotbar Inferior (Slots 1-4 + Materiais) ---
	var bot := _make_panel(Vector2(115, 318), Vector2(410, 35))
	root.add_child(bot)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	bot.add_child(hb)

	var slot_defs := [
		{"key": "1", "name": "Estaca", "icon": 0},
		{"key": "2", "name": "Pistola", "icon": 15},
		{"key": "3", "name": "Comida", "icon": 4},
		{"key": "4", "name": "Uísque", "icon": 6},
	]
	for i in range(4):
		var sp := PanelContainer.new()
		sp.custom_minimum_size = Vector2(68, 25)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.12, 0.12, 0.15, 0.9)
		st.border_color = Color(0.45, 0.45, 0.5)
		st.set_border_width_all(1)
		st.set_corner_radius_all(3)
		sp.add_theme_stylebox_override("panel", st)
		hb.add_child(sp)
		slot_panels.append(sp)

		var shb := HBoxContainer.new()
		shb.add_theme_constant_override("separation", 4)
		sp.add_child(shb)

		var tex := TextureRect.new()
		tex.custom_minimum_size = Vector2(16, 16)
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture = SpriteHelper.item_icon(slot_defs[i].icon)
		shb.add_child(tex)

		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 8)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.94, 0.9))
		shb.add_child(lbl)
		slot_counts.append(lbl)

	# Materiais extras no fim da hotbar
	var mat_lbl := Label.new()
	mat_lbl.name = "MatLabel"
	mat_lbl.add_theme_font_size_override("font_size", 8)
	mat_lbl.add_theme_color_override("font_color", Color(0.82, 0.88, 0.78))
	hb.add_child(mat_lbl)
	slot_counts.append(mat_lbl)

func _make_panel(pos: Vector2, sz: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.custom_minimum_size = sz
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.06, 0.08, 0.82)
	st.border_color = Color(0.38, 0.34, 0.30, 0.9)
	st.set_border_width_all(1)
	st.set_corner_radius_all(3)
	st.content_margin_left = 6
	st.content_margin_right = 6
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", st)
	return p

func _add_bar(parent: Control, title: String, col: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = title
	lbl.custom_minimum_size = Vector2(46, 10)
	lbl.add_theme_font_size_override("font_size", 7)
	lbl.add_theme_color_override("font_color", Color(0.88, 0.88, 0.88))
	row.add_child(lbl)

	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(92, 9)
	bar.max_value = 100.0
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.14, 0.14, 0.16)
	var fg := StyleBoxFlat.new()
	fg.bg_color = col
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	row.add_child(bar)
	return bar

func _build_modals() -> void:
	# Modal de História / Pausa / Fim de Jogo
	modal_panel = _make_panel(Vector2(110, 48), Vector2(420, 260))
	modal_panel.visible = false
	add_child(modal_panel)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 8)
	modal_panel.add_child(mv)

	modal_title = Label.new()
	modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modal_title.add_theme_font_size_override("font_size", 14)
	modal_title.add_theme_color_override("font_color", Color(0.95, 0.3, 0.25))
	mv.add_child(modal_title)

	modal_sub = Label.new()
	modal_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modal_sub.add_theme_font_size_override("font_size", 9)
	modal_sub.add_theme_color_override("font_color", Color(0.92, 0.82, 0.55))
	mv.add_child(modal_sub)

	modal_body = Label.new()
	modal_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	modal_body.custom_minimum_size = Vector2(390, 95)
	modal_body.add_theme_font_size_override("font_size", 9)
	modal_body.add_theme_color_override("font_color", Color(0.92, 0.92, 0.9))
	mv.add_child(modal_body)

	modal_quote = Label.new()
	modal_quote.autowrap_mode = TextServer.AUTOWRAP_WORD
	modal_quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modal_quote.add_theme_font_size_override("font_size", 9)
	modal_quote.add_theme_color_override("font_color", Color(0.85, 0.72, 0.45))
	mv.add_child(modal_quote)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	mv.add_child(btn_row)

	modal_btn = Button.new()
	modal_btn.text = "Continuar"
	modal_btn.add_theme_font_size_override("font_size", 10)
	btn_row.add_child(modal_btn)

	modal_btn2 = Button.new()
	modal_btn2.text = "Menu Principal"
	modal_btn2.add_theme_font_size_override("font_size", 10)
	modal_btn2.visible = false
	btn_row.add_child(modal_btn2)

	# Diário de Campo e Mapa (Tab / M)
	journal_panel = _make_panel(Vector2(60, 36), Vector2(520, 286))
	journal_panel.visible = false
	add_child(journal_panel)

	var jv := VBoxContainer.new()
	jv.add_theme_constant_override("separation", 6)
	journal_panel.add_child(jv)

	var jhead := Label.new()
	jhead.text = "DIÁRIO CIENTÍFICO DE ROBERT NEVILLE & MAPA DA CIMARRON STREET  [Tab / M para fechar]"
	jhead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	jhead.add_theme_font_size_override("font_size", 9)
	jhead.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42))
	jv.add_child(jhead)

	var jh := HBoxContainer.new()
	jh.add_theme_constant_override("separation", 10)
	jv.add_child(jh)

	journal_text = RichTextLabel.new()
	journal_text.custom_minimum_size = Vector2(265, 240)
	journal_text.bbcode_enabled = true
	journal_text.add_theme_font_size_override("normal_font_size", 8)
	jh.add_child(journal_text)

	minimap_ctrl = Control.new()
	minimap_ctrl.custom_minimum_size = Vector2(225, 240)
	minimap_ctrl.draw.connect(_draw_minimap)
	jh.add_child(minimap_ctrl)

func _draw_minimap() -> void:
	if minimap_ctrl == null:
		return
	var r := Rect2(Vector2.ZERO, Vector2(220, 160))
	minimap_ctrl.draw_rect(r, Color(0.11, 0.14, 0.10))
	minimap_ctrl.draw_rect(r, Color(0.5, 0.45, 0.38), false, 1.5)
	var sx := 220.0 / 70.0
	var sy := 160.0 / 48.0
	# Ruas
	minimap_ctrl.draw_rect(Rect2(0, 23 * sy, 220, 4 * sy), Color(0.24, 0.24, 0.26))
	minimap_ctrl.draw_rect(Rect2(34 * sx, 0, 4 * sx, 160), Color(0.24, 0.24, 0.26))
	# Locais
	minimap_ctrl.draw_rect(Rect2(12 * sx, 10 * sy, 16 * sx, 11 * sy), Color(0.32, 0.45, 0.68)) # Casa Neville
	minimap_ctrl.draw_rect(Rect2(4 * sx, 4 * sy, 5 * sx, 5 * sy), Color(0.88, 0.36, 0.12))   # Vala de Fogo
	minimap_ctrl.draw_rect(Rect2(41 * sx, 11 * sy, 10 * sx, 10 * sy), Color(0.55, 0.26, 0.24)) # Cortman
	minimap_ctrl.draw_rect(Rect2(42 * sx, 29 * sy, 19 * sx, 12 * sy), Color(0.52, 0.50, 0.44)) # Sears/Mercado
	minimap_ctrl.draw_rect(Rect2(54 * sx, 4 * sy, 12 * sx, 14 * sy), Color(0.65, 0.65, 0.62))  # Cemitério/Cripta
	minimap_ctrl.draw_rect(Rect2(4 * sx, 29 * sy, 23 * sx, 14 * sy), Color(0.18, 0.32, 0.16))  # Bosque

	if world_ref != null and is_instance_valid(world_ref.player):
		var pt: Vector2 = world_ref.player.global_position / 16.0
		minimap_ctrl.draw_circle(Vector2(pt.x * sx, pt.y * sy), 3.2, Color(1.0, 0.95, 0.3))

	# Legenda abaixo do minimapa
	var leg := [
		["AZUL: Casa de Neville (Cimarron St.)", Color(0.5, 0.72, 1.0)],
		["LARANJA: Vala de Fogo (Noroeste)", Color(1.0, 0.55, 0.25)],
		["VERMELHO: Casa de Ben Cortman", Color(0.95, 0.45, 0.45)],
		["CINZA: Mercado / Sears (Suprimentos)", Color(0.82, 0.82, 0.78)],
		["BRANCO: Cemitério & Cripta de Virgínia", Color(0.95, 0.95, 0.95)],
		["VERDE: Terreno Arborizado (Bosque)", Color(0.52, 0.88, 0.48)],
	]
	var y := 172.0
	var font := ThemeDB.fallback_font
	for item in leg:
		minimap_ctrl.draw_string(font, Vector2(2, y), item[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, item[1])
		y += 12.0

func _refresh_journal() -> void:
	var txt := "[b]NOTAS DO BACILO VAMPIRIS[/b]\n"
	txt += ("• [color=#88ff88]Luz do Sol:[/color] A radiação UV destrói o bacilo instantaneamente.\n" if GameState.disc_sun else "• [color=#888888]Luz do Sol:[/color] ??? (Investigue a Cripta a Leste)\n")
	txt += ("• [color=#88ff88]Sistema Linfático:[/color] Mortos não respiram; esporos viajam na poeira.\n" if GameState.disc_lymph else "• [color=#888888]Sistema Linfático:[/color] ??? (Analise sangue no Lab)\n")
	txt += ("• [color=#88ff88]Bacilo Vampiris:[/color] Anaeróbio! A estaca deixa entrar ar e pulveriza o corpo.\n" if GameState.disc_vampiris else "• [color=#888888]Por que a Estaca?:[/color] ??? (2ª análise no Microscópio)\n")
	txt += ("• [color=#88ff88]Alho:[/color] Alergia olfativa severa afasta infectados.\n" if GameState.disc_garlic else "• [color=#888888]Alho:[/color] Pendure colares nas janelas para testar.\n")
	txt += ("• [color=#88ff88]Balas:[/color] O bacilo sela ferimentos com cola orgânica nos mortos-vivos.\n" if GameState.disc_lymph else "")
	txt += ("• [color=#ffaa66]Mutação (1978):[/color] Bactérias mutantes permitem vida sob controle de pílulas.\n" if GameState.disc_mutation else "")
	txt += "\n[b]ESTATÍSTICAS[/b]\n"
	txt += "• Vampiros cravados: %d | Sol: %d\n" % [GameState.vampires_staked, GameState.sun_kills]
	txt += "• Gerador: %d%% | Tábuas intactas: %d/6\n" % [int(GameState.generator_fuel), _count_safe_openings()]
	journal_text.text = txt

func _count_safe_openings() -> int:
	var c := 0
	for b in GameState.opening_boards:
		if b > 0:
			c += 1
	return c

func _refresh() -> void:
	hp_bar.value = GameState.hp
	stam_bar.value = GameState.stamina
	san_bar.value = GameState.sanity
	bat_label.text = "Lanterna [F]: %s (%d%%) | Gerador: %d%%" % [
		"ON" if GameState.flashlight_on else "OFF",
		int(GameState.battery),
		int(GameState.generator_fuel)
	]

	var sky := "NOITE" if GameState.is_night() else ("NUBLADO!" if GameState.is_cloudy else "DIA")
	time_label.text = "DIA %d — %s  [%s]" % [GameState.day, GameState.get_time_string(), sky]
	time_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4) if GameState.is_night() or GameState.is_dusk() else Color(1.0, 0.93, 0.72))
	act_label.text = GameState.get_act_label()
	checklist_label.text = "\n".join(GameState.get_daily_checklist())

	var labels := [
		"[1] Est:%d" % GameState.stakes,
		"[2] Mun:%d" % GameState.ammo,
		"[3] Com:%d" % GameState.food,
		"[4] Uís:%d" % GameState.whiskey,
	]
	for i in range(4):
		slot_counts[i].text = labels[i]
		var st: StyleBoxFlat = slot_panels[i].get_theme_stylebox("panel")
		st.border_color = Color(1.0, 0.85, 0.35) if GameState.active_slot == i + 1 else Color(0.4, 0.4, 0.45)

	slot_counts[4].text = "Mad:%d  Alho:%d  Gas:%d  Sang:%d" % [GameState.wood, GameState.garlic, GameState.fuel, GameState.blood_samples]

func _show_toast(text: String, color: Color) -> void:
	toast_label.text = text
	toast_label.add_theme_color_override("font_color", color)
	toast_label.visible = true
	toast_timer = 4.2

func _clear_modal_connections() -> void:
	for c in modal_btn.pressed.get_connections():
		modal_btn.pressed.disconnect(c.callable)
	for c in modal_btn2.pressed.get_connections():
		modal_btn2.pressed.disconnect(c.callable)

func _show_story_card(title: String, subtitle: String, body: String, quote: String) -> void:
	_clear_modal_connections()
	GameState.is_modal_open = true
	modal_title.text = title
	modal_title.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42))
	modal_sub.text = subtitle
	modal_body.text = body
	modal_quote.text = quote
	modal_btn.text = "Continuar"
	modal_btn2.visible = false
	modal_btn.pressed.connect(func():
		modal_panel.visible = false
		GameState.is_modal_open = false
	)
	modal_panel.visible = true

func _show_pause_menu() -> void:
	_clear_modal_connections()
	GameState.is_modal_open = true
	modal_title.text = "PAUSADO"
	modal_sub.text = GameState.get_act_label()
	modal_body.text = "Controles:\nWASD / Setas: Mover | Shift: Correr | C / Ctrl: Esgueirar | Espaço: Esquiva\nMouse / J: Estaca | Botão Dir. / K: Pistola | E: Interagir | F: Lanterna | Tab: Mapa"
	modal_quote.text = "\"Um homem pode se acostumar a tudo, se não tiver outro jeito.\""
	modal_btn.text = "Voltar ao Jogo"
	modal_btn2.text = "Menu Principal"
	modal_btn2.visible = true
	modal_btn.pressed.connect(func():
		modal_panel.visible = false
		GameState.is_modal_open = false
		resume_requested.emit()
	)
	modal_btn2.pressed.connect(func():
		modal_panel.visible = false
		GameState.is_modal_open = false
		menu_requested.emit()
	)
	modal_panel.visible = true

func _show_game_over(reason: String) -> void:
	_clear_modal_connections()
	GameState.is_modal_open = true
	modal_title.text = "VOCÊ CAIU NA NOITE"
	modal_title.add_theme_color_override("font_color", Color(0.92, 0.22, 0.22))
	modal_sub.text = "Dia %d — %s" % [GameState.day, GameState.get_time_string()]
	modal_body.text = reason + "\n\nVampiros eliminados: %d (Sol: %d)" % [GameState.vampires_staked + GameState.sun_kills, GameState.sun_kills]
	modal_quote.text = "\"E antes que a ciência capturasse a lenda, a lenda engoliu a ciência e todo o resto.\""
	modal_btn.text = "Tentar Novamente"
	modal_btn2.text = "Menu Principal"
	modal_btn2.visible = true
	modal_btn.pressed.connect(func():
		modal_panel.visible = false
		GameState.is_modal_open = false
		restart_requested.emit()
	)
	modal_btn2.pressed.connect(func():
		modal_panel.visible = false
		GameState.is_modal_open = false
		menu_requested.emit()
	)
	modal_panel.visible = true

func _show_victory() -> void:
	_clear_modal_connections()
	GameState.is_modal_open = true
	modal_title.text = "EU SOU A LENDA"
	modal_title.add_theme_color_override("font_color", Color(0.95, 0.32, 0.25))
	modal_sub.text = "JANEIRO DE 1979 — A CELA E A NOVA HUMANIDADE"
	modal_body.text = "Baleado diante da própria casa, Robert Neville acorda numa cela com janela gradeada. Ruth, agora oficial da nova sociedade de infectados vivos, entrega-lhe as pílulas.\nAo olhar pela grade, Neville vê a multidão pálida olhá-lo com terror — o mesmo terror que ele inspirava nos vampiros. Para o novo mundo, ele é o monstro mítico que atacava durante o dia.\n\nVampiros eliminados: %d | Dias sobrevividos: %d" % [GameState.vampires_staked + GameState.sun_kills, GameState.day]
	modal_quote.text = "\"Normalidade era um conceito da maioria, o padrão de muitos, não de um homem apenas. Eu sou a lenda.\""
	modal_btn.text = "Modo Sobrevivência Livre"
	modal_btn2.text = "Menu Principal"
	modal_btn2.visible = true
	modal_btn.pressed.connect(func():
		modal_panel.visible = false
		GameState.is_modal_open = false
		continue_survival_requested.emit()
	)
	modal_btn2.pressed.connect(func():
		modal_panel.visible = false
		GameState.is_modal_open = false
		menu_requested.emit()
	)
	modal_panel.visible = true
