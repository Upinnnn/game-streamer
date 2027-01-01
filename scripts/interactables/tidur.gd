extends Node3D

var hari = 1
var jarak_interaksi = 2.0
var sedang_proses = false

@onready var player = get_parent().get_node_or_null("Player")
@onready var saklar = get_parent().get_node_or_null("saklar_lampu")

var ui_layer: CanvasLayer
var ui_prompt: PanelContainer
var lbl_prompt: Label
var style_prompt: StyleBoxFlat
var label_hari: Label
var fade_rect: ColorRect
var label_transisi: Label
var label_zzz: Label3D

func _ready():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	# 1. Penunjuk Hari lama disembunyikan otomatis kalau game_hud.gd sudah terpasang di Node3D
	var root = get_parent()
	if not root.has_method("lanjut_hari"):
		var panel_hari = PanelContainer.new()
		panel_hari.position = Vector2(20, 20)
		var style_hari = StyleBoxFlat.new()
		style_hari.bg_color = Color(0.08, 0.09, 0.14, 0.82)
		style_hari.border_color = Color(1.0, 0.82, 0.35, 0.85)
		style_hari.set_border_width_all(2)
		style_hari.set_corner_radius_all(10)
		style_hari.content_margin_left = 16
		style_hari.content_margin_right = 16
		style_hari.content_margin_top = 6
		style_hari.content_margin_bottom = 6
		panel_hari.add_theme_stylebox_override("panel", style_hari)
		ui_layer.add_child(panel_hari)

		label_hari = Label.new()
		label_hari.text = "Hari 1"
		label_hari.add_theme_font_size_override("font_size", 20)
		label_hari.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
		panel_hari.add_child(label_hari)

	# 2. Prompt interaksi [E] Tidur di bawah tengah layar
	ui_prompt = PanelContainer.new()
	ui_prompt.anchor_left = 0.5
	ui_prompt.anchor_right = 0.5
	ui_prompt.anchor_top = 1.0
	ui_prompt.anchor_bottom = 1.0
	ui_prompt.offset_left = -150
	ui_prompt.offset_right = 150
	ui_prompt.offset_top = -135
	ui_prompt.offset_bottom = -88
	ui_prompt.visible = false
	ui_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui_prompt.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if not sedang_proses and _boleh_tidur_sekarang() and not _lampu_masih_nyala():
				mulai_tidur()
	)

	style_prompt = StyleBoxFlat.new()
	style_prompt.bg_color = Color(1.0, 0.85, 0.24, 1.0)
	style_prompt.border_color = Color(0.08, 0.08, 0.10, 1.0)
	style_prompt.set_border_width_all(3)
	style_prompt.set_corner_radius_all(14)
	style_prompt.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	style_prompt.shadow_size = 1
	style_prompt.shadow_offset = Vector2(4, 4)
	style_prompt.content_margin_left = 18
	style_prompt.content_margin_right = 18
	style_prompt.content_margin_top = 8
	style_prompt.content_margin_bottom = 8
	ui_prompt.add_theme_stylebox_override("panel", style_prompt)
	ui_layer.add_child(ui_prompt)

	lbl_prompt = Label.new()
	lbl_prompt.text = "[E] Tidur (Ganti Hari)"
	lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_prompt.add_theme_font_size_override("font_size", 16)
	lbl_prompt.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	ui_prompt.add_child(lbl_prompt)

	# 3. Layar Fade Hitam + Teks "Hari X - Selamat Pagi!"
	fade_rect = ColorRect.new()
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(fade_rect)

	label_transisi = Label.new()
	label_transisi.set_anchors_preset(Control.PRESET_CENTER)
	label_transisi.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label_transisi.grow_vertical = Control.GROW_DIRECTION_BOTH
	label_transisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_transisi.add_theme_font_size_override("font_size", 36)
	label_transisi.add_theme_color_override("font_color", Color(1, 1, 1, 0))
	fade_rect.add_child(label_transisi)

	# 4. Teks "Zzz..." kecil dan lembut melayang di atas bantal
	label_zzz = Label3D.new()
	label_zzz.text = "Zzz..."
	label_zzz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label_zzz.font_size = 28
	label_zzz.outline_size = 6
	label_zzz.modulate = Color(0.85, 0.92, 1.0)
	label_zzz.visible = false
	add_child(label_zzz)

func _is_kasur_modern() -> bool:
	return find_child("KasurModern", true, false) != null

func _get_tengah_kasur() -> Vector3:
	if _is_kasur_modern():
		return to_global(Vector3(0.0, 0.55, 0.0))
	return to_global(Vector3(-0.66, 0.28, 0.52))

func _cari_anim_tidur(anim: AnimationPlayer) -> String:
	for nama in anim.get_animation_list():
		if "tidur" in nama.to_lower() or "sleep" in nama.to_lower() or "laying" in nama.to_lower():
			return nama
	return ""

func _lampu_masih_nyala() -> bool:
	return saklar != null and "lampu_nyala" in saklar and saklar.lampu_nyala

