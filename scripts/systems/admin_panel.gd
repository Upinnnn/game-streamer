extends Node

# ==========================================================
# MENU ADMIN SEMENTARA (DEV / TESTING TOOL)
# Bisa dibuka lewat tombol "🛠️ ADMIN" di atas layar atau tombol F9.
# Untuk menonaktifkan saat rilis, hapus/komentari pemasangannya di game_hud.gd.
# ==========================================================

var root_node: Node
var ui_layer: CanvasLayer
var btn_toggle: Button
var win_admin: PanelContainer
var lbl_info: Label
var lbl_status: Label
var panel_terbuka: bool = false

func _ready():
	root_node = get_parent()
	_buat_ui()

func _st(bg: Color, border: Color, rad: int = 10, bw: int = 2, ph: int = 12, pv: int = 6) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.content_margin_left = ph
	s.content_margin_right = ph
	s.content_margin_top = pv
	s.content_margin_bottom = pv
	return s

func _buat_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 30
	add_child(ui_layer)

	# Tombol kecil di tengah atas (aman dari HUD kiri, HUD kanan, HP, Tas, & Analog)
	btn_toggle = Button.new()
	btn_toggle.text = "🛠️ ADMIN"
	btn_toggle.anchor_left = 0.5
	btn_toggle.anchor_right = 0.5
	btn_toggle.anchor_top = 0.0
	btn_toggle.anchor_bottom = 0.0
	btn_toggle.offset_left = -52
	btn_toggle.offset_right = 52
	btn_toggle.offset_top = 12
	btn_toggle.offset_bottom = 42
	btn_toggle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_toggle.add_theme_font_size_override("font_size", 12)
	btn_toggle.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	btn_toggle.add_theme_stylebox_override("normal", _st(Color(0.14, 0.07, 0.10, 0.86), Color(1.0, 0.42, 0.32, 0.85), 10, 2, 10, 4))
	btn_toggle.add_theme_stylebox_override("hover", _st(Color(0.24, 0.10, 0.14, 0.95), Color(1.0, 0.60, 0.35, 1.0), 10, 2, 10, 4))
	btn_toggle.pressed.connect(_toggle_panel)
	ui_layer.add_child(btn_toggle)

	# Panel Jendela Admin
	win_admin = PanelContainer.new()
	win_admin.anchor_left = 0.5
	win_admin.anchor_right = 0.5
	win_admin.anchor_top = 0.5
	win_admin.anchor_bottom = 0.5
	win_admin.offset_left = -265
	win_admin.offset_right = 265
	win_admin.offset_top = -235
	win_admin.offset_bottom = 235
	win_admin.visible = false
	var ws = _st(Color(0.07, 0.08, 0.13, 0.96), Color(1.0, 0.42, 0.32, 0.90), 16, 2, 16, 12)
	ws.shadow_color = Color(0, 0, 0, 0.68)
	ws.shadow_size = 24
	win_admin.add_theme_stylebox_override("panel", ws)
	ui_layer.add_child(win_admin)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	win_admin.add_child(v)

	# Header
	var head = HBoxContainer.new()
	v.add_child(head)

	var title = Label.new()
	title.text = "🛠️ MENU ADMIN SEMENTARA"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.45))
	head.add_child(title)

	var btn_close = Button.new()
	btn_close.text = " ✕ "
	btn_close.add_theme_stylebox_override("normal", _st(Color(0.26, 0.12, 0.16, 0.95), Color(1, 0.38, 0.45, 0.7), 8, 1, 10, 4))
	btn_close.pressed.connect(_tutup_panel)
	head.add_child(btn_close)

	lbl_info = Label.new()
	lbl_info.text = "Uang: - | Subs: - | Stamina: - | Jam: -"
	lbl_info.add_theme_font_size_override("font_size", 12)
	lbl_info.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	v.add_child(lbl_info)

	lbl_status = Label.new()
	lbl_status.text = "Shortcut PC: F9 untuk buka/tutup cepat."
	lbl_status.add_theme_font_size_override("font_size", 11)
	lbl_status.add_theme_color_override("font_color", Color(0.55, 0.95, 0.68))
	v.add_child(lbl_status)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(1, 1, 1, 0.14)
	v.add_child(sep)

	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	var body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	sc.add_child(body)

	# 1. Uang & Subscribers
	_tambah_seksi(body, "💰 Uang & Subscribers", [
		["+Rp 100rb", Color(0.22, 0.82, 0.46), func(): _aksi_uang(100000)],
		["+Rp 1 Juta", Color(0.18, 0.76, 0.58), func(): _aksi_uang(1000000)],
		["Reset 50rb", Color(0.55, 0.45, 0.45), func(): _set_uang(50000)],
		["+100 Subs", Color(0.92, 0.36, 0.62), func(): _aksi_subs(100)],
		["+1.000 Subs", Color(0.82, 0.32, 0.92), func(): _aksi_subs(1000)]
	])

	# 2. Stamina / Energi
	_tambah_seksi(body, "⚡ Stamina / Energi", [
		["Full 100%", Color(0.28, 0.85, 0.95), func(): _set_energi(100)],
		["+50 Stamina", Color(0.26, 0.72, 0.92), func(): _tambah_energi(50)],
		["Set 20% (Tes)", Color(0.92, 0.56, 0.24), func(): _set_energi(20)]
	])

	# 3. Waktu & Hari
	_tambah_seksi(body, "⏰ Waktu & Hari", [
		["🌅 Pagi 08:00", Color(0.95, 0.72, 0.32), func(): _set_jam(8.0)],
		["☀️ Siang 12:00", Color(0.98, 0.84, 0.34), func(): _set_jam(12.0)],
		["🌇 Sore 17:45", Color(0.96, 0.48, 0.28), func(): _set_jam(17.75)],
		["🌙 Malam 20:00", Color(0.36, 0.48, 0.92), func(): _set_jam(20.0)],
		["+1 Jam", Color(0.45, 0.62, 0.88), func(): _tambah_jam(1.0)],
		["Ganti Hari +1", Color(0.58, 0.46, 0.92), func(): _ganti_hari()],
		["⏯️ Pause/Jalan", Color(0.65, 0.52, 0.36), func(): _toggle_waktu()]
	])

	# 4. Teleport Cepat
	_tambah_seksi(body, "🚀 Teleport Cepat", [
		["🏠 Kamar Rudi", Color(0.35, 0.72, 0.95), func(): _tp_kamar()],
		["🛣️ Depan Rumah", Color(0.32, 0.82, 0.62), func(): _tp_luar(Vector3(37.35, 1.12, -0.35))],
		["🍜 Gerobak Mas Ipit", Color(0.98, 0.58, 0.22), func(): _tp_luar(Vector3(56.8, 1.12, 0.75))]
	])

	# 5. Inventaris, Gear & Save
	_tambah_seksi(body, "🎒 Inventaris, Gear & Save", [
		["🎒 Isi Semua Tas +3", Color(0.32, 0.82, 0.56), func(): _isi_tas()],
		["💻 Max PC Lv.5", Color(0.66, 0.42, 0.98), func(): _max_pc()],
		["💾 Simpan Game", Color(0.28, 0.74, 0.92), func(): _simpan_sekarang()]
	])

