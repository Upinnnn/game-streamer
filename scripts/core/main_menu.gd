extends CanvasLayer

# ==========================================================
# MAIN MENU & PAUSE MENU - RUDI STREAMER LIFE (U-STUDIO)
# Lanjutkan | Permainan Baru | Load Game (3 Slot) |
# Pengaturan | Panduan & Kontrol | Tentang | Keluar
# ==========================================================

const SETTINGS_PATH = "user://settings_rudi.json"

var root_node: Node
var player_node: Node
var menu_terbuka = false
var mode_pause = false

# Pengaturan yang tersimpan
var vol_master: float = 0.85
var is_fullscreen: bool = false
var show_joystick: bool = true
var grafik_level: int = 0 if OS.has_feature("android") else 1   # 0=Rendah, 1=Sedang, 2=Tinggi
var target_fps: int = 60    # 30, 60, 120, 0 (Unlimited)
var tampil_fps: bool = false
var joy_pos_x: float = -1.0
var joy_pos_y: float = -1.0
var joy_scale: float = 1.0

# Elemen UI
var overlay_bg: ColorRect
var main_hbox: HBoxContainer
var btn_lanjut: Button
var lbl_lanjut_sub: Label
var right_panel: PanelContainer
var right_title: Label
var right_box: VBoxContainer
var sfx: AudioStreamPlayer
var fps_layer: CanvasLayer
var lbl_fps: Label

func _ready():
	layer = 50
	root_node = get_parent()
	if root_node != null:
		player_node = root_node.get_node_or_null("Player")
	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -6.0
	add_child(sfx)

	_muat_pengaturan()
	_buat_ui()
	_buat_fps_counter()
	visible = false

func _buat_fps_counter():
	fps_layer = CanvasLayer.new()
	fps_layer.layer = 95
	add_child(fps_layer)

	var p = PanelContainer.new()
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = 0.0
	p.anchor_bottom = 0.0
	p.offset_left = -42
	p.offset_right = 42
	p.offset_top = 10
	p.offset_bottom = 36
	p.add_theme_stylebox_override("panel", _st(Color(0.05, 0.06, 0.10, 0.82), Color(0.32, 0.92, 0.62, 0.75), 8, 1, 8, 2))
	fps_layer.add_child(p)

	lbl_fps = Label.new()
	lbl_fps.text = "60 FPS"
	lbl_fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_fps.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_fps.add_theme_font_size_override("font_size", 12)
	lbl_fps.add_theme_color_override("font_color", Color(0.45, 1.0, 0.68))
	p.add_child(lbl_fps)
	fps_layer.visible = tampil_fps

func _process(_delta):
	if fps_layer != null and fps_layer.visible and lbl_fps != null:
		lbl_fps.text = str(Engine.get_frames_per_second()) + " FPS"

func _play_click():
	var st = load("res://assets/audio/sfx_notif.wav")
	if st != null:
		sfx.stream = st
		sfx.play()

func _st(bg: Color, _border: Color = Color(0.08, 0.08, 0.10, 1.0), rad: int = 12, bw: int = 3, ph: int = 14, pv: int = 10) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color(0.08, 0.08, 0.10, 1.0)
	s.set_border_width_all(max(bw, 2))
	s.set_corner_radius_all(rad)
	s.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	s.shadow_size = 1
	s.shadow_offset = Vector2(4, 4)
	s.content_margin_left = ph
	s.content_margin_right = ph
	s.content_margin_top = pv
	s.content_margin_bottom = pv
	return s

