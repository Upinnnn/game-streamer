extends Node3D

# ==========================================================
# AREA LUAR RUMAH - Jalanan Komplek, Warkop Mbak Yanti & RudiTech Store
# Terhubung otomatis dengan keset_pintu di kamar Rudi!
# ==========================================================

const OFFSET_LUAR = Vector3(48.0, 0.0, 0.0)
const JARAK_PINTU = 1.0
const JARAK_TOKO = 2.4

var di_luar_rumah = false
var sedang_transisi = false
var menu_toko_terbuka = false
var pos_dalam_terakhir: Vector3

var root_node: Node
var player: CharacterBody3D
var keset_dalam: Node3D
var cam_utama: Camera3D
var cam_luar: Camera3D

# Titik Interaksi di Luar Rumah
var pos_pintu_luar: Vector3
var pos_warkop: Vector3
var pos_techshop: Vector3
var pos_bakso: Vector3
var ada_bakso: bool = false
var mobil_lewat: Node3D
var lampu_jalan_list: Array[Light3D] = []
var bohlam_jalan_list: Array[MeshInstance3D] = []

# UI Prompt, Transisi & Menu Toko Luar
var ui_layer: CanvasLayer
var ui_prompt: PanelContainer
var lbl_prompt: Label
var fade_rect: ColorRect
var lbl_fade: Label
var win_toko: PanelContainer
var lbl_toko_title: Label
var lbl_toko_saldo: Label
var lbl_toko_status: Label
var box_toko_item: VBoxContainer
var aksi_prompt_aktif: String = ""
var sfx: AudioStreamPlayer

const MENU_BAKSO = [
	["Bakso Biasa Kuah Gurih", 12000, 32, "Pentol halus + mie + tahu (+32 Stamina langsung!)"],
	["Bakso Urat Jumbo", 18000, 50, "Urat mantap sambal pedas (+50 Stamina langsung!)"],
	["Mie Ayam Bakso Komplit", 20000, 60, "Porsi kenyang siap live (+60 Stamina langsung!)"],
	["Es Teh Manis Segar", 5000, 15, "Segar diminum sore-sore (+15 Stamina langsung!)"]
]

const MENU_WARKOP = [
	["Kopi Tubruk Hangat", 8000, 20, "Lebih hemat dari GoMakan! (+20 Stamina)", "kopi_susu"],
	["Mie Rebus + Telor", 11000, 28, "Masakan hangat Mbak Yanti (+28 Stamina)", "mie_instan"],
	["Nasi Goreng Spesial", 17000, 42, "Porsi jumbo bikin kenyang (+42 Stamina)", "nasi_goreng"],
	["Energy Drink RGB", 22000, 58, "Diskon beli langsung di warung! (+58 Stamina)", "energy_rgb"]
]

func _ready():
	root_node = get_parent()
	if root_node != null:
		player = root_node.get_node_or_null("Player") as CharacterBody3D
		keset_dalam = root_node.get_node_or_null("keset_pintu") as Node3D
		cam_utama = root_node.get_node_or_null("Camera3D") as Camera3D

	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -5.0
	add_child(sfx)

	_bangun_dunia_luar()
	_buat_kamera_luar()
	_buat_ui()

func _sfx(path: String):
	var st = load(path)
	if st != null:
		sfx.stream = st
		sfx.play()

func _fmt_rp(n: int) -> String:
	var s = str(abs(n))
	var out = ""
	var c = 0
	for i in range(s.length() - 1, -1, -1):
		if c > 0 and c % 3 == 0:
			out = "." + out
		out = s[i] + out
		c += 1
	return "Rp " + out

func _buat_kotak(parent_n: Node3D, pos: Vector3, sz: Vector3, col: Color, rough: float = 0.85, emi: Color = Color(0, 0, 0), emi_en: float = 0.0, kolisi: bool = false) -> CSGBox3D:
	var b = CSGBox3D.new()
	b.size = sz
	b.position = pos
	b.use_collision = kolisi
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if emi_en > 0.0:
		m.emission_enabled = true
		m.emission = emi
		m.emission_energy_multiplier = emi_en
	b.material = m
	parent_n.add_child(b)
	return b

