extends Node3D

var jarak_interaksi = 1.5
var menu_terbuka = false
var pakai_kacamata = true
var skin_aktif = "res://assets/characters/rudi.glb"

@onready var player = get_parent().get_node_or_null("Player")

var ui_layer: CanvasLayer
var ui_prompt: PanelContainer
var ui_menu: PanelContainer
var btn_kacamata: Button

# Simpan library animasi (Walking, anim_tidur, dll) dari rudi awal agar selalu terbawa saat ganti baju!
var saved_libraries: Dictionary = {}

const DAFTAR_SKIN = [
	["Kemeja Putih (Asli)", "res://assets/characters/rudi.glb"],
	["Baju Santai", "res://assets/int_rumah/skin/baju_santai.glb"],
	["Baju Nikahan", "res://assets/int_rumah/skin/baju_nikahan.glb"]
]

func _ready():
	_simpan_library_animasi()
	_buat_ui()

func _simpan_library_animasi():
	if player == null:
		return
	var anim = player.get_node_or_null("rudi/AnimationPlayer") as AnimationPlayer
	if anim == null:
		return
	for lib_name in anim.get_animation_library_list():
		if lib_name != "":
			saved_libraries[lib_name] = anim.get_animation_library(lib_name)

func _buat_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 12
	add_child(ui_layer)

	# 1. Prompt [E] Ganti Pakaian di bawah tengah layar
	ui_prompt = PanelContainer.new()
	ui_prompt.anchor_left = 0.5
	ui_prompt.anchor_right = 0.5
	ui_prompt.anchor_top = 1.0
	ui_prompt.anchor_bottom = 1.0
	ui_prompt.offset_left = -140
	ui_prompt.offset_right = 140
	ui_prompt.offset_top = -188
	ui_prompt.offset_bottom = -140
	ui_prompt.visible = false
	ui_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui_prompt.gui_input.connect(func(ev):
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed):
			if not menu_terbuka:
				menu_terbuka = true
				ui_menu.visible = true
				if player != null and "sedang_tidur" in player:
					player.sedang_tidur = true
	)

	var style_p = StyleBoxFlat.new()
	style_p.bg_color = Color(0.08, 0.09, 0.14, 0.85)
	style_p.border_color = Color(0.95, 0.45, 0.95, 0.85)
	style_p.set_border_width_all(2)
	style_p.set_corner_radius_all(12)
	style_p.content_margin_left = 18
	style_p.content_margin_right = 18
	style_p.content_margin_top = 8
	style_p.content_margin_bottom = 8
	ui_prompt.add_theme_stylebox_override("panel", style_p)
	ui_layer.add_child(ui_prompt)

	var lbl_p = Label.new()
	lbl_p.text = "[E] Ganti Pakaian"
	lbl_p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_p.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_p.add_theme_font_size_override("font_size", 18)
	lbl_p.add_theme_color_override("font_color", Color(1, 1, 1))
	ui_prompt.add_child(lbl_p)

	# 2. Panel Menu Lemari Pakaian di sisi kanan layar
	ui_menu = PanelContainer.new()
	ui_menu.anchor_left = 1.0
	ui_menu.anchor_right = 1.0
	ui_menu.anchor_top = 0.5
	ui_menu.anchor_bottom = 0.5
	ui_menu.offset_left = -300
	ui_menu.offset_right = -24
	ui_menu.offset_top = -170
	ui_menu.offset_bottom = 170
	ui_menu.visible = false

	var style_m = StyleBoxFlat.new()
	style_m.bg_color = Color(0.08, 0.09, 0.14, 0.93)
	style_m.border_color = Color(0.85, 0.45, 1.0, 0.9)
	style_m.set_border_width_all(2)
	style_m.set_corner_radius_all(14)
	style_m.content_margin_left = 18
	style_m.content_margin_right = 18
	style_m.content_margin_top = 16
	style_m.content_margin_bottom = 16
	ui_menu.add_theme_stylebox_override("panel", style_m)
	ui_layer.add_child(ui_menu)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	ui_menu.add_child(vbox)

	var judul = Label.new()
	judul.text = "LEMARI PAKAIAN"
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_font_size_override("font_size", 20)
	judul.add_theme_color_override("font_color", Color(0.95, 0.75, 1.0))
	vbox.add_child(judul)

	var lbl_sub = Label.new()
	lbl_sub.text = "Pilih Pakaian:"
	lbl_sub.add_theme_font_size_override("font_size", 15)
	vbox.add_child(lbl_sub)

	for item in DAFTAR_SKIN:
		var btn = Button.new()
		btn.text = item[0]
		btn.custom_minimum_size = Vector2(0, 38)
		var path_glb: String = item[1]
		btn.pressed.connect(func(): _ganti_skin(path_glb))
		vbox.add_child(btn)

	# Toggle Kacamata
	btn_kacamata = Button.new()
	btn_kacamata.text = "Kacamata: PAKAI"
	btn_kacamata.custom_minimum_size = Vector2(0, 34)
	btn_kacamata.pressed.connect(_toggle_kacamata)
	vbox.add_child(btn_kacamata)

	# Tombol Selesai
	var btn_tutup = Button.new()
	btn_tutup.text = "Selesai [E]"
	btn_tutup.custom_minimum_size = Vector2(0, 36)
	btn_tutup.pressed.connect(_tutup_menu)
	vbox.add_child(btn_tutup)