func _buat_tombol_menu(parent: Control, path_ikon: String, judul: String, sub: String, accent: Color, aksi: Callable) -> Array:
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(0, 56 if sub != "" else 48)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var bg_col = accent.lightened(0.25)
	var sn = _st(bg_col, Color(0.08, 0.08, 0.10, 1.0), 12, 3, 12, 8)
	var sh = _st(bg_col.lightened(0.12), Color(0.08, 0.08, 0.10, 1.0), 12, 3, 12, 8)
	btn.add_theme_stylebox_override("normal", sn)
	btn.add_theme_stylebox_override("hover", sh)
	btn.add_theme_stylebox_override("pressed", sh)
	btn.add_theme_stylebox_override("disabled", _st(Color(0.82, 0.84, 0.88, 0.7), Color(0.08, 0.08, 0.10, 0.6), 12, 2, 12, 8))
	btn.pressed.connect(func():
		_play_click()
		aksi.call()
	)
	parent.add_child(btn)

	var h = HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.add_theme_constant_override("separation", 12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pad = MarginContainer.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 14)
	pad.add_theme_constant_override("margin_right", 12)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)
	pad.add_child(h)

	var ico = TextureRect.new()
	ico.texture = load(path_ikon)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.custom_minimum_size = Vector2(32, 32)
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ico)

	var tv = VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 1)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(tv)

	var l1 = Label.new()
	l1.text = judul
	l1.add_theme_font_size_override("font_size", 15)
	l1.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(l1)

	var l2: Label = null
	if sub != "":
		l2 = Label.new()
		l2.text = sub
		l2.add_theme_font_size_override("font_size", 11)
		l2.add_theme_color_override("font_color", Color(0.18, 0.20, 0.26))
		l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(l2)

	return [btn, l1, l2]