func _buat_label_papan(parent_n: Node3D, pos: Vector3, teks: String, col: Color, fsize: int = 44):
	var l = Label3D.new()
	l.text = teks
	l.position = pos
	l.font_size = fsize
	l.outline_size = 8
	l.modulate = col
	parent_n.add_child(l)

func _bangun_dunia_luar():
	# Muat scene editable scenes/area_luar.tscn agar kamu bisa langsung edit di 3D Editor Godot!
	var world: Node3D
	var sc = load("res://scenes/area_luar.tscn") as PackedScene
	if sc != null:
		world = sc.instantiate() as Node3D
	else:
		world = Node3D.new()
	world.name = "KomplekLuar"
	world.position = OFFSET_LUAR
	add_child(world)

	# Ambil titik interaksi otomatis dari node di scenes/area_luar.tscn (bisa kamu geser bebas di editor!)
	var n_pintu = world.get_node_or_null("TitikPintuMasuk") as Node3D
	var n_warkop = world.get_node_or_null("TitikWarkop") as Node3D
	var n_tech = world.get_node_or_null("TitikTechShop") as Node3D
	var n_bakso = world.get_node_or_null("TitikBakso") as Node3D
	pos_pintu_luar = OFFSET_LUAR + (n_pintu.position if n_pintu != null else Vector3(-11.35, 0.12, -1.25))
	pos_warkop = OFFSET_LUAR + (n_warkop.position if n_warkop != null else Vector3(0.4, 0.12, -1.25))
	pos_techshop = OFFSET_LUAR + (n_tech.position if n_tech != null else Vector3(12.6, 0.12, -1.25))
	if n_bakso != null:
		pos_bakso = OFFSET_LUAR + n_bakso.position
		ada_bakso = true
	mobil_lewat = world.get_node_or_null("MobilPutih") as Node3D

	# Cari semua lampu rumah (LampuRumah*) di scenes/area_luar.tscn biar otomatis menyala hangat saat malam!
	lampu_jalan_list.clear()
	bohlam_jalan_list.clear()
	for child in world.get_children():
		if child is Light3D and child.name.begins_with("LampuRumah"):
			child.light_energy = 0.0
			lampu_jalan_list.append(child)

func _buat_kamera_luar():
	cam_luar = Camera3D.new()
	cam_luar.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam_luar.size = 11.5
	cam_luar.rotation_degrees = Vector3(-34.0, 32.0, 0.0)
	add_child(cam_luar)