func _tambah_seksi(parent_v: VBoxContainer, judul: String, tombol_list: Array):
	var l = Label.new()
	l.text = judul
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(0.88, 0.90, 0.96))
	parent_v.add_child(l)

	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	parent_v.add_child(grid)

	for item in tombol_list:
		var b = Button.new()
		b.text = item[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 32)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var col: Color = item[1]
		b.add_theme_font_size_override("font_size", 12)
		b.add_theme_color_override("font_color", Color(1, 1, 1))
		b.add_theme_stylebox_override("normal", _st(col.darkened(0.45), col, 8, 1, 8, 4))
		b.add_theme_stylebox_override("hover", _st(col.darkened(0.22), col.lightened(0.15), 8, 1, 8, 4))
		b.pressed.connect(item[2])
		grid.add_child(b)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F9:
			_toggle_panel()
		elif event.keycode == KEY_ESCAPE and panel_terbuka:
			_tutup_panel()

func _toggle_panel():
	if panel_terbuka:
		_tutup_panel()
	else:
		_buka_panel()

func _buka_panel():
	panel_terbuka = true
	win_admin.visible = true
	_refresh_info()

func _tutup_panel():
	panel_terbuka = false
	win_admin.visible = false

func _set_status(msg: String):
	if lbl_status != null:
		lbl_status.text = "✓ " + msg
	_refresh_info()

func _refresh_info():
	if root_node == null or lbl_info == null:
		return
	var u = root_node.uang if "uang" in root_node else 0
	var s = root_node.subscribers if "subscribers" in root_node else 0
	var e = int(root_node.energi) if "energi" in root_node else 0
	var jm = int(root_node.waktu_menit / 60.0) % 24 if "waktu_menit" in root_node else 0
	var mn = int(root_node.waktu_menit) % 60 if "waktu_menit" in root_node else 0
	var st_w = "" if (not ("waktu_jalan" in root_node) or root_node.waktu_jalan) else " (PAUSE)"
	lbl_info.text = "Uang: Rp %d | Subs: %d | Stamina: %d%% | Jam: %02d:%02d%s" % [u, s, e, jm, mn, st_w]

