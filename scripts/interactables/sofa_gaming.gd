extends Node

# ==========================================================
# SOFA GAMING INTERAKTIF - Duduk & Main Game di Sofa
# Menggunakan animasi assets/animations/Gaming.fbx + Isi Stamina!
# ==========================================================

var jarak_interaksi = 1.3
var sedang_duduk = false
var sedang_transisi = false
var posisi_awal: Vector3
var stamina_cd: float = 2.0

var root_node: Node
var sofa_node: Node3D
var tv_node: Node3D
var player: Node3D
var cam_utama: Camera3D
var cam_sofa: Camera3D

# Stik Game di Tangan Rudi & Cahaya Dinamis Layar TV!
var stick_holder: Node3D
var tv_light: OmniLight3D
var tv_flicker_t: float = 0.0

var ui_layer: CanvasLayer
var ui_prompt: PanelContainer
var lbl_prompt: Label

func _ready():
	root_node = get_parent()
	if root_node != null:
		player = root_node.get_node_or_null("Player") as Node3D
		cam_utama = root_node.get_node_or_null("Camera3D") as Camera3D
		sofa_node = root_node.get_node_or_null("sofa_minimalis") as Node3D
		if sofa_node == null:
			sofa_node = root_node.get_node_or_null("sofa_pumpkin") as Node3D
		tv_node = root_node.get_node_or_null("tv_gaming_stand") as Node3D

	cam_sofa = Camera3D.new()
	cam_sofa.top_level = true
	cam_sofa.fov = 40.0
	add_child(cam_sofa)

	_siapkan_stik_dan_cahaya_tv()
	_buat_ui()

func _siapkan_stik_dan_cahaya_tv():
	# 1. Model Stik Game (muncul di antara kedua tangan Rudi saat main game!)
	stick_holder = Node3D.new()
	stick_holder.name = "StickDiTangan"
	stick_holder.visible = false
	var sc_stik = load("res://assets/int_rumah/stick_game.glb") as PackedScene
	if sc_stik != null:
		var m_stik = sc_stik.instantiate()
		m_stik.scale = Vector3(1.15, 0.92, 1.15)
		stick_holder.add_child(m_stik)
	add_child(stick_holder)

	# 2. Cahaya Dinamis Layar TV (menerangi Rudi & sofa saat main game!)
	tv_light = OmniLight3D.new()
	tv_light.name = "CahayaLayarTV"
	tv_light.light_color = Color(0.32, 0.72, 1.0)
	tv_light.light_energy = 0.0
	tv_light.omni_range = 6.5
	tv_light.visible = false
	if tv_node != null:
		tv_light.position = Vector3(0.0, 1.55, 0.55)
		tv_node.add_child(tv_light)
	elif sofa_node != null:
		tv_light.position = Vector3(0.0, 1.55, 2.2)
		sofa_node.add_child(tv_light)
	else:
		add_child(tv_light)

func _update_stik_di_tangan():
	if not is_instance_valid(stick_holder) or player == null:
		return
	var skel = player.find_child("GeneralSkeleton", true, false) as Skeleton3D
	if skel == null:
		return
	var idx_l = skel.find_bone("LeftHand")
	var idx_r = skel.find_bone("RightHand")
	if idx_l == -1 or idx_r == -1:
		return
	var pos_l = skel.to_global(skel.get_bone_global_pose(idx_l).origin)
	var pos_r = skel.to_global(skel.get_bone_global_pose(idx_r).origin)
	var tengah = (pos_l + pos_r) * 0.5
	var rudi = player.get_node_or_null("rudi") as Node3D
	var depan_rudi = rudi.global_transform.basis.z.normalized() if rudi != null else Vector3.FORWARD

	# Pastikan stik selalu tegak (tombol & analog menghadap ke atas pas di bawah jempol Rudi!)
	var sumbu_x = (pos_l - pos_r).normalized()
	if sumbu_x.length() < 0.01:
		return
	var sumbu_z = sumbu_x.cross(Vector3.UP).normalized()
	if sumbu_z.dot(depan_rudi) > 0.0:
		sumbu_x = -sumbu_x
		sumbu_z = -sumbu_z
	var sumbu_y = sumbu_z.cross(sumbu_x).normalized()

	# Geser maju dari pergelangan ke tengah telapak tangan & miringkan sedikit ke arah Rudi
	stick_holder.global_position = tengah + depan_rudi * 0.11 + Vector3(0.0, 0.01, 0.0)
	stick_holder.global_basis = Basis(sumbu_x, sumbu_y, sumbu_z).rotated(sumbu_x, deg_to_rad(18.0))