func _ganti_skin(path_glb: String):
	if player == null or path_glb == skin_aktif:
		return
	var scene = load(path_glb) as PackedScene
	if scene == null:
		push_warning("Gagal memuat skin: " + path_glb)
		return

	var rudi_lama = player.get_node_or_null("rudi")
	if rudi_lama == null:
		return

	# Simpan transform & nama posisi dari rudi lama
	var tf_lama = rudi_lama.transform

	# Buat model karakter baru
	var rudi_baru = scene.instantiate()
	rudi_baru.transform = tf_lama

	# Hapus model lama lalu pasang model baru dengan nama "rudi"
	rudi_lama.name = "rudi_old"
	rudi_lama.queue_free()
	rudi_baru.name = "rudi"
	player.add_child(rudi_baru)

	# Pindahkan semua AnimationLibrary (Walking, anim_tidur, dll) ke model baru!
	var anim_baru = rudi_baru.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim_baru != null:
		for lib_name in saved_libraries.keys():
			if not anim_baru.has_animation_library(lib_name):
				anim_baru.add_animation_library(lib_name, saved_libraries[lib_name])
		if "anim" in player:
			player.anim = anim_baru
		if anim_baru.has_animation("IdleV4_2(maya_head)"):
			anim_baru.play("IdleV4_2(maya_head)")

	skin_aktif = path_glb
	_terapkan_kacamata()

func _terapkan_kacamata():
	if player == null:
		return
	var g0 = player.find_child("avaturn_glasses_0", true, false)
	var g1 = player.find_child("avaturn_glasses_1", true, false)
	if g0 != null: g0.visible = pakai_kacamata
	if g1 != null: g1.visible = pakai_kacamata

func _toggle_kacamata():
	pakai_kacamata = !pakai_kacamata
	_terapkan_kacamata()
	btn_kacamata.text = "Kacamata: PAKAI" if pakai_kacamata else "Kacamata: LEPAS"

func _tutup_menu():
	menu_terbuka = false
	ui_menu.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false

func _process(_delta):
	if player == null:
		return
	if menu_terbuka:
		ui_prompt.visible = false
		return

	var pos_p = Vector2(player.global_position.x, player.global_position.z)
	var pos_l = Vector2(global_position.x, global_position.z)
	ui_prompt.visible = pos_p.distance_to(pos_l) <= jarak_interaksi

func _unhandled_input(event):
	if player == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if menu_terbuka:
				_tutup_menu()
				return
			var pos_p = Vector2(player.global_position.x, player.global_position.z)
			var pos_l = Vector2(global_position.x, global_position.z)
			if pos_p.distance_to(pos_l) <= jarak_interaksi:
				menu_terbuka = true
				ui_menu.visible = true
				if "sedang_tidur" in player:
					player.sedang_tidur = true
		elif event.keycode == KEY_ESCAPE and menu_terbuka:
			_tutup_menu()