func _st(bg: Color, border: Color, rad: int = 12, bw: int = 2, ph: int = 16, pv: int = 8) -> StyleBoxFlat:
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
	ui_layer.layer = 16
	add_child(ui_layer)

	# 1. Prompt Interaksi Bawah Tengah (bisa di-tap / klik!)
	ui_prompt = PanelContainer.new()
	ui_prompt.anchor_left = 0.5
	ui_prompt.anchor_right = 0.5
	ui_prompt.anchor_top = 1.0
	ui_prompt.anchor_bottom = 1.0
	ui_prompt.offset_left = -170
	ui_prompt.offset_right = 170
	ui_prompt.offset_top = -80
	ui_prompt.offset_bottom = -32
	ui_prompt.visible = false
	ui_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui_prompt.add_theme_stylebox_override("panel", _st(Color(0.08, 0.09, 0.14, 0.90), Color(1.0, 0.80, 0.28, 0.90)))
	ui_prompt.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_jalankan_aksi_aktif()
	)
	ui_layer.add_child(ui_prompt)

	lbl_prompt = Label.new()
	lbl_prompt.text = "[E] Keluar Rumah"
	lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_prompt.add_theme_font_size_override("font_size", 16)
	lbl_prompt.add_theme_color_override("font_color", Color(1, 1, 1))
	ui_prompt.add_child(lbl_prompt)

	# 2. Jendela Menu Warkop / RudiTech Store
	win_toko = PanelContainer.new()
	win_toko.anchor_left = 0.5
	win_toko.anchor_right = 0.5
	win_toko.anchor_top = 0.5
	win_toko.anchor_bottom = 0.5
	win_toko.offset_left = -260
	win_toko.offset_right = 260
	win_toko.offset_top = -225
	win_toko.offset_bottom = 225
	win_toko.visible = false
	var ws = _st(Color(0.07, 0.08, 0.13, 0.96), Color(0.32, 0.90, 0.62, 0.85), 16, 2, 18, 14)
	ws.shadow_color = Color(0, 0, 0, 0.65)
	ws.shadow_size = 24
	win_toko.add_theme_stylebox_override("panel", ws)
	ui_layer.add_child(win_toko)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	win_toko.add_child(v)

	var head = HBoxContainer.new()
	v.add_child(head)

	lbl_toko_title = Label.new()
	lbl_toko_title.text = "WARKOP MBAK YANTI"
	lbl_toko_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_toko_title.add_theme_font_size_override("font_size", 17)
	head.add_child(lbl_toko_title)

	lbl_toko_saldo = Label.new()
	lbl_toko_saldo.text = "Rp 50.000"
	lbl_toko_saldo.add_theme_font_size_override("font_size", 13)
	lbl_toko_saldo.add_theme_color_override("font_color", Color(0.45, 1.0, 0.68))
	head.add_child(lbl_toko_saldo)

	var btn_c = Button.new()
	btn_c.text = " ✕ "
	btn_c.add_theme_stylebox_override("normal", _st(Color(0.24, 0.12, 0.16, 0.9), Color(1, 0.35, 0.45, 0.5), 8, 1, 10, 4))
	btn_c.pressed.connect(_tutup_toko)
	head.add_child(btn_c)

	lbl_toko_status = Label.new()
	lbl_toko_status.text = ""
	lbl_toko_status.add_theme_font_size_override("font_size", 12)
	lbl_toko_status.add_theme_color_override("font_color", Color(0.75, 0.85, 0.98))
	v.add_child(lbl_toko_status)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(1, 1, 1, 0.12)
	v.add_child(sep)

	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	box_toko_item = VBoxContainer.new()
	box_toko_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box_toko_item.add_theme_constant_override("separation", 8)
	sc.add_child(box_toko_item)

	# 3. Layar Fade Hitam Transisi Keluar / Masuk Rumah
	fade_rect = ColorRect.new()
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(fade_rect)

	lbl_fade = Label.new()
	lbl_fade.set_anchors_preset(Control.PRESET_CENTER)
	lbl_fade.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lbl_fade.grow_vertical = Control.GROW_DIRECTION_BOTH
	lbl_fade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_fade.add_theme_font_size_override("font_size", 26)
	lbl_fade.add_theme_color_override("font_color", Color(1, 1, 1, 0))
	fade_rect.add_child(lbl_fade)

func _jalankan_aksi_aktif():
	if sedang_transisi or menu_toko_terbuka or aksi_prompt_aktif == "":
		return
	if aksi_prompt_aktif == "keluar":
		_pindah_ke_luar()
	elif aksi_prompt_aktif == "masuk":
		_pindah_ke_dalam()
	elif aksi_prompt_aktif == "warkop":
		_buka_warkop()
	elif aksi_prompt_aktif == "techshop":
		_buka_techshop()
	elif aksi_prompt_aktif == "bakso":
		_buka_bakso()

func _pindah_ke_luar():
	if player == null or di_luar_rumah or sedang_transisi:
		return
	sedang_transisi = true
	ui_prompt.visible = false
	pos_dalam_terakhir = player.global_position
	if "sedang_tidur" in player:
		player.sedang_tidur = true

	lbl_fade.text = "Keluar ke Komplek Rudi..."
	var tw = create_tween().set_parallel(true)
	tw.tween_property(fade_rect, "color:a", 1.0, 0.35)
	tw.tween_property(lbl_fade, "theme_override_colors/font_color:a", 1.0, 0.25)
	await tw.finished

	di_luar_rumah = true
	var rudi = player.get_node_or_null("rudi") as Node3D
	var off_y = -rudi.position.y if rudi != null else 0.95
	player.global_position = pos_pintu_luar + Vector3(0.0, off_y + 0.05, 0.45)
	if rudi != null:
		rudi.rotation.y = 0.0
	if "pakai_batas_kustom" in player:
		player.pakai_batas_kustom = true
		player.batas_kustom = Rect2(OFFSET_LUAR.x - 15.5, OFFSET_LUAR.z - 1.55, 31.0, 11.35)

	cam_luar.global_position = player.global_position + Vector3(7.2, 10.2, 11.4)
	cam_luar.current = true

	var tw2 = create_tween().set_parallel(true)
	tw2.tween_property(lbl_fade, "theme_override_colors/font_color:a", 0.0, 0.25)
	tw2.tween_property(fade_rect, "color:a", 0.0, 0.40)
	await tw2.finished

	if "sedang_tidur" in player:
		player.sedang_tidur = false
	sedang_transisi = false
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()