func _buat_ui():
	# Latar kaca gelap semi-transparan (kamar 3D Rudi tetap kelihatan hidup di belakang!)
	overlay_bg = ColorRect.new()
	overlay_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_bg.color = Color(0.04, 0.05, 0.09, 0.62)
	add_child(overlay_bg)

	var root_pad = MarginContainer.new()
	root_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_pad.add_theme_constant_override("margin_left", 36)
	root_pad.add_theme_constant_override("margin_right", 36)
	root_pad.add_theme_constant_override("margin_top", 28)
	root_pad.add_theme_constant_override("margin_bottom", 28)
	overlay_bg.add_child(root_pad)

	main_hbox = HBoxContainer.new()
	main_hbox.add_theme_constant_override("separation", 28)
	root_pad.add_child(main_hbox)

	# ==========================================================
	# KOLOM KIRI: Judul Game + Daftar Tombol Menu Ber-Ikon
	# ==========================================================
	var left_card = PanelContainer.new()
	left_card.custom_minimum_size = Vector2(345, 0)
	var ls = _st(Color(1.0, 0.992, 0.949, 1.0), Color(0.08, 0.08, 0.10, 1.0), 18, 3, 20, 18)
	left_card.add_theme_stylebox_override("panel", ls)
	main_hbox.add_child(left_card)

	var lv = VBoxContainer.new()
	lv.add_theme_constant_override("separation", 9)
	left_card.add_child(lv)

	# Header Judul Game + Badge U-STUDIO
	var head_h = HBoxContainer.new()
	head_h.add_theme_constant_override("separation", 10)
	lv.add_child(head_h)

	var badge_u = PanelContainer.new()
	badge_u.custom_minimum_size = Vector2(48, 48)
	badge_u.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge_u.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	badge_u.add_theme_stylebox_override("panel", _st(Color(0.10, 0.12, 0.18, 1.0), Color(1.0, 0.82, 0.28, 0.90), 12, 2, 0, 0))
	head_h.add_child(badge_u)
	var logo_app = TextureRect.new()
	logo_app.texture = load("res://assets/ui/app_icon_512.png")
	logo_app.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_app.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	logo_app.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	logo_app.size_flags_vertical = Control.SIZE_EXPAND_FILL
	badge_u.add_child(logo_app)

	var title_v = VBoxContainer.new()
	title_v.add_theme_constant_override("separation", 0)
	head_h.add_child(title_v)

	var l_game = Label.new()
	l_game.text = "BECOME A STREAMER"
	l_game.add_theme_font_size_override("font_size", 20)
	l_game.add_theme_color_override("font_color", Color(1.0, 0.85, 0.24))
	l_game.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.10))
	l_game.add_theme_constant_override("outline_size", 5)
	title_v.add_child(l_game)

	var l_dev = Label.new()
	l_dev.text = "by U-STUDIO  •  EDISI KOMIK"
	l_dev.add_theme_font_size_override("font_size", 11)
	l_dev.add_theme_color_override("font_color", Color(0.85, 0.26, 0.18))
	title_v.add_child(l_dev)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 3)
	sep.color = Color(0.08, 0.08, 0.10, 1.0)
	lv.add_child(sep)

	var sc_btn = ScrollContainer.new()
	sc_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc_btn.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lv.add_child(sc_btn)

	var btn_list = VBoxContainer.new()
	btn_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_list.add_theme_constant_override("separation", 8)
	sc_btn.add_child(btn_list)

	var r_lan = _buat_tombol_menu(btn_list, "res://assets/ui/menu/m_continue.png", "Lanjutkan", "Memuat data terakhir...", Color(0.24, 0.92, 0.56), _aksi_lanjutkan)
	btn_lanjut = r_lan[0]
	lbl_lanjut_sub = r_lan[2]

	_buat_tombol_menu(btn_list, "res://assets/ui/menu/m_newgame.png", "Permainan Baru", "Mulai karir streamer dari awal", Color(1.0, 0.80, 0.22), _tampil_konfirmasi_baru)
	_buat_tombol_menu(btn_list, "res://assets/ui/menu/m_load.png", "Load Game", "Kelola 3 Slot Simpan", Color(0.28, 0.76, 1.0), _tampil_load_game)
	_buat_tombol_menu(btn_list, "res://assets/ui/menu/m_settings.png", "Pengaturan", "Grafik, FPS, Volume & Kontrol", Color(0.68, 0.42, 1.0), _tampil_pengaturan)
	_buat_tombol_menu(btn_list, "res://assets/ui/menu/m_guide.png", "Panduan & Kontrol", "Cara main & jadwal streamer", Color(0.22, 0.86, 0.92), _tampil_panduan)
	_buat_tombol_menu(btn_list, "res://assets/ui/menu/m_credits.png", "Tentang U-STUDIO", "Profil studio & versi game", Color(1.0, 0.56, 0.28), _tampil_tentang)
	if not OS.has_feature("web"):
		_buat_tombol_menu(btn_list, "res://assets/ui/menu/m_exit.png", "Keluar Game", "", Color(0.95, 0.28, 0.38), _aksi_keluar)

	# ==========================================================
	# KOLOM KANAN: Panel Konten (Load Slot / Settings / Panduan)
	# ==========================================================
	var right_wrap = Control.new()
	right_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_hbox.add_child(right_wrap)

	right_panel = PanelContainer.new()
	right_panel.anchor_left = 0.0
	right_panel.anchor_right = 1.0
	right_panel.anchor_top = 0.06
	right_panel.anchor_bottom = 0.94
	right_panel.visible = false
	var rs = _st(Color(0.06, 0.07, 0.12, 0.93), Color(0.35, 0.82, 1.0, 0.35), 18, 2, 22, 18)
	rs.shadow_color = Color(0, 0, 0, 0.6)
	rs.shadow_size = 20
	right_panel.add_theme_stylebox_override("panel", rs)
	right_wrap.add_child(right_panel)

	var rv = VBoxContainer.new()
	rv.add_theme_constant_override("separation", 12)
	right_panel.add_child(rv)

	var rhead = HBoxContainer.new()
	rv.add_child(rhead)

	right_title = Label.new()
	right_title.text = "Panel"
	right_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_title.add_theme_font_size_override("font_size", 20)
	right_title.add_theme_color_override("font_color", Color(1, 1, 1))
	rhead.add_child(right_title)

	var btn_rc = Button.new()
	btn_rc.text = " ✕ "
	btn_rc.add_theme_stylebox_override("normal", _st(Color(0.22, 0.12, 0.16, 0.9), Color(1, 0.35, 0.45, 0.4), 8, 1, 10, 4))
	btn_rc.add_theme_stylebox_override("hover", _st(Color(0.86, 0.18, 0.26, 1.0), Color(1, 0.45, 0.55, 1.0), 8, 1, 10, 4))
	btn_rc.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_rc.pressed.connect(func(): right_panel.visible = false)
	rhead.add_child(btn_rc)

	var rsep = ColorRect.new()
	rsep.custom_minimum_size = Vector2(0, 1)
	rsep.color = Color(1, 1, 1, 0.12)
	rv.add_child(rsep)

	var rsc = ScrollContainer.new()
	rsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(rsc)

	right_box = VBoxContainer.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.add_theme_constant_override("separation", 10)
	rsc.add_child(right_box)

