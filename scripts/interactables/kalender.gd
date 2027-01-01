extends Node3D

var jarak_interaksi = 1.0
var menu_terbuka = false
var bulan_tampil = 1

@onready var root = get_parent()
@onready var player = get_parent().get_node_or_null("Player")
@onready var cam_utama = get_parent().get_node_or_null("Camera3D") as Camera3D

var cam_kalender: Camera3D
var sedang_transisi = false
var ui_layer: CanvasLayer
var ui_prompt: PanelContainer
var ui_kalender: PanelContainer
var lbl_nama_bulan: Label
var lbl_tahun_kanan: Label
var lbl_info_libur: Label
var grid_tanggal: GridContainer

# Daftar Hari Libur Nasional 2027 (format "bulan-tanggal": "Nama Libur")
const HARI_LIBUR = {
	"1-1": "Tahun Baru 2027 Masehi",
	"1-5": "Isra Mikraj Nabi Muhammad SAW",
	"2-6": "Tahun Baru Imlek 2578 Kongzili",
	"3-8": "Hari Suci Nyepi",
	"3-11": "Hari Raya Idul Fitri 1448 H",
	"3-12": "Idul Fitri Hari Ke-2",
	"3-26": "Wafat Isa Almasih",
	"5-1": "Hari Buruh Internasional",
	"5-6": "Kenaikan Isa Almasih",
	"5-17": "Hari Raya Idul Adha 1448 H",
	"6-1": "Hari Lahir Pancasila",
	"6-6": "Tahun Baru Islam 1449 H",
	"8-15": "Maulid Nabi Muhammad SAW",
	"8-17": "Proklamasi Kemerdekaan RI",
	"12-25": "Hari Raya Natal"
}

const NAMA_BULAN_LIST = ["", "JANUARI", "FEBRUARI", "MARET", "APRIL", "MEI", "JUNI", "JULI", "AGUSTUS", "SEPTEMBER", "OKTOBER", "NOVEMBER", "DESEMBER"]
const HARI_PER_BULAN_LIST = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

func _ready():
	_buat_kamera_kalender()
	_buat_ui()

func _buat_kamera_kalender():
	cam_kalender = Camera3D.new()
	cam_kalender.fov = 45.0
	add_child(cam_kalender)