func _pindah_ke_dalam():
	if player == null or not di_luar_rumah or sedang_transisi:
		return
	sedang_transisi = true
	ui_prompt.visible = false
	if "sedang_tidur" in player:
		player.sedang_tidur = true

	lbl_fade.text = "Masuk ke Kamar Rudi..."
	var tw = create_tween().set_parallel(true)
	tw.tween_property(fade_rect, "color:a", 1.0, 0.35)
	tw.tween_property(lbl_fade, "theme_override_colors/font_color:a", 1.0, 0.25)
	await tw.finished

	di_luar_rumah = false
	if "pakai_batas_kustom" in player:
		player.pakai_batas_kustom = false
	player.global_position = pos_dalam_terakhir
	if cam_utama != null:
		cam_utama.current = true

	var tw2 = create_tween().set_parallel(true)
	tw2.tween_property(lbl_fade, "theme_override_colors/font_color:a", 0.0, 0.25)
	tw2.tween_property(fade_rect, "color:a", 0.0, 0.40)
	await tw2.finished

	if "sedang_tidur" in player:
		player.sedang_tidur = false
	sedang_transisi = false
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()

func masuk_mode_luar_instan(pos_target: Vector3, rot_y: float, pos_dalam_kembali: Vector3):
	if player == null:
		return
	_tutup_toko()
	pos_dalam_terakhir = pos_dalam_kembali
	di_luar_rumah = true
	player.global_position = pos_target
	var rudi = player.get_node_or_null("rudi") as Node3D
	if rudi != null:
		rudi.rotation.y = rot_y
	if "pakai_batas_kustom" in player:
		player.pakai_batas_kustom = true
		player.batas_kustom = Rect2(OFFSET_LUAR.x - 15.5, OFFSET_LUAR.z - 1.55, 31.0, 11.35)
	if cam_luar != null:
		cam_luar.global_position = Vector3(clamp(pos_target.x, OFFSET_LUAR.x - 11.0, OFFSET_LUAR.x + 11.0), 0.0, clamp(pos_target.z, OFFSET_LUAR.z - 0.5, OFFSET_LUAR.z + 6.5)) + Vector3(7.2, 10.2, 11.4)
		cam_luar.current = true

func paksa_tutup():
	_tutup_toko()
	if di_luar_rumah and player != null:
		di_luar_rumah = false
		if "pakai_batas_kustom" in player:
			player.pakai_batas_kustom = false
		player.global_position = pos_dalam_terakhir
		if cam_utama != null:
			cam_utama.current = true

func _tutup_toko():
	if not menu_toko_terbuka:
		return
	menu_toko_terbuka = false
	win_toko.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false