func _bersihkan_kanan(judul: String):
	right_title.text = judul
	right_panel.visible = true
	for c in right_box.get_children():
		c.queue_free()

func _refresh_tombol_lanjut():
	if mode_pause:
		btn_lanjut.disabled = false
		lbl_lanjut_sub.text = "Kembali bermain sekarang"
		return
	if root_node != null and root_node.has_method("baca_ringkasan_slot"):
		var info = root_node.baca_ringkasan_slot(root_node.slot_aktif)
		if info["ada"]:
			btn_lanjut.disabled = false
			lbl_lanjut_sub.text = "Slot " + str(root_node.slot_aktif) + " • " + info["teks"]
		else:
			btn_lanjut.disabled = true
			lbl_lanjut_sub.text = "Belum ada data tersimpan"

func buka_menu(dari_pause: bool = false):
	mode_pause = dari_pause
	menu_terbuka = true
	visible = true
	right_panel.visible = false
	_refresh_tombol_lanjut()

	if root_node != null:
		if "waktu_jalan" in root_node:
			root_node.waktu_jalan = false
		if "hud_layer" in root_node and root_node.hud_layer != null:
			root_node.hud_layer.visible = false
	if player_node != null and "sedang_tidur" in player_node:
		player_node.sedang_tidur = true

func tutup_menu():
	menu_terbuka = false
	visible = false
	right_panel.visible = false
	if root_node != null:
		if "waktu_jalan" in root_node:
			root_node.waktu_jalan = true
		if "hud_layer" in root_node and root_node.hud_layer != null:
			root_node.hud_layer.visible = true
	if player_node != null and "sedang_tidur" in player_node:
		player_node.sedang_tidur = false

func _aksi_lanjutkan():
	if not mode_pause and root_node != null and root_node.has_method("muat_slot"):
		root_node.muat_slot(root_node.slot_aktif)
	tutup_menu()

func _tampil_konfirmasi_baru():
	_bersihkan_kanan("Permainan Baru")
	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _st(Color(0.12, 0.13, 0.20, 1.0), Color(1.0, 0.78, 0.25, 0.45), 12, 1, 16, 14))
	right_box.add_child(card)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var l = Label.new()
	l.text = "Mulai karir Streamer baru dari Hari 1 (Jumat, 1 Jan 2027 • 18:50 • Rp 50.000)?\n\nData di Slot " + str(root_node.slot_aktif if root_node != null else 1) + " akan dimulai ulang."
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.add_theme_font_size_override("font_size", 14)
	v.add_child(l)

	var hb = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	v.add_child(hb)

	var b_ya = Button.new()
	b_ya.text = " ✨ Mulai Permainan Baru "
	b_ya.custom_minimum_size = Vector2(0, 40)
	b_ya.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_ya.add_theme_stylebox_override("normal", _st(Color(0.18, 0.68, 0.38, 1.0), Color(0.4, 1.0, 0.65, 0.8), 10, 1, 12, 6))
	b_ya.pressed.connect(func():
		_play_click()
		if root_node != null and root_node.has_method("mulai_permainan_baru"):
			root_node.mulai_permainan_baru()
		tutup_menu()
	)
	hb.add_child(b_ya)

	var b_btl = Button.new()
	b_btl.text = " Batal "
	b_btl.custom_minimum_size = Vector2(100, 40)
	b_btl.add_theme_stylebox_override("normal", _st(Color(0.16, 0.18, 0.26, 1.0), Color(1, 1, 1, 0.15), 10, 1, 12, 6))
	b_btl.pressed.connect(func(): right_panel.visible = false)
	hb.add_child(b_btl)