func _st(bg: Color, border: Color, rad: int = 12) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(rad)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _buat_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 13
	add_child(ui_layer)

	ui_prompt = PanelContainer.new()
	ui_prompt.anchor_left = 0.5
	ui_prompt.anchor_right = 0.5
	ui_prompt.anchor_top = 1.0
	ui_prompt.anchor_bottom = 1.0
	ui_prompt.offset_left = -185
	ui_prompt.offset_right = 185
	ui_prompt.offset_top = -80
	ui_prompt.offset_bottom = -32
	ui_prompt.visible = false
	ui_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sp_s = _st(Color(1.0, 0.85, 0.24, 1.0), Color(0.08, 0.08, 0.10, 1.0))
	sp_s.set_border_width_all(3); sp_s.set_corner_radius_all(14)
	sp_s.shadow_color = Color(0.08, 0.08, 0.10, 1.0); sp_s.shadow_size = 1; sp_s.shadow_offset = Vector2(4, 4)
	ui_prompt.add_theme_stylebox_override("panel", sp_s)
	ui_prompt.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if sedang_duduk:
				_berdiri()
			else:
				_duduk_main_game()
	)
	ui_layer.add_child(ui_prompt)

	lbl_prompt = Label.new()
	lbl_prompt.text = "[E] Duduk Main Game di Sofa"
	lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_prompt.add_theme_font_size_override("font_size", 16)
	lbl_prompt.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	ui_prompt.add_child(lbl_prompt)