func _tambah_baris_toko(nama: String, desc: String, tombol: String, warna: Color, aksi: Callable):
	var card = PanelContainer.new()
	var cs = _st(Color(0.11, 0.13, 0.20, 1.0), Color(1, 1, 1, 0.10), 10, 1, 12, 10)
	cs.border_width_left = 4
	cs.border_color = warna
	card.add_theme_stylebox_override("panel", cs)
	box_toko_item.add_child(card)

	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	card.add_child(h)

	var tv = VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(tv)

	var l1 = Label.new()
	l1.text = nama
	l1.add_theme_font_size_override("font_size", 14)
	tv.add_child(l1)

	var l2 = Label.new()
	l2.text = desc
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD
	l2.add_theme_font_size_override("font_size", 11)
	l2.add_theme_color_override("font_color", Color(0.72, 0.78, 0.88))
	tv.add_child(l2)

	var b = Button.new()
	b.text = " " + tombol + " "
	b.custom_minimum_size = Vector2(115, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_stylebox_override("normal", _st(warna.darkened(0.35), warna, 8, 1, 8, 4))
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.pressed.connect(aksi)
	h.add_child(b)

func _buka_bakso():
	menu_toko_terbuka = true
	win_toko.visible = true
	ui_prompt.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true

	lbl_toko_title.text = "🍜 BAKSO SOLO MANG UJANG"
	lbl_toko_saldo.text = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
	lbl_toko_status.text = "Makan bakso hangat langsung di gerobak Mang Ujang! Stamina langsung naik."
	for c in box_toko_item.get_children():
		c.queue_free()

	for m in MENU_BAKSO:
		var nm: String = m[0]
		var hrg: int = m[1]
		var stam: int = m[2]
		var desc: String = m[3]
		_tambah_baris_toko(nm, desc, _fmt_rp(hrg), Color(1.0, 0.62, 0.22), func():
			if root_node == null or root_node.uang < hrg:
				_sfx("res://assets/audio/sfx_fail.wav")
				lbl_toko_status.text = "Saldo belum cukup! Butuh " + _fmt_rp(hrg)
				return
			root_node.tambah_uang(-hrg, "Bakso: " + nm)
			root_node.tambah_energi(stam)
			_sfx("res://assets/audio/sfx_notif.wav")
			lbl_toko_saldo.text = _fmt_rp(root_node.uang)
			lbl_toko_status.text = "Mantap! Makan " + nm + " (+" + str(stam) + " Stamina)!"
		)

func _buka_warkop():
	menu_toko_terbuka = true
	win_toko.visible = true
	ui_prompt.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true

	lbl_toko_title.text = "☕ WARKOP MBAK YANTI"
	lbl_toko_saldo.text = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
	lbl_toko_status.text = "Beli langsung di warkop lebih hemat 20%! Item masuk ke Tas Backpack."
	for c in box_toko_item.get_children():
		c.queue_free()

	for m in MENU_WARKOP:
		var nm: String = m[0]
		var hrg: int = m[1]
		var desc: String = m[3]
		var id_it: String = m[4]
		_tambah_baris_toko(nm, desc, _fmt_rp(hrg), Color(0.28, 0.90, 0.56), func():
			if root_node == null or root_node.uang < hrg:
				_sfx("res://assets/audio/sfx_fail.wav")
				lbl_toko_status.text = "Saldo belum cukup! Butuh " + _fmt_rp(hrg)
				return
			root_node.tambah_uang(-hrg, "Warkop: " + nm)
			var tas = root_node.get_node_or_null("TasRudi")
			if tas != null and tas.has_method("tambah_item"):
				tas.tambah_item(id_it, 1)
			_sfx("res://assets/audio/sfx_notif.wav")
			lbl_toko_saldo.text = _fmt_rp(root_node.uang)
			lbl_toko_status.text = "Berhasil beli " + nm + "! Sudah masuk ke Tas."
		)

func _buka_techshop():
	menu_toko_terbuka = true
	win_toko.visible = true
	ui_prompt.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true

	var pc = root_node.get_node_or_null("pc_setup") if root_node != null else null
	lbl_toko_title.text = "💻 RUDITECH STORE"
	lbl_toko_saldo.text = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
	lbl_toko_status.text = "Upgrade gear streaming & beli voucher promosi langsung di toko!"
	for c in box_toko_item.get_children():
		c.queue_free()

	if pc != null and "lv_mic" in pc:
		for g in [
			["Mic Condenser Pro", "mic", pc.lv_mic, "Donasi +25% / Lv", Color(0.25, 0.92, 0.56)],
			["Webcam 4K HDR", "cam", pc.lv_cam, "Subscribers +30% / Lv", Color(1.0, 0.35, 0.68)],
			["Internet Fiber Pro", "net", pc.lv_net, "Penonton +10 / Lv", Color(0.28, 0.82, 1.0)]
		]:
			var nm: String = g[0]
			var jns: String = g[1]
			var lv: int = g[2]
			var ef: String = g[3]
			var wr: Color = g[4]
			var hrg = lv * 45000
			var lbl_btn = "MAX" if lv >= 5 else _fmt_rp(hrg)
			_tambah_baris_toko(nm + " (Lv." + str(lv) + "/5)", ef, lbl_btn, wr, func():
				if lv >= 5:
					return
				if root_node.uang < hrg:
					_sfx("res://assets/audio/sfx_fail.wav")
					lbl_toko_status.text = "Saldo kurang! Butuh " + _fmt_rp(hrg)
					return
				pc._beli_upgrade(jns)
				_buka_techshop()
			)

	_tambah_baris_toko("Voucher Promo Story (+8 Subs)", "Simpan di Tas & pakai kapan saja!", "Rp 15.000", Color(0.82, 0.42, 1.0), func():
		if root_node == null or root_node.uang < 15000:
			_sfx("res://assets/audio/sfx_fail.wav")
			lbl_toko_status.text = "Saldo kurang! Butuh Rp 15.000"
			return
		root_node.tambah_uang(-15000, "RudiTech: Voucher")
		var tas = root_node.get_node_or_null("TasRudi")
		if tas != null and tas.has_method("tambah_item"):
			tas.tambah_item("voucher_promo", 1)
		_sfx("res://assets/audio/sfx_notif.wav")
		lbl_toko_saldo.text = _fmt_rp(root_node.uang)
		lbl_toko_status.text = "Voucher Promo (+8 Subs) masuk ke Tas!"
	)

func _process(delta):
	if player == null:
		return

	# Nyalakan lampu rumah otomatis saat sore menjelang malam hingga pagi (17:30 - 06:00)!
	if root_node != null and "waktu_menit" in root_node:
		var jam_f = fmod(root_node.waktu_menit / 60.0, 24.0)
		var malam = (jam_f >= 17.5 or jam_f < 6.0)
		var nyala = (malam and di_luar_rumah)
		for l in lampu_jalan_list:
			l.light_energy = 3.2 if nyala else 0.0

	# Kamera luar mengikuti Rudi secara mulus sepanjang & selebar jalan perumahan!
	if di_luar_rumah and cam_luar != null and cam_luar.current:
		var target_cam = Vector3(clamp(player.global_position.x, OFFSET_LUAR.x - 11.0, OFFSET_LUAR.x + 11.0), 0.0, clamp(player.global_position.z, OFFSET_LUAR.z - 0.5, OFFSET_LUAR.z + 6.5)) + Vector3(7.2, 10.2, 11.4)
		cam_luar.global_position = cam_luar.global_position.lerp(target_cam, 6.0 * delta)

	if sedang_transisi or menu_toko_terbuka or ("sedang_tidur" in player and player.sedang_tidur):
		ui_prompt.visible = false
		aksi_prompt_aktif = ""
		return

	var pos_p = Vector2(player.global_position.x, player.global_position.z)
	aksi_prompt_aktif = ""

	if not di_luar_rumah:
		if keset_dalam != null:
			var d_k = pos_p.distance_to(Vector2(keset_dalam.global_position.x, keset_dalam.global_position.z))
			if d_k <= JARAK_PINTU:
				aksi_prompt_aktif = "keluar"
				lbl_prompt.text = "[E] Keluar Rumah"
	else:
		if pos_p.distance_to(Vector2(pos_pintu_luar.x, pos_pintu_luar.z)) <= JARAK_TOKO:
			aksi_prompt_aktif = "masuk"
			lbl_prompt.text = "[E] Masuk ke Kamar Rudi"
		elif ada_bakso and pos_p.distance_to(Vector2(pos_bakso.x, pos_bakso.z)) <= JARAK_TOKO:
			aksi_prompt_aktif = "bakso"
			lbl_prompt.text = "[E] Beli Bakso Mang Ujang"

	ui_prompt.visible = (aksi_prompt_aktif != "")

func _unhandled_input(event):
	if player == null or sedang_transisi:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if menu_toko_terbuka:
				_tutup_toko()
			elif aksi_prompt_aktif != "":
				_jalankan_aksi_aktif()
		elif event.keycode == KEY_ESCAPE and menu_toko_terbuka:
			_tutup_toko()