func _tampil_load_game():
	_bersihkan_kanan("Load Game  •  3 Slot Simpan")
	if root_node == null or not root_node.has_method("baca_ringkasan_slot"):
		return
	for slot_id in [1, 2, 3]:
		var info = root_node.baca_ringkasan_slot(slot_id)
		var card = PanelContainer.new()
		var aktif_now = (root_node.slot_aktif == slot_id)
		var border_c = Color(0.28, 0.85, 1.0, 0.85) if aktif_now else Color(1, 1, 1, 0.12)
		card.add_theme_stylebox_override("panel", _st(Color(0.10, 0.12, 0.18, 1.0), border_c, 12, 2 if aktif_now else 1, 14, 12))
		right_box.add_child(card)

		var v = VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		card.add_child(v)

		var lt = Label.new()
		lt.text = "SLOT " + str(slot_id) + ("  (AKTIF)" if aktif_now else "")
		lt.add_theme_font_size_override("font_size", 15)
		lt.add_theme_color_override("font_color", Color(0.45, 0.90, 1.0) if aktif_now else Color(0.95, 0.96, 1.0))
		v.add_child(lt)

		var ls = Label.new()
		ls.text = info["detail"] if info["ada"] else "Slot masih kosong"
		ls.add_theme_font_size_override("font_size", 12)
		ls.add_theme_color_override("font_color", Color(0.75, 0.80, 0.90))
		v.add_child(ls)

		var bh = HBoxContainer.new()
		bh.add_theme_constant_override("separation", 8)
		v.add_child(bh)

		var sid: int = slot_id
		if info["ada"]:
			var b_muat = Button.new()
			b_muat.text = " ▶ Muat Slot "
			b_muat.custom_minimum_size = Vector2(0, 32)
			b_muat.add_theme_stylebox_override("normal", _st(Color(0.16, 0.52, 0.88, 1.0), Color(0.4, 0.8, 1.0, 0.6), 8, 1, 12, 4))
			b_muat.pressed.connect(func():
				_play_click()
				root_node.muat_slot(sid)
				tutup_menu()
			)
			bh.add_child(b_muat)

		if mode_pause:
			var b_simpan = Button.new()
			b_simpan.text = " 💾 Simpan di Sini "
			b_simpan.custom_minimum_size = Vector2(0, 32)
			b_simpan.add_theme_stylebox_override("normal", _st(Color(0.16, 0.62, 0.36, 1.0), Color(0.35, 0.95, 0.58, 0.6), 8, 1, 12, 4))
			b_simpan.pressed.connect(func():
				_play_click()
				root_node.slot_aktif = sid
				root_node.simpan_game()
				_tampil_load_game()
				_refresh_tombol_lanjut()
			)
			bh.add_child(b_simpan)

		if info["ada"]:
			var b_hps = Button.new()
			b_hps.text = " Hapus "
			b_hps.custom_minimum_size = Vector2(0, 32)
			b_hps.add_theme_stylebox_override("normal", _st(Color(0.38, 0.14, 0.18, 1.0), Color(1, 0.35, 0.45, 0.4), 8, 1, 10, 4))
			b_hps.pressed.connect(func():
				_play_click()
				root_node.hapus_slot(sid)
				_tampil_load_game()
				_refresh_tombol_lanjut()
			)
			bh.add_child(b_hps)