func _duduk_main_game():
	if sedang_duduk or sedang_transisi or player == null or sofa_node == null:
		return
	if "sedang_tidur" in player and player.sedang_tidur:
		return

	sedang_duduk = true
	sedang_transisi = true
	stamina_cd = 2.0
	posisi_awal = player.global_position
	if "sedang_tidur" in player:
		player.sedang_tidur = true

	var col = player.get_node_or_null("CollisionShape3D")
	var rudi = player.get_node_or_null("rudi") as Node3D
	var anim = player.get_node_or_null("rudi/AnimationPlayer") as AnimationPlayer
	if col != null:
		col.disabled = true

	# Posisikan Rudi duduk pas di atas bantal sofa menghadap ke depan sofa (+Z lokal sofa)
	var offset_y = -rudi.position.y if rudi != null else 0.95
	var pos_duduk = sofa_node.to_global(Vector3(0.0, 0.02, 0.22)) + Vector3(0.0, offset_y, 0.0)
	var arah_depan = sofa_node.global_transform.basis.z.normalized()
	player.global_position = pos_duduk
	if rudi != null:
		rudi.rotation = Vector3(0.0, atan2(arah_depan.x, arah_depan.z), 0.0)

	# Muat & mainkan animasi Gaming.fbx secara mulus!
	if anim != null:
		if not anim.has_animation_library("Gaming"):
			var lib = load("res://assets/animations/Gaming.fbx")
			if lib is AnimationLibrary:
				anim.add_animation_library("Gaming", lib)
		for nama in anim.get_animation_list():
			if "gaming" in nama.to_lower():
				var clip = anim.get_animation(nama)
				if clip != null:
					clip.loop_mode = Animation.LOOP_LINEAR
				anim.play(nama, 0.25)
				break

	if is_instance_valid(stick_holder):
		stick_holder.visible = true
	if is_instance_valid(tv_light):
		tv_light.visible = true
		tv_light.light_energy = 1.65

	# Transisi kamera mulus dari sisi kiri-depan mengarah ke dalam kamar (latar 100% tertutup dinding & dekor!)
	if cam_sofa != null and cam_utama != null:
		var basis_kanan = sofa_node.global_transform.basis.x.normalized()
		var pos_fokus = sofa_node.to_global(Vector3(0.22, 1.08, 0.12))
		var pos_tujuan = pos_fokus + arah_depan * 2.55 - basis_kanan * 2.45 + Vector3(0.0, 1.05, 0.0)
		var pos_mulai = pos_fokus + arah_depan * 4.5 - basis_kanan * 3.4 + Vector3(0.0, 2.6, 0.0)
		var tf_tujuan = Transform3D(Basis(), pos_tujuan).looking_at(pos_fokus, Vector3.UP)
		cam_sofa.global_transform = Transform3D(Basis(), pos_mulai).looking_at(pos_fokus, Vector3.UP)
		cam_sofa.current = true

		var tw = create_tween().set_parallel(true)
		tw.tween_property(cam_sofa, "global_position", tf_tujuan.origin, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(cam_sofa, "global_basis", tf_tujuan.basis, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tw.finished

	lbl_prompt.text = "🎮 Main Game di Sofa (+Stamina)  •  [E] Berdiri"
	ui_prompt.visible = true
	sedang_transisi = false

func paksa_tutup():
	if not sedang_duduk:
		return
	sedang_duduk = false
	sedang_transisi = false
	ui_prompt.visible = false
	if cam_utama != null:
		cam_utama.current = true
	_kembalikan_rudi()

func _kembalikan_rudi():
	if is_instance_valid(stick_holder):
		stick_holder.visible = false
	if is_instance_valid(tv_light):
		tv_light.visible = false
		tv_light.light_energy = 0.0
	if player == null:
		return
	var col = player.get_node_or_null("CollisionShape3D")
	var anim = player.get_node_or_null("rudi/AnimationPlayer") as AnimationPlayer
	player.global_position = posisi_awal
	if anim != null and anim.has_animation("IdleV4_2(maya_head)"):
		anim.play("IdleV4_2(maya_head)", 0.25)
	if col != null:
		col.disabled = false
	if "sedang_tidur" in player:
		player.sedang_tidur = false

func _berdiri():
	if not sedang_duduk or sedang_transisi:
		return
	sedang_transisi = true
	ui_prompt.visible = false

	if cam_sofa != null and cam_utama != null and cam_sofa.current and sofa_node != null:
		var arah_depan = sofa_node.global_transform.basis.z.normalized()
		var basis_kanan = sofa_node.global_transform.basis.x.normalized()
		var pos_fokus = sofa_node.to_global(Vector3(0.0, 1.05, 0.15))
		var pos_balik = pos_fokus + arah_depan * 5.0 - basis_kanan * 2.8 + Vector3(0.0, 2.6, 0.0)
		var tf_balik = Transform3D(Basis(), pos_balik).looking_at(pos_fokus, Vector3.UP)
		var tw = create_tween().set_parallel(true)
		tw.tween_property(cam_sofa, "global_position", tf_balik.origin, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(cam_sofa, "global_basis", tf_balik.basis, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await tw.finished
		cam_utama.current = true

	_kembalikan_rudi()
	sedang_duduk = false
	sedang_transisi = false

func _process(delta):
	if player == null or sofa_node == null:
		ui_prompt.visible = false
		return

	if sedang_duduk:
		# Update posisi stik agar selalu menempel pas di antara kedua tangan Rudi!
		_update_stik_di_tangan()

		# Efek kedip cahaya TV dinamis (biru-cyan-hangat seperti lagi main game di TV!)
		if is_instance_valid(tv_light):
			tv_flicker_t += delta
			var pulse = 0.5 + 0.5 * sin(tv_flicker_t * 3.8) * cos(tv_flicker_t * 2.1)
			tv_light.light_energy = 1.35 + pulse * 0.75
			tv_light.light_color = Color(0.28, 0.68, 1.0).lerp(Color(0.58, 0.85, 1.0), pulse)

		# Istirahat santai sambil main game di sofa pelan-pelan memulihkan stamina (+2 tiap 2.5d)
		stamina_cd -= delta
		if stamina_cd <= 0.0:
			stamina_cd = 2.5
			if root_node != null and root_node.has_method("tambah_energi") and root_node.energi < root_node.max_energi:
				root_node.tambah_energi(2)
		return

	if sedang_transisi or ("sedang_tidur" in player and player.sedang_tidur):
		ui_prompt.visible = false
		return

	var pos_p = Vector2(player.global_position.x, player.global_position.z)
	var pos_s = Vector2(sofa_node.global_position.x, sofa_node.global_position.z)
	var dekat = pos_p.distance_to(pos_s) <= jarak_interaksi
	ui_prompt.visible = dekat
	if dekat:
		lbl_prompt.text = "[E] Duduk Main Game di Sofa"

func _unhandled_input(event):
	if player == null or sofa_node == null or sedang_transisi:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if sedang_duduk:
				_berdiri()
				return
			var pos_p = Vector2(player.global_position.x, player.global_position.z)
			var pos_s = Vector2(sofa_node.global_position.x, sofa_node.global_position.z)
			if pos_p.distance_to(pos_s) <= jarak_interaksi:
				_duduk_main_game()
		elif event.keycode == KEY_ESCAPE and sedang_duduk:
			_berdiri()
