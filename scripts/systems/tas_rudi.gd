extends Node

# ==========================================================
# TAS BACKPACK RUDI - Sistem Inventaris & Item Siap Pakai
# ==========================================================

var tas_terbuka = false

# Daftar katalog item yang bisa masuk ke Tas
const KATALOG_ITEM = {
	"kopi_susu": {
		"nama": "Kopi Susu Gula Aren",
		"ikon": "☕",
		"warna": Color(0.76, 0.50, 0.28),
		"desc": "+20 Stamina, +35 Haus, +10 Mood. Cocok pas live!",
		"jenis": "stamina",
		"nilai": 20, "lapar": 5, "haus": 35, "mood": 10
	},
	"mie_instan": {
		"nama": "Mie Instan + Telor",
		"ikon": "🍜",
		"warna": Color(0.98, 0.70, 0.24),
		"desc": "+28 Stamina, +45 Lapar, +8 Mood. Wajib buat anak kos!",
		"jenis": "stamina",
		"nilai": 28, "lapar": 45, "haus": 10, "mood": 8
	},
	"nasi_goreng": {
		"nama": "Nasi Goreng Spesial",
		"ikon": "🍛",
		"warna": Color(0.95, 0.42, 0.28),
		"desc": "+42 Stamina, +60 Lapar, +12 Mood. Kenyang sampai subuh!",
		"jenis": "stamina",
		"nilai": 42, "lapar": 60, "haus": 5, "mood": 12
	},
	"energy_rgb": {
		"nama": "Energy Drink RGB",
		"ikon": "⚡",
		"warna": Color(0.28, 0.88, 1.0),
		"desc": "+58 Stamina, +40 Haus, +14 Mood. Ngebut maraton stream!",
		"jenis": "stamina",
		"nilai": 58, "lapar": 0, "haus": 40, "mood": 14
	},
	"voucher_promo": {
		"nama": "Voucher Promo Story",
		"ikon": "🎫",
		"warna": Color(0.88, 0.36, 1.0),
		"desc": "Aktifkan untuk langsung dapat +8 Subscribers!",
		"jenis": "subs",
		"nilai": 8
	},
	"kunci_kamar": {
		"nama": "Kunci Kamar Rudi",
		"ikon": "🔑",
		"warna": Color(0.95, 0.82, 0.32),
		"desc": "Barang bawaan wajib. Tidak bisa dibuang.",
		"jenis": "kunci",
		"nilai": 0
	},
	"bakso_biasa": {
		"nama": "Bakso Biasa (Bungkus)",
		"ikon": "🍜",
		"gambar": "res://assets/ui/menu_bakso/bakso_biasa.jpg",
		"warna": Color(1.0, 0.62, 0.22),
		"desc": "+32 Stamina, +45 Lapar, +15 Haus, +10 Mood.",
		"jenis": "stamina",
		"nilai": 32, "lapar": 45, "haus": 15, "mood": 10
	},
	"bakso_urat": {
		"nama": "Bakso Urat Jumbo (Bungkus)",
		"ikon": "🍜",
		"gambar": "res://assets/ui/menu_bakso/bakso_urat.jpg",
		"warna": Color(0.96, 0.45, 0.18),
		"desc": "+50 Stamina, +60 Lapar, +15 Haus, +14 Mood.",
		"jenis": "stamina",
		"nilai": 50, "lapar": 60, "haus": 15, "mood": 14
	},
	"mie_ayam_bakso": {
		"nama": "Mie Ayam Bakso (Bungkus)",
		"ikon": "🍲",
		"gambar": "res://assets/ui/menu_bakso/mie_ayam_bakso.jpg",
		"warna": Color(0.95, 0.72, 0.22),
		"desc": "+60 Stamina, +70 Lapar, +15 Haus, +16 Mood.",
		"jenis": "stamina",
		"nilai": 60, "lapar": 70, "haus": 15, "mood": 16
	},
	"es_teh_ipit": {
		"nama": "Es Teh Manis Mas Ipit",
		"ikon": "🧋",
		"gambar": "res://assets/ui/menu_bakso/es_teh_manis.jpg",
		"warna": Color(0.78, 0.52, 0.22),
		"desc": "+15 Stamina, +50 Haus, +10 Mood. Segar banget!",
		"jenis": "stamina",
		"nilai": 15, "lapar": 0, "haus": 50, "mood": 10
	}
}

