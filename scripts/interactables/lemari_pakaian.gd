extends Node3D

var jarak_interaksi = 1.5
var menu_terbuka = false
var sedang_transisi = false
var pakai_kacamata = true
var skin_aktif = "res://assets/characters/rudi.glb"

@onready var player = get_parent().get_node_or_null("Player")
@onready var cam_utama = get_parent().get_node_or_null("Camera3D") as Camera3D

var cam_lemari: Camera3D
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
	_buat_kamera_lemari()
	_buat_ui()

func _buat_kamera_lemari():
	cam_lemari = Camera3D.new()
	cam_lemari.top_level = true
	cam_lemari.fov = 52.0
	add_child(cam_lemari)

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
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if not menu_terbuka and not sedang_transisi:
				_buka_menu()
	)

	var style_p = StyleBoxFlat.new()
	style_p.bg_color = Color(1.0, 0.85, 0.24, 1.0)
	style_p.border_color = Color(0.08, 0.08, 0.10, 1.0)
	style_p.set_border_width_all(3)
	style_p.set_corner_radius_all(14)
	style_p.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	style_p.shadow_size = 1
	style_p.shadow_offset = Vector2(4, 4)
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
	lbl_p.add_theme_font_size_override("font_size", 16)
	lbl_p.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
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

func _buka_menu():
	if menu_terbuka or sedang_transisi or player == null:
		return
	menu_terbuka = true
	sedang_transisi = true
	ui_prompt.visible = false
	if "sedang_tidur" in player:
		player.sedang_tidur = true

	# Arahkan Rudi menghadap depan lemari/kamera & posisikan kamera full-body dari kepala sampai kaki!
	# (Rudi berskala 1.5x -> tinggi total ~2.6m, jadi fokus di kaki+1.40m dan jarak 4.5m!)
	var rudi = player.get_node_or_null("rudi")
	var basis_depan = global_transform.basis.z.normalized()
	var basis_kanan = global_transform.basis.x.normalized()
	var kaki_y = player.global_position.y + (rudi.position.y if rudi != null else -0.95)
	var pos_fokus = Vector3(player.global_position.x, kaki_y + 1.40, player.global_position.z) + basis_kanan * 0.65
	var pos_depan = pos_fokus + basis_depan * 4.5 + Vector3(0.0, 0.25, 0.0)
	if rudi != null:
		var arah_cam = pos_depan - player.global_position
		rudi.rotation.y = atan2(arah_cam.x, arah_cam.z)

	if cam_lemari != null and cam_utama != null:
		var tf_tujuan = Transform3D(Basis(), pos_depan).looking_at(pos_fokus, Vector3.UP)
		var pos_awal = pos_fokus + basis_depan * 7.0 + basis_kanan * 2.2 + Vector3(0.0, 2.2, 0.0)
		cam_lemari.global_transform = Transform3D(Basis(), pos_awal).looking_at(pos_fokus, Vector3.UP)
		cam_lemari.current = true

		ui_menu.modulate.a = 0.0
		ui_menu.visible = true
		var tw = create_tween().set_parallel(true)
		tw.tween_property(cam_lemari, "global_position", tf_tujuan.origin, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(cam_lemari, "global_basis", tf_tujuan.basis, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(ui_menu, "modulate:a", 1.0, 0.25).set_delay(0.22)
		await tw.finished
	else:
		ui_menu.modulate.a = 1.0
		ui_menu.visible = true

	sedang_transisi = false

func paksa_tutup():
	menu_terbuka = false
	sedang_transisi = false
	ui_menu.visible = false
	if cam_utama != null:
		cam_utama.current = true
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false

func _tutup_menu():
	if not menu_terbuka or sedang_transisi:
		return
	sedang_transisi = true

	if cam_lemari != null and cam_utama != null and cam_lemari.current:
		var basis_depan = global_transform.basis.z.normalized()
		var basis_kanan = global_transform.basis.x.normalized()
		var rudi = player.get_node_or_null("rudi") if player != null else null
		var kaki_y = (player.global_position.y + (rudi.position.y if rudi != null else -0.95)) if player != null else 0.0
		var pos_fokus = Vector3(player.global_position.x, kaki_y + 1.40, player.global_position.z) + basis_kanan * 0.65 if player != null else global_position
		var pos_balik = pos_fokus + basis_depan * 7.0 + basis_kanan * 2.2 + Vector3(0.0, 2.2, 0.0)
		var tf_balik = Transform3D(Basis(), pos_balik).looking_at(pos_fokus, Vector3.UP)
		var tw = create_tween().set_parallel(true)
		tw.tween_property(ui_menu, "modulate:a", 0.0, 0.18)
		tw.tween_property(cam_lemari, "global_position", tf_balik.origin, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(cam_lemari, "global_basis", tf_balik.basis, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await tw.finished
		cam_utama.current = true

	ui_menu.visible = false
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
	var pos_l = Vector2(global_position.x, global_position.z)
	ui_prompt.visible = pos_p.distance_to(pos_l) <= jarak_interaksi

func _unhandled_input(event):
	if player == null or sedang_transisi:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if menu_terbuka:
				_tutup_menu()
				return
			var pos_p = Vector2(player.global_position.x, player.global_position.z)
			var pos_l = Vector2(global_position.x, global_position.z)
			if pos_p.distance_to(pos_l) <= jarak_interaksi:
				_buka_menu()
		elif event.keycode == KEY_ESCAPE and menu_terbuka:
			_tutup_menu()
