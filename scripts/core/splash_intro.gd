extends CanvasLayer

# ==========================================================
# U-STUDIO GAMES - Animasi Splash & Loading Screen Awal Game
# ==========================================================

var root_node: Node
var player_node: Node

func _ready():
	layer = 100
	root_node = get_parent()
	if root_node != null:
		player_node = root_node.get_node_or_null("Player")
		if "waktu_jalan" in root_node:
			root_node.waktu_jalan = false
	if player_node != null and "sedang_tidur" in player_node:
		player_node.sedang_tidur = true

	_buat_dan_jalankan_animasi()

func _buat_dan_jalankan_animasi():
	# Latar Belakang Cozy Dark Slate-Navy (sama persis dengan logo!)
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.114, 0.129, 0.184, 1.0)
	add_child(bg)

	# Wadah Logo U-STUDIO (untuk efek zoom-in mulus dari tengah)
	var logo_tex = TextureRect.new()
	logo_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	logo_tex.texture = load("res://assets/ui/logo_ustudio.png")
	logo_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_tex.modulate.a = 0.0
	bg.add_child(logo_tex)

	# Bar Loading Emas + Teks Status di Bawah Layar
	var bot_v = VBoxContainer.new()
	bot_v.anchor_left = 0.25
	bot_v.anchor_right = 0.75
	bot_v.anchor_top = 0.84
	bot_v.anchor_bottom = 0.94
	bot_v.alignment = BoxContainer.ALIGNMENT_CENTER
	bot_v.add_theme_constant_override("separation", 8)
	bot_v.modulate.a = 0.0
	bg.add_child(bot_v)

	var lbl_load = Label.new()
	lbl_load.text = "Memuat Studio Rudi..."
	lbl_load.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_load.add_theme_font_size_override("font_size", 14)
	lbl_load.add_theme_color_override("font_color", Color(0.95, 0.86, 0.58))
	bot_v.add_child(lbl_load)

	var bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 8)
	bar.max_value = 100.0
	bar.value = 0.0
	bar.show_percentage = false
	var b_bg = StyleBoxFlat.new()
	b_bg.bg_color = Color(1, 1, 1, 0.10)
	b_bg.set_corner_radius_all(4)
	var b_fl = StyleBoxFlat.new()
	b_fl.bg_color = Color(1.0, 0.78, 0.18, 1.0)
	b_fl.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", b_bg)
	bar.add_theme_stylebox_override("fill", b_fl)
	bot_v.add_child(bar)

	# Tunggu 1 frame agar ukuran viewport siap untuk pivot zoom
	await get_tree().process_frame
	logo_tex.pivot_offset = logo_tex.size * 0.5
	logo_tex.scale = Vector2(0.90, 0.90)

	# Efek suara lembut saat logo muncul
	var sfx = AudioStreamPlayer.new()
	var st = load("res://assets/audio/sfx_notif.wav")
	if st != null:
		sfx.stream = st
		sfx.volume_db = -6.0
		add_child(sfx)
		sfx.play()

	# 1. Animasi Logo Masuk (Fade-in + Zoom-in elegan)
	var tw_in = create_tween().set_parallel(true)
	tw_in.tween_property(logo_tex, "modulate:a", 1.0, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw_in.tween_property(logo_tex, "scale", Vector2(1.0, 1.0), 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw_in.tween_property(bot_v, "modulate:a", 1.0, 0.6).set_delay(0.35)

	# 2. Loading 2 Tahap Nyata (Tahap 1: Kamar Rudi -> Tahap 2: Pre-warm Komplek Luar & Shader)
	lbl_load.text = "Tahap 1/2: Memuat Studio & Kamar Rudi..."
	var tw_bar1 = create_tween()
	tw_bar1.tween_property(bar, "value", 45.0, 0.55).set_trans(Tween.TRANS_SINE)
	await tw_bar1.finished

	lbl_load.text = "Tahap 2/2: Menyiapkan Komplek Luar & Warga..."
	await get_tree().process_frame
	var al = root_node.get_node_or_null("AreaLuar") if root_node != null else null
	if al != null and al.has_method("prewarm_komplek"):
		await al.prewarm_komplek()

	var tw_bar2 = create_tween()
	tw_bar2.tween_property(bar, "value", 85.0, 0.35).set_trans(Tween.TRANS_SINE)
	tw_bar2.tween_callback(func(): lbl_load.text = "Menghubungkan Live Chat Penonton...")
	tw_bar2.tween_property(bar, "value", 100.0, 0.35).set_trans(Tween.TRANS_CUBIC)
	tw_bar2.tween_callback(func(): lbl_load.text = "Siap Dimainkan!")
	await tw_bar2.finished

	await get_tree().create_timer(0.35).timeout

	# 3. Fade-out mulus masuk ke Main Menu!
	var main_menu = root_node.get_node_or_null("MainMenu") if root_node != null else null
	if main_menu != null and main_menu.has_method("buka_menu"):
		main_menu.buka_menu(false)

	var tw_out = create_tween().set_parallel(true)
	tw_out.tween_property(bg, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE)
	tw_out.tween_property(logo_tex, "scale", Vector2(1.05, 1.05), 0.65).set_trans(Tween.TRANS_SINE)
	await tw_out.finished

	if main_menu == null:
		if root_node != null and "waktu_jalan" in root_node:
			root_node.waktu_jalan = true
		if player_node != null and "sedang_tidur" in player_node:
			player_node.sedang_tidur = false
	queue_free()