func _boleh_tidur_sekarang() -> bool:
	var root = get_parent()
	if root != null and root.has_method("boleh_tidur"):
		return root.boleh_tidur()
	return true

func _process(_delta):
	if player == null or sedang_proses:
		ui_prompt.visible = false
		return

	var tengah = _get_tengah_kasur()
	var d = Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(tengah.x, tengah.z))
	ui_prompt.visible = d <= jarak_interaksi
	if ui_prompt.visible:
		if not _boleh_tidur_sekarang():
			lbl_prompt.text = "Belum waktunya tidur! (22:00 - 04:00)"
			style_prompt.border_color = Color(0.55, 0.62, 0.78, 0.85)
		elif _lampu_masih_nyala():
			lbl_prompt.text = "Matikan lampu dulu untuk tidur!"
			style_prompt.border_color = Color(1.0, 0.55, 0.25, 0.9)
		else:
			lbl_prompt.text = "[E] Tidur (Bangun +7 Jam)"
			style_prompt.border_color = Color(0.75, 0.55, 1.0, 0.85)

func _unhandled_input(event):
	if player == null or sedang_proses:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		var tengah = _get_tengah_kasur()
		var d = Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(tengah.x, tengah.z))
		if d <= jarak_interaksi and _boleh_tidur_sekarang() and not _lampu_masih_nyala():
			mulai_tidur()

func _tutup_semua_menu_lain():
	var root = get_parent()
	if root == null:
		return
	for nama_node in ["pc_setup", "lemari_led", "kalender_dinding", "HpRudi", "TasRudi", "SofaGaming", "AreaLuar"]:
		var n = root.get_node_or_null(nama_node)
		if n != null and n.has_method("paksa_tutup"):
			n.paksa_tutup()
		elif n != null and n.has_method("_tutup_menu"):
			n._tutup_menu()

func auto_tidur_di_tempat():
	if sedang_proses or player == null:
		return
	sedang_proses = true
	ui_prompt.visible = false
	_tutup_semua_menu_lain()
	player.sedang_tidur = true

	var root = get_parent()
	if root != null and "waktu_jalan" in root:
		root.waktu_jalan = false

	# Pingsan / ketiduran langsung di tempat pada jam 04:00!
	label_transisi.text = "04:00 Pagi...\nKamu ketiduran di tempat!"
	label_transisi.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45, 0.0))
	var tw_out = create_tween()
	tw_out.tween_property(fade_rect, "color:a", 1.0, 0.8)
	tw_out.tween_property(label_transisi, "theme_override_colors/font_color:a", 1.0, 0.5)
	await tw_out.finished

	await get_tree().create_timer(1.1).timeout

	var info = {"teks_bangun": "11:00", "kesiangan": true}
	if root != null and root.has_method("proses_tidur_dan_bangun"):
		info = root.proses_tidur_dan_bangun()
		hari = root.hari

	var teks_tgl = root.get_teks_tanggal() if (root != null and root.has_method("get_teks_tanggal")) else ("Hari " + str(hari))
	label_transisi.text = teks_tgl + "  •  " + info["teks_bangun"] + "\nKamu KESIANGAN!\n(Stamina Penuh 100%)"

	if saklar != null and "lampu_nyala" in saklar and not saklar.lampu_nyala:
		saklar.toggle_lampu()

	await get_tree().create_timer(1.5).timeout

	var tw_in = create_tween()
	tw_in.tween_property(label_transisi, "theme_override_colors/font_color:a", 0.0, 0.4)
	tw_in.tween_property(fade_rect, "color:a", 0.0, 0.7)
	await tw_in.finished

	if root != null and "waktu_jalan" in root:
		root.waktu_jalan = true
	if root != null and "waktu_jalan" in root:
		root.waktu_jalan = true
	player.sedang_tidur = false
	sedang_proses = false