func _box_style(bg: Color, border: Color, rad: int = 8, bw: int = 1, ph: int = 12, pv: int = 8) -> StyleBoxFlat:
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
	ui_layer.layer = 14
	add_child(ui_layer)

	# 1. Prompt [E] Lihat Kalender 2027
	ui_prompt = PanelContainer.new()
	ui_prompt.anchor_left = 0.5
	ui_prompt.anchor_right = 0.5
	ui_prompt.anchor_top = 1.0
	ui_prompt.anchor_bottom = 1.0
	ui_prompt.offset_left = -150
	ui_prompt.offset_right = 150
	ui_prompt.offset_top = -80
	ui_prompt.offset_bottom = -32
	ui_prompt.visible = false
	ui_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui_prompt.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if not menu_terbuka and not sedang_transisi:
				_buka_menu()
	)
	var sp_k = _box_style(Color(1.0, 0.85, 0.24, 1.0), Color(0.08, 0.08, 0.10, 1.0), 14, 3, 16, 8)
	sp_k.shadow_color = Color(0.08, 0.08, 0.10, 1.0); sp_k.shadow_size = 1; sp_k.shadow_offset = Vector2(4, 4)
	ui_prompt.add_theme_stylebox_override("panel", sp_k)
	ui_layer.add_child(ui_prompt)

	var lp = Label.new()
	lp.text = "[E] Lihat Kalender 2027"
	lp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lp.add_theme_font_size_override("font_size", 16)
	lp.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	ui_prompt.add_child(lp)

	# 2. POPUP KALENDER PUTIH-MERAH ASLI ALA KALENDER INDONESIA 2027!
	ui_kalender = PanelContainer.new()
	ui_kalender.anchor_left = 0.5
	ui_kalender.anchor_right = 0.5
	ui_kalender.anchor_top = 0.5
	ui_kalender.anchor_bottom = 0.5
	ui_kalender.offset_left = -260
	ui_kalender.offset_right = 260
	ui_kalender.offset_top = -275
	ui_kalender.offset_bottom = 275
	ui_kalender.visible = false
	var ks = _box_style(Color(0.985, 0.985, 0.975, 1.0), Color(0.82, 0.12, 0.16, 1.0), 10, 3, 20, 14)
	ks.shadow_color = Color(0, 0, 0, 0.55)
	ks.shadow_size = 24
	ui_kalender.add_theme_stylebox_override("panel", ks)
	ui_layer.add_child(ui_kalender)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	ui_kalender.add_child(v)

	# --- HEADER ATAS: KALENDER 2027 REPUBLIK INDONESIA + Tombol Tutup ---
	var top_h = HBoxContainer.new()
	v.add_child(top_h)

	var left_pad = Control.new()
	left_pad.custom_minimum_size = Vector2(34, 0)
	top_h.add_child(left_pad)

	var title_v = VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 0)
	top_h.add_child(title_v)

	var lbl_k = Label.new()
	lbl_k.text = "KALENDER"
	lbl_k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_k.add_theme_font_size_override("font_size", 18)
	lbl_k.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14))
	title_v.add_child(lbl_k)

	var lbl_2027 = Label.new()
	lbl_2027.text = "2027"
	lbl_2027.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_2027.add_theme_font_size_override("font_size", 36)
	lbl_2027.add_theme_color_override("font_color", Color(0.84, 0.11, 0.15))
	title_v.add_child(lbl_2027)

	var lbl_ri = Label.new()
	lbl_ri.text = "REPUBLIK INDONESIA"
	lbl_ri.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_ri.add_theme_font_size_override("font_size", 11)
	lbl_ri.add_theme_color_override("font_color", Color(0.78, 0.12, 0.16))
	title_v.add_child(lbl_ri)

	var btn_x = Button.new()
	btn_x.text = " ✕ "
	btn_x.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	btn_x.add_theme_stylebox_override("normal", _box_style(Color(0.84, 0.12, 0.16, 1.0), Color(0.7, 0.08, 0.12, 1.0), 6, 1, 8, 4))
	btn_x.add_theme_stylebox_override("hover", _box_style(Color(0.95, 0.20, 0.24, 1.0), Color(0.8, 0.1, 0.14, 1.0), 6, 1, 8, 4))
	btn_x.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_x.pressed.connect(_tutup_menu)
	top_h.add_child(btn_x)

	# --- KOTAK BULAN BERGARIS MERAH PUTIH (persis seperti foto!) ---
	var card_bulan = PanelContainer.new()
	card_bulan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_bulan.add_theme_stylebox_override("panel", _box_style(Color(1, 1, 1, 1), Color(0.82, 0.82, 0.85, 1.0), 8, 1, 0, 0))
	v.add_child(card_bulan)

	var cb_v = VBoxContainer.new()
	cb_v.add_theme_constant_override("separation", 6)
	card_bulan.add_child(cb_v)

	# Bar Merah Judul Bulan + Panah Ganti Bulan (◀ JANUARI 2027 ▶)
	var red_bar = PanelContainer.new()
	var rb_s = _box_style(Color(0.84, 0.11, 0.15, 1.0), Color(0.84, 0.11, 0.15, 1.0), 6, 0, 10, 6)
	rb_s.corner_radius_bottom_left = 0
	rb_s.corner_radius_bottom_right = 0
	red_bar.add_theme_stylebox_override("panel", rb_s)
	cb_v.add_child(red_bar)

	var rb_h = HBoxContainer.new()
	rb_h.add_theme_constant_override("separation", 8)
	red_bar.add_child(rb_h)

	var btn_prev = Button.new()
	btn_prev.text = " ◀ "
	btn_prev.add_theme_stylebox_override("normal", _box_style(Color(0.68, 0.08, 0.12, 1.0), Color(1, 1, 1, 0.3), 5, 1, 6, 2))
	btn_prev.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_prev.pressed.connect(func(): _geser_bulan(-1))
	rb_h.add_child(btn_prev)

	lbl_nama_bulan = Label.new()
	lbl_nama_bulan.text = "JANUARI"
	lbl_nama_bulan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_nama_bulan.add_theme_font_size_override("font_size", 18)
	lbl_nama_bulan.add_theme_color_override("font_color", Color(1, 1, 1))
	rb_h.add_child(lbl_nama_bulan)

	lbl_tahun_kanan = Label.new()
	lbl_tahun_kanan.text = "2027"
	lbl_tahun_kanan.add_theme_font_size_override("font_size", 16)
	lbl_tahun_kanan.add_theme_color_override("font_color", Color(1, 0.92, 0.92))
	rb_h.add_child(lbl_tahun_kanan)

	var btn_next = Button.new()
	btn_next.text = " ▶ "
	btn_next.add_theme_stylebox_override("normal", _box_style(Color(0.68, 0.08, 0.12, 1.0), Color(1, 1, 1, 0.3), 5, 1, 6, 2))
	btn_next.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_next.pressed.connect(func(): _geser_bulan(1))
	rb_h.add_child(btn_next)

	# Padding Grid Tanggal
	var grid_pad = MarginContainer.new()
	grid_pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_pad.add_theme_constant_override("margin_left", 10)
	grid_pad.add_theme_constant_override("margin_right", 10)
	grid_pad.add_theme_constant_override("margin_bottom", 10)
	cb_v.add_child(grid_pad)

	grid_tanggal = GridContainer.new()
	grid_tanggal.columns = 7
	grid_tanggal.add_theme_constant_override("h_separation", 4)
	grid_tanggal.add_theme_constant_override("v_separation", 4)
	grid_pad.add_child(grid_tanggal)

	# --- KOTAK BAWAH MERAH: HARI LIBUR NASIONAL & INFO HARI INI ---
	var foot_panel = PanelContainer.new()
	foot_panel.add_theme_stylebox_override("panel", _box_style(Color(1.0, 0.97, 0.97, 1.0), Color(0.84, 0.11, 0.15, 0.85), 8, 2, 12, 8))
	v.add_child(foot_panel)

	lbl_info_libur = Label.new()
	lbl_info_libur.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_info_libur.add_theme_font_size_override("font_size", 12)
	lbl_info_libur.add_theme_color_override("font_color", Color(0.18, 0.18, 0.22))
	foot_panel.add_child(lbl_info_libur)