func _tampil_pengaturan():
	_bersihkan_kanan("Pengaturan Game")

	# 1. Volume Master
	var c1 = PanelContainer.new()
	c1.add_theme_stylebox_override("panel", _st(Color(0.10, 0.12, 0.18, 1.0), Color(1, 1, 1, 0.10), 12, 1, 14, 10))
	right_box.add_child(c1)
	var v1 = VBoxContainer.new()
	v1.add_theme_constant_override("separation", 6)
	c1.add_child(v1)
	var l_vol = Label.new()
	l_vol.text = "🔊 Volume Suara: " + str(int(vol_master * 100)) + "%"
	l_vol.add_theme_font_size_override("font_size", 13)
	v1.add_child(l_vol)
	var sl = HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = vol_master
	sl.value_changed.connect(func(val):
		vol_master = val
		l_vol.text = "🔊 Volume Suara: " + str(int(vol_master * 100)) + "%"
		_terapkan_pengaturan()
		_simpan_pengaturan()
	)
	v1.add_child(sl)

	# 2. Mode Layar (Fullscreen / Windowed)
	var b_fs = Button.new()
	b_fs.text = "🖥️ Mode Layar: " + ("FULLSCREEN" if is_fullscreen else "WINDOWED")
	b_fs.custom_minimum_size = Vector2(0, 42)
	b_fs.add_theme_stylebox_override("normal", _st(Color(0.11, 0.13, 0.20, 1.0), Color(0.68, 0.42, 1.0, 0.6), 10, 1, 14, 8))
	b_fs.pressed.connect(func():
		_play_click()
		is_fullscreen = !is_fullscreen
		b_fs.text = "🖥️ Mode Layar: " + ("FULLSCREEN" if is_fullscreen else "WINDOWED")
		_terapkan_pengaturan()
		_simpan_pengaturan()
	)
	right_box.add_child(b_fs)

	# 3. Virtual Joystick di Layar
	var b_joy = Button.new()
	b_joy.text = "🕹️ Virtual Joystick: " + ("AKTIF (Cocok untuk HP)" if show_joystick else "SEMBUNYIKAN")
	b_joy.custom_minimum_size = Vector2(0, 42)
	b_joy.add_theme_stylebox_override("normal", _st(Color(0.11, 0.13, 0.20, 1.0), Color(0.28, 0.82, 1.0, 0.6), 10, 1, 14, 8))
	b_joy.pressed.connect(func():
		_play_click()
		show_joystick = !show_joystick
		b_joy.text = "🕹️ Virtual Joystick: " + ("AKTIF (Cocok untuk HP)" if show_joystick else "SEMBUNYIKAN")
		_terapkan_pengaturan()
		_simpan_pengaturan()
	)
	right_box.add_child(b_joy)

	# 3b. Edit Posisi & Ukuran Analog
	var b_edit_joy = Button.new()
	b_edit_joy.text = "📍 Edit Posisi & Ukuran Analog"
	b_edit_joy.custom_minimum_size = Vector2(0, 42)
	b_edit_joy.add_theme_stylebox_override("normal", _st(Color(0.12, 0.14, 0.22, 1.0), Color(1.0, 0.80, 0.25, 0.75), 10, 1, 14, 8))
	b_edit_joy.pressed.connect(func():
		_play_click()
		if player_node != null and player_node.has_method("mulai_edit_joystick"):
			show_joystick = true
			visible = false
			player_node.mulai_edit_joystick(func(pos_baru: Vector2, skala_baru: float):
				joy_pos_x = pos_baru.x
				joy_pos_y = pos_baru.y
				joy_scale = skala_baru
				_simpan_pengaturan()
				visible = true
				_tampil_pengaturan()
			)
	)
	right_box.add_child(b_edit_joy)

	# 4. Kualitas Grafik (Rendah / Sedang / Tinggi)
	var nama_grafik = ["RENDAH (Ringan / HP)", "SEDANG (Seimbang)", "TINGGI (Ultra Tajam)"][clamp(grafik_level, 0, 2)]
	var b_gfx = Button.new()
	b_gfx.text = "🎨 Kualitas Grafik: " + nama_grafik
	b_gfx.custom_minimum_size = Vector2(0, 42)
	b_gfx.add_theme_stylebox_override("normal", _st(Color(0.11, 0.13, 0.20, 1.0), Color(0.24, 0.92, 0.58, 0.65), 10, 1, 14, 8))
	b_gfx.pressed.connect(func():
		_play_click()
		grafik_level = (grafik_level + 1) % 3
		_terapkan_pengaturan()
		_simpan_pengaturan()
		_tampil_pengaturan()
	)
	right_box.add_child(b_gfx)

	# 6. Batas FPS (30 / 60 / 120 / Unlimited)
	var label_fps = "UNLIMITED" if target_fps == 0 else (str(target_fps) + " FPS")
	var b_fps = Button.new()
	b_fps.text = "⚡ Target FPS: " + label_fps
	b_fps.custom_minimum_size = Vector2(0, 42)
	b_fps.add_theme_stylebox_override("normal", _st(Color(0.11, 0.13, 0.20, 1.0), Color(1.0, 0.45, 0.68, 0.65), 10, 1, 14, 8))
	b_fps.pressed.connect(func():
		_play_click()
		if target_fps == 30: target_fps = 60
		elif target_fps == 60: target_fps = 120
		elif target_fps == 120: target_fps = 0
		else: target_fps = 30
		_terapkan_pengaturan()
		_simpan_pengaturan()
		_tampil_pengaturan()
	)
	right_box.add_child(b_fps)

	# 7. Tampilkan FPS Counter di Layar
	var b_fps_ui = Button.new()
	b_fps_ui.text = "📊 Tampilkan FPS Counter: " + ("AKTIF" if tampil_fps else "MATI")
	b_fps_ui.custom_minimum_size = Vector2(0, 42)
	b_fps_ui.add_theme_stylebox_override("normal", _st(Color(0.11, 0.13, 0.20, 1.0), Color(0.45, 0.85, 1.0, 0.6), 10, 1, 14, 8))
	b_fps_ui.pressed.connect(func():
		_play_click()
		tampil_fps = !tampil_fps
		_terapkan_pengaturan()
		_simpan_pengaturan()
		_tampil_pengaturan()
	)
	right_box.add_child(b_fps_ui)