func _process(_delta):
	if root_node == null or btn_toggle == null:
		return
	var menu_aktif = false
	if "main_menu" in root_node and root_node.main_menu != null and "menu_terbuka" in root_node.main_menu:
		menu_aktif = root_node.main_menu.menu_terbuka
	btn_toggle.visible = not menu_aktif
	if menu_aktif and panel_terbuka:
		_tutup_panel()
	elif panel_terbuka:
		_refresh_info()

# --- AKSI ADMIN ---

func _aksi_uang(jumlah: int):
	if root_node != null and root_node.has_method("tambah_uang"):
		root_node.tambah_uang(jumlah, "Admin Dev")
		_set_status("Tambah uang +Rp " + str(jumlah))

func _set_uang(nilai: int):
	if root_node != null and "uang" in root_node:
		root_node.uang = nilai
		if root_node.has_method("_update_tampilan"):
			root_node._update_tampilan()
		_set_status("Uang diset ke Rp " + str(nilai))

func _aksi_subs(jumlah: int):
	if root_node != null and root_node.has_method("tambah_subs"):
		root_node.tambah_subs(jumlah)
		_set_status("Tambah +" + str(jumlah) + " Subscribers")

func _set_energi(val: int):
	if root_node != null and "energi" in root_node:
		root_node.energi = clamp(val, 0, root_node.max_energi)
		if root_node.has_method("_update_tampilan"):
			root_node._update_tampilan()
		_set_status("Stamina diset ke " + str(val) + "%")

func _tambah_energi(val: int):
	if root_node != null and root_node.has_method("tambah_energi"):
		root_node.tambah_energi(val)
		_set_status("Tambah +" + str(val) + " Stamina")

func _set_jam(jam_f: float):
	if root_node != null and "waktu_menit" in root_node:
		root_node.waktu_menit = jam_f * 60.0
		if root_node.has_method("_update_tampilan"):
			root_node._update_tampilan()
		if root_node.has_method("_update_siklus_matahari"):
			root_node._update_siklus_matahari()
		_set_status("Jam diset ke %02d:%02d" % [int(jam_f), int((jam_f - int(jam_f)) * 60.0)])

func _tambah_jam(jam_delta: float):
	if root_node != null and "waktu_menit" in root_node:
		root_node.waktu_menit = fmod(root_node.waktu_menit + jam_delta * 60.0, 24.0 * 60.0)
		if root_node.has_method("_update_tampilan"):
			root_node._update_tampilan()
		if root_node.has_method("_update_siklus_matahari"):
			root_node._update_siklus_matahari()
		_set_status("Waktu maju +" + str(int(jam_delta)) + " jam")

func _ganti_hari():
	if root_node != null and root_node.has_method("ganti_hari"):
		root_node.ganti_hari()
		_set_status("Pindah ke Hari " + str(root_node.hari))

func _toggle_waktu():
	if root_node != null and "waktu_jalan" in root_node:
		root_node.waktu_jalan = not root_node.waktu_jalan
		_set_status("Waktu " + ("BERJALAN" if root_node.waktu_jalan else "DI-PAUSE"))

func _tp_kamar():
	if root_node == null:
		return
	var area = root_node.get_node_or_null("AreaLuar")
	if area != null and area.has_method("paksa_tutup"):
		area.paksa_tutup()
	var p = root_node.get_node_or_null("Player") as Node3D
	if p != null and "spawn_awal_pos" in root_node and root_node.spawn_awal_pos != Vector3.ZERO:
		p.global_position = root_node.spawn_awal_pos
	_tutup_panel()
	_set_status("Teleport ke Kamar Rudi")

func _tp_luar(pos_target: Vector3):
	if root_node == null:
		return
	var area = root_node.get_node_or_null("AreaLuar")
	var pos_kamar = root_node.spawn_awal_pos if ("spawn_awal_pos" in root_node and root_node.spawn_awal_pos != Vector3.ZERO) else Vector3(0, 1.0, 0)
	if area != null and area.has_method("masuk_mode_luar_instan"):
		area.masuk_mode_luar_instan(pos_target, 0.0, pos_kamar)
	_tutup_panel()
	_set_status("Teleport ke Luar Rumah")

func _isi_tas():
	if root_node == null:
		return
	var tas = root_node.get_node_or_null("TasRudi")
	if tas != null and tas.has_method("tambah_item"):
		for id_it in tas.KATALOG_ITEM.keys():
			if id_it != "kunci_kamar":
				tas.tambah_item(id_it, 3)
		_set_status("Semua item Tas ditambah +3!")

func _max_pc():
	if root_node == null:
		return
	var pc = root_node.get_node_or_null("pc_setup")
	if pc != null and "lv_mic" in pc:
		pc.lv_mic = 5
		pc.lv_cam = 5
		pc.lv_net = 5
		_set_status("Semua Gear PC (Mic, Cam, Net) = Lv.5 MAX!")

func _simpan_sekarang():
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()
		_set_status("Progress berhasil disimpan!")