func _geser_bulan(delta_b: int):
	bulan_tampil = clamp(bulan_tampil + delta_b, 1, 12)
	_bangun_grid_bulan()

func _hitung_hari_pertama_2027(bln: int) -> int:
	# 1 Januari 2027 = Jumat (5)
	var dow = 5
	for m in range(1, bln):
		dow = (dow + HARI_PER_BULAN_LIST[m]) % 7
	return dow

func _bangun_grid_bulan():
	for c in grid_tanggal.get_children():
		c.queue_free()

	var bln_skrg = root.bulan if (root != null and "bulan" in root) else 1
	var thn_skrg = root.tahun if (root != null and "tahun" in root) else 2027
	var tgl_skrg = root.tanggal if (root != null and "tanggal" in root) else 1

	lbl_nama_bulan.text = NAMA_BULAN_LIST[bulan_tampil]
	lbl_tahun_kanan.text = str(thn_skrg)

	# Header hari: Min (Merah), Sen..Sab (Hitam)
	var hdr = ["Min", "Sen", "Sel", "Rab", "Kam", "Jum", "Sab"]
	for i in range(7):
		var lh = Label.new()
		lh.text = hdr[i]
		lh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lh.add_theme_font_size_override("font_size", 13)
		lh.add_theme_color_override("font_color", Color(0.84, 0.11, 0.15) if i == 0 else Color(0.22, 0.22, 0.26))
		grid_tanggal.add_child(lh)

	var first_dow = _hitung_hari_pertama_2027(bulan_tampil)
	var max_tgl = HARI_PER_BULAN_LIST[bulan_tampil]

	for e in range(first_dow):
		var empty = Control.new()
		empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid_tanggal.add_child(empty)

	var daftar_libur_bulan: Array[String] = []
	for d in range(1, max_tgl + 1):
		var cell = PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.custom_minimum_size = Vector2(0, 32)
		var dow_d = (first_dow + d - 1) % 7
		var kunci = str(bulan_tampil) + "-" + str(d)
		var is_libur = HARI_LIBUR.has(kunci)
		var is_today = (bulan_tampil == bln_skrg and d == tgl_skrg)

		if is_libur:
			daftar_libur_bulan.append(str(d) + " " + NAMA_BULAN_LIST[bulan_tampil].capitalize() + ": " + HARI_LIBUR[kunci])

		var bg = Color(1, 1, 1, 0)
		var brd = Color(0, 0, 0, 0)
		var bw = 0
		var txt_col = Color(0.15, 0.15, 0.18)

		if dow_d == 0:
			txt_col = Color(0.84, 0.11, 0.15)
		if is_libur:
			bg = Color(0.84, 0.11, 0.15, 1.0)
			txt_col = Color(1, 1, 1)
		if is_today:
			bg = Color(0.12, 0.48, 0.92, 1.0)
			brd = Color(0.06, 0.28, 0.65, 1.0)
			bw = 2
			txt_col = Color(1, 1, 1)

		cell.add_theme_stylebox_override("panel", _box_style(bg, brd, 6, bw, 2, 2))
		var ld = Label.new()
		ld.text = str(d)
		ld.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ld.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ld.add_theme_font_size_override("font_size", 14)
		ld.add_theme_color_override("font_color", txt_col)
		cell.add_child(ld)
		grid_tanggal.add_child(cell)

	# Susun info libur & tanggal aktif
	var teks_tgl = root.get_teks_tanggal() if (root != null and root.has_method("get_teks_tanggal")) else "Jumat, 1 Jan 2027"
	var info = "Hari ini: " + teks_tgl + "  (Kotak Biru = Hari Ini, Merah = Libur Nasional)"
	if daftar_libur_bulan.size() > 0:
		info += "\nLibur bulan ini: " + "  |  ".join(daftar_libur_bulan)
	else:
		info += "\nTidak ada hari libur nasional di bulan ini."
	lbl_info_libur.text = info