func _tampil_panduan():
	_bersihkan_kanan("Panduan & Kontrol")
	var items = [
		["🎮 Kontrol Karakter", "• PC: WASD / Panah untuk jalan, [E] untuk interaksi, [TAB] buka HP, [ESC] tutup menu.\n• HP Android: Geser Virtual Joystick di kiri bawah, langsung tap tombol prompt untuk interaksi."],
		["📺 Jadwal Live Stream (19:00 - 02:00)", "• Duduk di PC → buka OBS Studio → pilih Game Horror, Ngobrol Santai, atau Cover Musik.\n• Jawab pertanyaan penonton sebelum 12 detik habis agar Hype naik!\n• Matikan lampu kamar (Mode RGB) sebelum live untuk Bonus +25% Donasi & Subs!"],
		["🛏️ Tidur & Stamina (22:00 - 04:00)", "• Matikan lampu kamar dulu untuk tidur di kasur (+7 jam bangun).\n• Lewat jam 04:00 pagi akan ketiduran di tempat & bangun kesiangan!\n• Kamu juga bisa pesan makanan di aplikasi GoMakan lewat HP untuk isi stamina."]
	]
	for it in items:
		var c = PanelContainer.new()
		c.add_theme_stylebox_override("panel", _st(Color(0.10, 0.12, 0.18, 1.0), Color(1, 1, 1, 0.10), 12, 1, 14, 10))
		right_box.add_child(c)
		var v = VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		c.add_child(v)
		var lt = Label.new()
		lt.text = it[0]
		lt.add_theme_font_size_override("font_size", 14)
		lt.add_theme_color_override("font_color", Color(0.45, 0.90, 1.0))
		v.add_child(lt)
		var lb = Label.new()
		lb.text = it[1]
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD
		lb.add_theme_font_size_override("font_size", 12)
		lb.add_theme_color_override("font_color", Color(0.84, 0.88, 0.96))
		v.add_child(lb)

func _tampil_tentang():
	_bersihkan_kanan("Tentang U-STUDIO")
	var logo = TextureRect.new()
	logo.texture = load("res://assets/ui/logo_ustudio.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(0, 180)
	right_box.add_child(logo)

	var l = Label.new()
	l.text = "BECOME A STREAMER  •  v1.4.0\nDikembangkan oleh U-STUDIO INDIE GAMES\n\nSimulasi kehidupan streamer & konten kreator 3D Isometrik.\nDibangun dengan Godot Engine 4.8.\n\nKredit: Aset 3D oleh chalidade\nhttps://github.com/chalidade/character-3d"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(0.90, 0.92, 0.98))
	right_box.add_child(l)