# Isi tas awal (otomatis tersimpan di Save Slot!)
var isi_tas: Dictionary = {
	"kopi_susu": 1,
	"mie_instan": 1,
	"kunci_kamar": 1
}

var root_node: Node
var player_node: Node
var pc_node: Node
var sfx: AudioStreamPlayer

var ui_layer: CanvasLayer
var btn_tas: Button
var lbl_badge_qty: Label
var win_tas: PanelContainer
var grid_item: VBoxContainer
var lbl_status_tas: Label

func _ready():
	root_node = get_parent()
	player_node = root_node.get_node_or_null("Player")
	pc_node = root_node.get_node_or_null("pc_setup")
	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -5.0
	add_child(sfx)
	_buat_ui()
	_update_badge()

func _sfx(path: String):
	var st = load(path)
	if st != null:
		sfx.stream = st
		sfx.play()

func _st(bg: Color, _border: Color = Color(0.08, 0.08, 0.10, 1.0), rad: int = 12, bw: int = 3, ph: int = 12, pv: int = 8) -> StyleBoxFlat:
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

func _buat_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 17
	add_child(ui_layer)

	# 1. Tombol Ikon Tas Backpack di sebelah kiri tombol HP (pojok kanan bawah, tanpa teks!)
	btn_tas = Button.new()
	btn_tas.text = ""
	btn_tas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_tas.anchor_left = 1.0
	btn_tas.anchor_right = 1.0
	btn_tas.anchor_top = 1.0
	btn_tas.anchor_bottom = 1.0
	btn_tas.offset_left = -168
	btn_tas.offset_right = -100
	btn_tas.offset_top = -90
	btn_tas.offset_bottom = -22
	btn_tas.add_theme_stylebox_override("normal", _st(Color(0.22, 0.74, 0.97, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 8, 8))
	btn_tas.add_theme_stylebox_override("hover", _st(Color(0.38, 0.82, 1.0, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 8, 8))
	btn_tas.add_theme_stylebox_override("pressed", _st(Color(0.18, 0.65, 0.90, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 8, 8))
	btn_tas.pressed.connect(toggle_tas)
	ui_layer.add_child(btn_tas)

	var ico = TextureRect.new()
	ico.set_anchors_preset(Control.PRESET_FULL_RECT)
	ico.offset_left = 8
	ico.offset_right = -8
	ico.offset_top = 6
	ico.offset_bottom = -6
	ico.texture = load("res://assets/ui/icon_tas.png")
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_tas.add_child(ico)

	# Badge angka kecil jumlah total barang di pojok kanan atas tombol tas
	var badge_p = PanelContainer.new()
	badge_p.position = Vector2(44, -6)
	badge_p.custom_minimum_size = Vector2(24, 24)
	badge_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_p.add_theme_stylebox_override("panel", _st(Color(1.0, 0.35, 0.37, 1.0), Color(0.08, 0.08, 0.10, 1.0), 12, 2, 4, 1))
	btn_tas.add_child(badge_p)

	lbl_badge_qty = Label.new()
	lbl_badge_qty.text = "3"
	lbl_badge_qty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_badge_qty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_badge_qty.add_theme_font_size_override("font_size", 11)
	lbl_badge_qty.add_theme_color_override("font_color", Color(1, 1, 1))
	lbl_badge_qty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_p.add_child(lbl_badge_qty)

	# 2. Jendela Tas Backpack Modern di Tengah Layar
	win_tas = PanelContainer.new()
	win_tas.anchor_left = 0.5
	win_tas.anchor_right = 0.5
	win_tas.anchor_top = 0.5
	win_tas.anchor_bottom = 0.5
	win_tas.offset_left = -245
	win_tas.offset_right = 245
	win_tas.offset_top = -215
	win_tas.offset_bottom = 215
	win_tas.visible = false
	var ws = _st(Color(1.0, 0.992, 0.949, 1.0), Color(0.08, 0.08, 0.10, 1.0), 18, 3, 18, 14)
	win_tas.add_theme_stylebox_override("panel", ws)
	ui_layer.add_child(win_tas)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	win_tas.add_child(v)

	# Header Tas (Ikon Tas + Judul + Close ✕)
	var head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	v.add_child(head)

	var h_ico = TextureRect.new()
	h_ico.texture = load("res://assets/ui/icon_tas.png")
	h_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	h_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h_ico.custom_minimum_size = Vector2(28, 28)
	head.add_child(h_ico)

	var h_title = Label.new()
	h_title.text = "TAS BACKPACK RUDI"
	h_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_title.add_theme_font_size_override("font_size", 17)
	h_title.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	head.add_child(h_title)

	var btn_close = Button.new()
	btn_close.text = " ✕ "
	btn_close.add_theme_stylebox_override("normal", _st(Color(1.0, 0.35, 0.37, 1.0), Color(0.08, 0.08, 0.10, 1.0), 8, 2, 10, 4))
	btn_close.add_theme_stylebox_override("hover", _st(Color(1.0, 0.45, 0.47, 1.0), Color(0.08, 0.08, 0.10, 1.0), 8, 2, 10, 4))
	btn_close.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_close.pressed.connect(paksa_tutup)
	head.add_child(btn_close)

	lbl_status_tas = Label.new()
	lbl_status_tas.text = "Beli makanan di GoMakan atau voucher di BelanjaIn untuk mengisi tas!"
	lbl_status_tas.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_status_tas.add_theme_font_size_override("font_size", 12)
	lbl_status_tas.add_theme_color_override("font_color", Color(0.68, 0.80, 0.95))
	v.add_child(lbl_status_tas)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(1, 1, 1, 0.12)
	v.add_child(sep)

	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	grid_item = VBoxContainer.new()
	grid_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_item.add_theme_constant_override("separation", 8)
	sc.add_child(grid_item)

func tambah_item(id_item: String, jumlah: int = 1):
	if not KATALOG_ITEM.has(id_item):
		return
	isi_tas[id_item] = int(isi_tas.get(id_item, 0)) + jumlah
	_update_badge()
	if tas_terbuka:
		_bangun_daftar_item()
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()

func _update_badge():
	var total = 0
	for k in isi_tas.keys():
		total += int(isi_tas[k])
	if lbl_badge_qty != null:
		lbl_badge_qty.text = str(total)

func _bangun_daftar_item():
	for c in grid_item.get_children():
		c.queue_free()

	var ada = false
	for id_item in isi_tas.keys():
		var qty = int(isi_tas[id_item])
		if qty <= 0 or not KATALOG_ITEM.has(id_item):
			continue
		ada = true
		var info = KATALOG_ITEM[id_item]
		var card = PanelContainer.new()
		var cs = _st(Color(1.0, 0.973, 0.84, 1.0), Color(0.08, 0.08, 0.10, 1.0), 12, 2, 12, 10)
		card.add_theme_stylebox_override("panel", cs)
		grid_item.add_child(card)

		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		card.add_child(h)

		var badge = PanelContainer.new()
		badge.custom_minimum_size = Vector2(46, 46)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		badge.add_theme_stylebox_override("panel", _st(info["warna"].darkened(0.55), info["warna"], 10, 1, 0, 0))
		h.add_child(badge)

		var tex_item: Texture2D = null
		if info.has("gambar"):
			tex_item = load(info["gambar"]) as Texture2D
		if tex_item != null:
			var tr = TextureRect.new()
			tr.texture = tex_item
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr.custom_minimum_size = Vector2(46, 46)
			badge.add_child(tr)
		else:
			var li = Label.new()
			li.text = info["ikon"]
			li.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			li.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			li.add_theme_font_size_override("font_size", 22)
			badge.add_child(li)

		var tv = VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 2)
		h.add_child(tv)

		var ln = Label.new()
		ln.text = info["nama"] + "  (x" + str(qty) + ")"
		ln.add_theme_font_size_override("font_size", 14)
		ln.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
		tv.add_child(ln)

		var ld = Label.new()
		ld.text = info["desc"]
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD
		ld.add_theme_font_size_override("font_size", 11)
		ld.add_theme_color_override("font_color", Color(0.28, 0.30, 0.36))
		tv.add_child(ld)

		if info["jenis"] != "kunci":
			var b_use = Button.new()
			b_use.text = " Pakai "
			b_use.custom_minimum_size = Vector2(72, 34)
			b_use.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			b_use.add_theme_stylebox_override("normal", _st(Color(0.29, 0.87, 0.50, 1.0), Color(0.08, 0.08, 0.10, 1.0), 10, 2, 10, 4))
			b_use.add_theme_stylebox_override("hover", _st(Color(0.45, 0.94, 0.62, 1.0), Color(0.08, 0.08, 0.10, 1.0), 10, 2, 10, 4))
			b_use.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
			b_use.add_theme_color_override("font_color", Color(1, 1, 1))
			var item_k: String = id_item
			b_use.pressed.connect(func(): _pakai_item(item_k))
			h.add_child(b_use)

	if not ada:
		var le = Label.new()
		le.text = "Tas masih kosong."
		le.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		le.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
		grid_item.add_child(le)

func _pakai_item(id_item: String):
	var qty = int(isi_tas.get(id_item, 0))
	if qty <= 0 or not KATALOG_ITEM.has(id_item):
		return
	var info = KATALOG_ITEM[id_item]
	if info["jenis"] == "stamina":
		var penuh_semua = (
			root_node != null and "energi" in root_node and "max_energi" in root_node and root_node.energi >= root_node.max_energi
			and ("lapar" not in root_node or root_node.lapar >= 99.0)
			and ("haus" not in root_node or root_node.haus >= 99.0)
			and ("mood" not in root_node or root_node.mood >= 99.0)
		)
		if penuh_semua:
			lbl_status_tas.text = "Stamina, Kenyang, Segar & Mood sudah penuh semua!"
			_sfx("res://assets/audio/sfx_fail.wav")
			return
		isi_tas[id_item] = qty - 1
		if root_node != null:
			if root_node.has_method("tambah_energi"):
				root_node.tambah_energi(int(info["nilai"]))
			if info.has("lapar") and float(info["lapar"]) > 0.0 and root_node.has_method("tambah_lapar"):
				root_node.tambah_lapar(float(info["lapar"]))
			if info.has("haus") and float(info["haus"]) > 0.0 and root_node.has_method("tambah_haus"):
				root_node.tambah_haus(float(info["haus"]))
			if info.has("mood") and float(info["mood"]) > 0.0 and root_node.has_method("tambah_mood"):
				root_node.tambah_mood(float(info["mood"]))
		lbl_status_tas.text = "Mantap! Pakai " + info["nama"] + " (Stamina, Lapar/Haus & Mood pulih!)"
		_sfx("res://assets/audio/sfx_notif.wav")
	elif info["jenis"] == "subs":
		isi_tas[id_item] = qty - 1
		if root_node != null and root_node.has_method("tambah_subs"):
			root_node.tambah_subs(int(info["nilai"]))
		lbl_status_tas.text = "Voucher aktif! +" + str(info["nilai"]) + " Subscribers!"
		_sfx("res://assets/audio/sfx_notif.wav")

	if int(isi_tas[id_item]) <= 0:
		isi_tas.erase(id_item)
	_update_badge()
	_bangun_daftar_item()
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()

func toggle_tas():
	if tas_terbuka:
		paksa_tutup()
		return
	# Tutup HP jika sedang terbuka
	var hp = root_node.get_node_or_null("HpRudi") if root_node != null else null
	if hp != null and "hp_terbuka" in hp and hp.hp_terbuka and hp.has_method("paksa_tutup"):
		hp.paksa_tutup()

	tas_terbuka = true
	_bangun_daftar_item()
	win_tas.visible = true
	if player_node != null and "sedang_tidur" in player_node:
		player_node.sedang_tidur = true

func paksa_tutup():
	if not tas_terbuka:
		return
	tas_terbuka = false
	win_tas.visible = false
	if player_node != null and "sedang_tidur" in player_node:
		player_node.sedang_tidur = false

func _process(_delta):
	if root_node == null:
		return
	var sembunyi = (pc_node != null and "menu_terbuka" in pc_node and pc_node.menu_terbuka)
	var mm = root_node.get_node_or_null("MainMenu")
	if mm != null and "menu_terbuka" in mm and mm.menu_terbuka:
		sembunyi = true
	if root_node.get_node_or_null("SplashIntro") != null:
		sembunyi = true
	var hp = root_node.get_node_or_null("HpRudi")
	if hp != null and "hp_terbuka" in hp and hp.hp_terbuka:
		sembunyi = true

	if sembunyi:
		if tas_terbuka:
			paksa_tutup()
		btn_tas.visible = false
	else:
		btn_tas.visible = true

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and tas_terbuka:
			paksa_tutup()
			get_viewport().set_input_as_handled()