func mulai_tidur():
	sedang_proses = true
	ui_prompt.visible = false
	player.sedang_tidur = true

	var posisi_awal = player.global_position
	var col = player.get_node_or_null("CollisionShape3D")
	var rudi = player.get_node_or_null("rudi")
	var anim = player.get_node_or_null("rudi/AnimationPlayer")
	if col != null:
		col.disabled = true

	var offset_y = -rudi.position.y if rudi != null else 1.1
	var arah_kaki: Vector3
	var sudut_kasur: float
	var sudut_samping: float
	var pos_duduk_samping: Vector3
	var pos_baring_kasur: Vector3
	var pos_bantal: Vector3

	if _is_kasur_modern():
		# Headboard di Z=-1.04, kaki kasur di Z=+1.10
		arah_kaki = (to_global(Vector3(0, 0.5, 1.0)) - to_global(Vector3(0, 0.5, -1.0))).normalized()
		sudut_kasur = atan2(arah_kaki.x, arah_kaki.z)
		sudut_samping = sudut_kasur - PI / 2.0
		pos_duduk_samping = to_global(Vector3(-0.75, -0.10, 0.25)) + Vector3(0, offset_y, 0)
		pos_baring_kasur = to_global(Vector3(0.0, -0.04, 0.55)) + Vector3(0, offset_y, 0)
		pos_bantal = to_global(Vector3(0.0, 1.2, -0.75))
	else:
		arah_kaki = (to_global(Vector3(-0.66, 0.26, 0.0)) - to_global(Vector3(-0.66, 0.26, 1.0))).normalized()
		sudut_kasur = atan2(arah_kaki.x, arah_kaki.z)
		sudut_samping = sudut_kasur - PI / 2.0
		pos_duduk_samping = to_global(Vector3(-0.45, -0.14, 0.42)) + Vector3(0, offset_y, 0)
		pos_baring_kasur = to_global(Vector3(-0.66, -0.07, 0.30)) + Vector3(0, offset_y, 0)
		pos_bantal = to_global(Vector3(-0.66, 0.40, 0.85))

	# 1. Duduk menyamping dulu di tepi kasur (menghadap karpet) sambil mulai anim_tidur
	var nama_tidur = _cari_anim_tidur(anim) if anim != null else ""
	var tw_duduk = create_tween().set_parallel(true)
	tw_duduk.tween_property(player, "global_position", pos_duduk_samping, 0.35).set_trans(Tween.TRANS_SINE)
	if rudi != null:
		tw_duduk.tween_property(rudi, "rotation", Vector3(0, sudut_samping, 0), 0.35).set_trans(Tween.TRANS_SINE)
	if anim != null and nama_tidur != "":
		anim.play(nama_tidur, 0.25)
	await tw_duduk.finished

	# Jeda sebentar saat duduk menyamping di pinggir kasur
	await get_tree().create_timer(0.6).timeout

	# 2. Perlahan berputar lurus ke kasur & bergeser masuk ke tengah kasur
	var tw_lurus = create_tween().set_parallel(true)
	tw_lurus.tween_property(player, "global_position", pos_baring_kasur, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if rudi != null:
		tw_lurus.tween_property(rudi, "rotation:y", sudut_kasur, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_lurus.finished

	# Tunggu animasi rebahan Mixamo selesai sampai benar-benar berbaring di bantal
	await get_tree().create_timer(1.8).timeout

	# 3. Efek "Zzz..." melayang perlahan ke atas setelah berbaring lurus
	label_zzz.global_position = pos_bantal
	label_zzz.modulate.a = 1.0
	label_zzz.visible = true
	var tw_zzz = create_tween().set_parallel(true)
	tw_zzz.tween_property(label_zzz, "global_position", pos_bantal + Vector3(0, 0.65, 0), 1.5).set_trans(Tween.TRANS_SINE)
	tw_zzz.tween_property(label_zzz, "modulate:a", 0.0, 1.5)
	await tw_zzz.finished
	label_zzz.visible = false

	# 4. Layar meredup hitam + hitung bangun +7 jam (bulat) & cek kesiangan (> 07:00)
	var root = get_parent()
	if root != null and "waktu_jalan" in root:
		root.waktu_jalan = false

	var info = {"teks_bangun": "07:00", "kesiangan": false}
	if root != null and root.has_method("proses_tidur_dan_bangun"):
		info = root.proses_tidur_dan_bangun()
		hari = root.hari
	else:
		hari += 1

	var teks_tgl = root.get_teks_tanggal() if (root != null and root.has_method("get_teks_tanggal")) else ("Hari " + str(hari))
	if info["kesiangan"]:
		label_transisi.text = teks_tgl + "  •  " + info["teks_bangun"] + "\nKamu KESIANGAN!\n(Stamina Penuh 100%)"
		label_transisi.add_theme_color_override("font_color", Color(1.0, 0.58, 0.35, 0.0))
	else:
		label_transisi.text = teks_tgl + "  •  " + info["teks_bangun"] + "\nSelamat Pagi!\n(Stamina Penuh 100%)"
		label_transisi.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.0))

	var tw_fade = create_tween()
	tw_fade.tween_property(fade_rect, "color:a", 1.0, 0.6)
	tw_fade.tween_property(label_transisi, "theme_override_colors/font_color:a", 1.0, 0.4)
	await tw_fade.finished

	if label_hari != null:
		label_hari.text = "Hari " + str(hari)


	await get_tree().create_timer(1.0).timeout

	# 4. Bangun kembali di samping kasur
	player.global_position = posisi_awal
	if rudi != null:
		rudi.rotation = Vector3(0, 0, 0)
	if anim != null and anim.has_animation("IdleV4_2(maya_head)"):
		anim.play("IdleV4_2(maya_head)", 0.25)
	if col != null:
		col.disabled = false

	var tw_in = create_tween()
	tw_in.tween_property(label_transisi, "theme_override_colors/font_color:a", 0.0, 0.35)
	tw_in.tween_property(fade_rect, "color:a", 0.0, 0.6)
	await tw_in.finished

	if root != null and "waktu_jalan" in root:
		root.waktu_jalan = true
	player.sedang_tidur = false
	sedang_proses = false