func _aksi_keluar():
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()
	get_tree().quit()

func _terapkan_pengaturan():
	var bus = AudioServer.get_bus_index("Master")
	if bus != -1:
		AudioServer.set_bus_mute(bus, vol_master <= 0.01)
		AudioServer.set_bus_volume_db(bus, linear_to_db(max(0.01, vol_master)))
	if not OS.has_feature("android") and not OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	if player_node != null and "tampilkan_joystick" in player_node:
		player_node.tampilkan_joystick = show_joystick
		if player_node.has_method("terapkan_layout_joy"):
			player_node.terapkan_layout_joy(Vector2(joy_pos_x, joy_pos_y), joy_scale)

	# Terapkan Target FPS & VSync (browser mengatur VSync sendiri di Web; matikan VSync di Android)
	Engine.max_fps = target_fps
	if not OS.has_feature("web"):
		if OS.has_feature("android") or target_fps == 0 or target_fps >= 120:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		else:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)

	if fps_layer != null:
		fps_layer.visible = tampil_fps

	# Terapkan Kualitas Grafik (Resolusi 3D, Anti-Aliasing MSAA + FXAA, & LOD)
	var vp = get_viewport()
	if vp != null:
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		if OS.has_feature("android") or OS.has_feature("web"):
			if grafik_level == 0:
				vp.scaling_3d_scale = 0.78
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.mesh_lod_threshold = 6.0
			elif grafik_level == 1:
				vp.scaling_3d_scale = 0.90
				vp.msaa_3d = Viewport.MSAA_2X
				vp.mesh_lod_threshold = 4.0
			else:
				vp.scaling_3d_scale = 1.0
				vp.msaa_3d = Viewport.MSAA_2X
				vp.mesh_lod_threshold = 2.0
		else:
			vp.mesh_lod_threshold = 1.0
			if grafik_level == 0:
				vp.scaling_3d_scale = 0.85
				vp.msaa_3d = Viewport.MSAA_DISABLED
			elif grafik_level == 1:
				vp.scaling_3d_scale = 0.95
				vp.msaa_3d = Viewport.MSAA_2X
			else:
				vp.scaling_3d_scale = 1.0
				vp.msaa_3d = Viewport.MSAA_4X

	if root_node != null:
		var sun = root_node.get_node_or_null("Matahari3D") as DirectionalLight3D
		var lampu = root_node.get_node_or_null("DirectionalLight3D2") as DirectionalLight3D
		var jendela = root_node.get_node_or_null("jendela_tirai")
		var beam = jendela.get_node_or_null("SorotanMatahari") as SpotLight3D if jendela != null else null
		if sun != null:
			sun.shadow_enabled = false
		if beam != null:
			beam.shadow_enabled = false
		if lampu != null:
			lampu.shadow_enabled = false

func _simpan_pengaturan():
	var f = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({
			"vol_master": vol_master,
			"is_fullscreen": is_fullscreen,
			"show_joystick": show_joystick,
			"grafik_level": grafik_level,
			"target_fps": target_fps,
			"tampil_fps": tampil_fps,
			"joy_pos_x": joy_pos_x,
			"joy_pos_y": joy_pos_y,
			"joy_scale": joy_scale
		}))
		f.close()

func _muat_pengaturan():
	if FileAccess.file_exists(SETTINGS_PATH):
		var f = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(d) == TYPE_DICTIONARY:
				vol_master = float(d.get("vol_master", 0.85))
				is_fullscreen = bool(d.get("is_fullscreen", false))
				show_joystick = bool(d.get("show_joystick", true))
				var default_grafik = 0 if OS.has_feature("android") else 1
				grafik_level = int(d.get("grafik_level", default_grafik))
				target_fps = int(d.get("target_fps", 60))
				tampil_fps = bool(d.get("tampil_fps", false))
				joy_pos_x = float(d.get("joy_pos_x", -1.0))
				joy_pos_y = float(d.get("joy_pos_y", -1.0))
				joy_scale = float(d.get("joy_scale", 1.0))
	call_deferred("_terapkan_pengaturan")