func _buka_menu():
	if menu_terbuka or sedang_transisi:
		return
	menu_terbuka = true
	sedang_transisi = true
	ui_prompt.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true

	bulan_tampil = root.bulan if (root != null and "bulan" in root) else 1
	_bangun_grid_bulan()

	# Hitung posisi & rotasi kamera tepat di depan object 3D kalender_dinding!
	var pos_depan = to_global(Vector3(0.0, 0.0, 1.35))
	var pos_target = to_global(Vector3(0.0, 0.0, 0.0))
	var tf_tujuan = Transform3D(Basis(), pos_depan).looking_at(pos_target, Vector3.UP)

	if cam_kalender != null and cam_utama != null:
		# Mulai transisi mulus dari sudut mendekati posisi kamera utama ke depan kalender
		var pos_awal = to_global(Vector3(2.2, 1.4, 4.2))
		cam_kalender.global_transform = Transform3D(Basis(), pos_awal).looking_at(pos_target, Vector3.UP)
		cam_kalender.current = true

		var tw = create_tween().set_parallel(true)
		tw.tween_property(cam_kalender, "global_position", tf_tujuan.origin, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(cam_kalender, "global_basis", tf_tujuan.basis, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

		ui_kalender.modulate.a = 0.0
		ui_kalender.visible = true
		tw.tween_property(ui_kalender, "modulate:a", 1.0, 0.28).set_delay(0.24)
		await tw.finished
	else:
		ui_kalender.modulate.a = 1.0
		ui_kalender.visible = true

	sedang_transisi = false

func paksa_tutup():
	menu_terbuka = false
	sedang_transisi = false
	ui_kalender.visible = false
	if cam_utama != null:
		cam_utama.current = true
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false

func _tutup_menu():
	if not menu_terbuka or sedang_transisi:
		return
	sedang_transisi = true

	if cam_kalender != null and cam_utama != null and cam_kalender.current:
		var pos_target = to_global(Vector3(0.0, 0.0, 0.0))
		var pos_balik = to_global(Vector3(2.2, 1.4, 4.2))
		var tf_balik = Transform3D(Basis(), pos_balik).looking_at(pos_target, Vector3.UP)
		var tw = create_tween().set_parallel(true)
		tw.tween_property(ui_kalender, "modulate:a", 0.0, 0.18)
		tw.tween_property(cam_kalender, "global_position", tf_balik.origin, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(cam_kalender, "global_basis", tf_balik.basis, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await tw.finished
		cam_utama.current = true

	ui_kalender.visible = false
	menu_terbuka = false
	sedang_transisi = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false

func _process(_delta):
	if player == null:
		return
	if menu_terbuka or sedang_transisi:
		ui_prompt.visible = false
		return

	var pos_p = Vector2(player.global_position.x, player.global_position.z)
	var pos_k = Vector2(global_position.x, global_position.z)
	ui_prompt.visible = pos_p.distance_to(pos_k) <= jarak_interaksi

func _unhandled_input(event):
	if player == null or sedang_transisi:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if menu_terbuka:
				_tutup_menu()
				return
			var pos_p = Vector2(player.global_position.x, player.global_position.z)
			var pos_k = Vector2(global_position.x, global_position.z)
			if pos_p.distance_to(pos_k) <= jarak_interaksi:
				_buka_menu()
		elif event.keycode == KEY_ESCAPE and menu_terbuka:
			_tutup_menu()
