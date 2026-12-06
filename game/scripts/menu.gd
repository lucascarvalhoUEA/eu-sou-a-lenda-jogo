extends Control

var info_panel: PanelContainer
var info_title: Label
var info_text: Label

func _ready() -> void:
	_build_ui()
	if OS.get_cmdline_user_args().has("--snap-menu"):
		get_tree().create_timer(0.4).timeout.connect(func():
			get_viewport().get_texture().get_image().save_png("C:/Users/lucas/.gemini/antigravity/brain/14f61295-ead6-4c35-a434-ca1e9dfbde75/scratch/snap_menu.png")
			get_tree().quit()
		)

func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.texture = SpriteHelper.tex("res://assets/sprites/title_art.png")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.03, 0.02, 0.04, 0.42)
	add_child(shade)

	var title := Label.new()
	title.text = "EU SOU A LENDA"
	title.position = Vector2(40, 28)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.95, 0.22, 0.18))
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	title.add_theme_constant_override("outline_size", 5)
	add_child(title)

	var sub := Label.new()
	sub.text = "Obra original de Richard Matheson (1954)  |  Game Design: Lucas Carvalho"
	sub.position = Vector2(42, 72)
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", Color(0.95, 0.88, 0.72))
	sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	sub.add_theme_constant_override("outline_size", 3)
	add_child(sub)

	var quote := Label.new()
	quote.text = "\"— Sai de casa, Neville!\""
	quote.position = Vector2(42, 92)
	quote.add_theme_font_size_override("font_size", 10)
	quote.add_theme_color_override("font_color", Color(0.88, 0.65, 0.55))
	quote.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	quote.add_theme_constant_override("outline_size", 2)
	add_child(quote)

	var menu_box := VBoxContainer.new()
	menu_box.position = Vector2(42, 134)
	menu_box.custom_minimum_size = Vector2(215, 190)
	menu_box.add_theme_constant_override("separation", 7)
	add_child(menu_box)

	_add_btn(menu_box, "Campanha (4 Atos do Livro)", func():
		GameState.reset_game("campaign")
		get_tree().change_scene_to_file("res://scenes/main.tscn")
	)
	_add_btn(menu_box, "Modo Sobrevivência Livre", func():
		GameState.reset_game("survival")
		get_tree().change_scene_to_file("res://scenes/main.tscn")
	)
	_add_btn(menu_box, "Controles & Movimentação", _show_controls)
	_add_btn(menu_box, "Sobre o Livro & Mecânicas", _show_about)
	_add_btn(menu_box, "Sair", func(): get_tree().quit())

	# Painel de informação modal
	info_panel = PanelContainer.new()
	info_panel.position = Vector2(275, 118)
	info_panel.custom_minimum_size = Vector2(335, 212)
	info_panel.visible = false
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.06, 0.08, 0.92)
	st.border_color = Color(0.85, 0.25, 0.22)
	st.set_border_width_all(1)
	st.set_corner_radius_all(4)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	info_panel.add_theme_stylebox_override("panel", st)
	add_child(info_panel)

	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 6)
	info_panel.add_child(iv)

	info_title = Label.new()
	info_title.add_theme_font_size_override("font_size", 12)
	info_title.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42))
	iv.add_child(info_title)

	info_text = Label.new()
	info_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	info_text.custom_minimum_size = Vector2(310, 145)
	info_text.add_theme_font_size_override("font_size", 8)
	info_text.add_theme_color_override("font_color", Color(0.92, 0.92, 0.9))
	iv.add_child(info_text)

	var close := Button.new()
	close.text = "Fechar"
	close.add_theme_font_size_override("font_size", 9)
	close.pressed.connect(func(): info_panel.visible = false)
	iv.add_child(close)

func _add_btn(parent: Control, label_txt: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label_txt
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 10)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.11, 0.10, 0.13, 0.88)
	st.border_color = Color(0.55, 0.24, 0.22)
	st.set_border_width_all(1)
	st.set_corner_radius_all(3)
	st.content_margin_left = 10
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	b.add_theme_stylebox_override("normal", st)
	var sth := st.duplicate()
	sth.bg_color = Color(0.28, 0.10, 0.10, 0.95)
	sth.border_color = Color(0.95, 0.45, 0.35)
	b.add_theme_stylebox_override("hover", sth)
	b.pressed.connect(cb)
	parent.add_child(b)

func _show_controls() -> void:
	info_title.text = "CONTROLES & MOVIMENTAÇÃO"
	info_text.text = "MOVIMENTAÇÃO (Teclado / Joystick):\n• Andar (8 direções): WASD ou Setas / Analógico Esq.\n• Correr (Sprint): Shift / Botão B (gasta Vigor)\n• Esgueirar (Furtivo): C ou Ctrl / LB (não acorda vampiros!)\n• Esquiva (Dash): Espaço / Botão A (desvio rápido)\n\nAÇÕES:\n• Mirar / Lanterna: Mouse ou Analógico Dir. | F: Ligar/Desligar\n• 1-4: Estaca / Pistola / Comida / Uísque\n• Clique Esq. / J: Usar item ou Cravar Estaca\n• Clique Dir. / K: Atirar com Pistola\n• E / Botão X: Interagir (tábuas, alho, bancada, microscópio, vitrola, dormir)\n• Tab / M: Diário Científico e Mapa da Cimarron Street"
	info_panel.visible = true

func _show_about() -> void:
	info_title.text = "SOBRE A ADAPTAÇÃO LITERÁRIA"
	info_text.text = "Inspirado fielmente no clássico de Richard Matheson (1954):\n\n• DIA vs. NOITE: De dia, vasculhe a casa de Ben Cortman, o Mercado/Sears e a Cripta de Virgínia enquanto os vampiros dormem. Volte antes das 18:00!\n• FORTIFICAÇÃO: Pregue tábuas e pendure colares de alho nas janelas, e mantenha o gerador abastecido.\n• CIÊNCIA REAL: Analise amostras de sangue no microscópio para isolar o bacilo anaeróbio Vampiris — descobrindo por que a estaca funciona e por que balas apenas atordoam mortos-vivos!\n• 4 ATOS: Da solidão na Cimarron Street ao Cachorro, Ruth e a Nova Sociedade."
	info_panel.visible = true
