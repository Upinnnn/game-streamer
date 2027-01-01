extends CharacterBody3D

var kecepatan = 2.5
var kecepatan_lari_pelan = 3.85
var kecepatan_lari_cepat = 5.35
var sedang_lari: bool = false
var tipe_lari_aktif: String = "jalan" # "jalan", "pelan", "cepat"
var mode_lari_toggle: int = 0 # 0 = Normal, 1 = Lari Pelan (Jog), 2 = Lari Cepat (Sprint)
var stamina_lari: float = 100.0
var kelelahan_lari: bool = false
var btn_lari: Button
var bar_stamina_lari: ProgressBar
var fill_stamina_lari: StyleBoxFlat
var sedang_tidur = false
var tampilkan_joystick = true
var pakai_batas_kustom = false
var batas_kustom: Rect2 = Rect2(-10, -10, 20, 20)
@onready var anim = $rudi/AnimationPlayer
@onready var lantai = get_parent().get_node_or_null("Lantai")

# Virtual Joystick (untuk layar sentuh HP Android & bisa dites drag pakai mouse di PC!)
var joy_layer: CanvasLayer
var joy_base: Control
var joy_ring: PanelContainer
var joy_knob: PanelContainer
var joy_vec: Vector2 = Vector2.ZERO
var joy_active: bool = false
var joy_touch_idx: int = -1
const JOY_RADIUS: float = 46.0

# Mode Edit Posisi & Ukuran Analog
var mode_edit_joy: bool = false
var edit_dragging: bool = false
var edit_drag_offset: Vector2 = Vector2.ZERO
var joy_custom_pos: Vector2 = Vector2(-1, -1) # (-1,-1) = default kiri bawah
var joy_scale_val: float = 1.0
var edit_toolbar: PanelContainer
var lbl_edit_scale: Label
var _on_edit_done_cb: Callable
var blob_shadow: MeshInstance3D

func _ready():
	_muat_semua_animasi(anim)
	_buat_blob_shadow()
	_buat_joystick_ui()

func _buat_blob_shadow():
	var tex = load("res://assets/ui/blob_shadow.png") as Texture2D
	if tex == null:
		return
	var mat = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = tex
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(1.05, 1.05)
	blob_shadow = MeshInstance3D.new()
	blob_shadow.name = "BlobShadow"
	blob_shadow.mesh = mesh
	blob_shadow.material_override = mat
	blob_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blob_shadow.position = Vector3(0.0, -0.92, 0.0)
	add_child(blob_shadow)

func _buat_joystick_ui():
	joy_layer = CanvasLayer.new()
	joy_layer.layer = 8
	add_child(joy_layer)

	joy_base = Control.new()
	joy_base.anchor_left = 0.0
	joy_base.anchor_right = 0.0
	joy_base.anchor_top = 1.0
	joy_base.anchor_bottom = 1.0
	joy_base.offset_left = 34
	joy_base.offset_right = 178
	joy_base.offset_top = -178
	joy_base.offset_bottom = -34
	joy_base.mouse_filter = Control.MOUSE_FILTER_STOP
	joy_base.gui_input.connect(_on_joy_input)
	joy_layer.add_child(joy_base)

	# Lingkaran Luar Joystick (Gaya Komik: krem terang + garis tinta hitam 3px + bayangan tegas)
	joy_ring = PanelContainer.new()
	joy_ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	joy_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rs = StyleBoxFlat.new()
	rs.bg_color = Color(1.0, 0.99, 0.95, 0.78)
	rs.border_color = Color(0.08, 0.08, 0.10, 1.0)
	rs.set_border_width_all(3)
	rs.set_corner_radius_all(72)
	rs.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	rs.shadow_size = 1
	rs.shadow_offset = Vector2(4, 4)
	joy_ring.add_theme_stylebox_override("panel", rs)
	joy_base.add_child(joy_ring)

	# Tombol Tengah (Knob Kuning Komik)
	joy_knob = PanelContainer.new()
	joy_knob.custom_minimum_size = Vector2(56, 56)
	joy_knob.size = Vector2(56, 56)
	joy_knob.position = Vector2(44, 44)
	joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ks = StyleBoxFlat.new()
	ks.bg_color = Color(1.0, 0.85, 0.24, 1.0)
	ks.border_color = Color(0.08, 0.08, 0.10, 1.0)
	ks.set_border_width_all(3)
	ks.set_corner_radius_all(28)
	ks.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	ks.shadow_size = 1
	ks.shadow_offset = Vector2(3, 3)
	joy_knob.add_theme_stylebox_override("panel", ks)
	joy_base.add_child(joy_knob)

	# Tombol Lari (🏃) cycle 3 mode + Bar Stamina Lari (ngisi otomatis saat diam/jalan!)
	btn_lari = Button.new()
	btn_lari.text = "🚶"
	btn_lari.tooltip_text = "Klik: Jalan / Lari Pelan / Lari Cepat (PC: Ctrl = Pelan, Shift = Cepat)"
	btn_lari.anchor_left = 1.0
	btn_lari.anchor_right = 1.0
	btn_lari.anchor_top = 1.0
	btn_lari.anchor_bottom = 1.0
	btn_lari.offset_left = -84
	btn_lari.offset_right = -24
	btn_lari.offset_top = -176
	btn_lari.offset_bottom = -116
	btn_lari.focus_mode = Control.FOCUS_NONE
	btn_lari.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_lari.add_theme_font_size_override("font_size", 24)
	btn_lari.pressed.connect(func():
		mode_lari_toggle = (mode_lari_toggle + 1) % 3
		_update_style_btn_lari()
	)
	joy_layer.add_child(btn_lari)

	bar_stamina_lari = ProgressBar.new()
	bar_stamina_lari.anchor_left = 1.0
	bar_stamina_lari.anchor_right = 1.0
	bar_stamina_lari.anchor_top = 1.0
	bar_stamina_lari.anchor_bottom = 1.0
	bar_stamina_lari.offset_left = -92
	bar_stamina_lari.offset_right = -16
	bar_stamina_lari.offset_top = -112
	bar_stamina_lari.offset_bottom = -102
	bar_stamina_lari.max_value = 100.0
	bar_stamina_lari.value = 100.0
	bar_stamina_lari.show_percentage = false
	bar_stamina_lari.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_sl = StyleBoxFlat.new()
	bg_sl.bg_color = Color(1.0, 0.99, 0.95, 1.0)
	bg_sl.border_color = Color(0.08, 0.08, 0.10, 1.0)
	bg_sl.set_border_width_all(2)
	bg_sl.set_corner_radius_all(5)
	bar_stamina_lari.add_theme_stylebox_override("background", bg_sl)
	fill_stamina_lari = StyleBoxFlat.new()
	fill_stamina_lari.bg_color = Color(0.13, 0.77, 0.37, 1.0)
	fill_stamina_lari.border_color = Color(0.08, 0.08, 0.10, 1.0)
	fill_stamina_lari.set_border_width_all(1)
	fill_stamina_lari.set_corner_radius_all(5)
	bar_stamina_lari.add_theme_stylebox_override("fill", fill_stamina_lari)
	joy_layer.add_child(bar_stamina_lari)
	_update_style_btn_lari()

	_buat_toolbar_edit_joy()

func _update_style_btn_lari():
	if btn_lari == null:
		return
	btn_lari.text = "🚶" if mode_lari_toggle == 0 else ("🏃" if mode_lari_toggle == 1 else "⚡")
	var sb = StyleBoxFlat.new()
	if mode_lari_toggle == 2:
		sb.bg_color = Color(0.98, 0.57, 0.24, 1.0)
	elif mode_lari_toggle == 1:
		sb.bg_color = Color(0.22, 0.74, 0.97, 1.0)
	else:
		sb.bg_color = Color(1.0, 0.99, 0.95, 1.0)
	sb.border_color = Color(0.08, 0.08, 0.10, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(30)
	sb.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	sb.shadow_size = 1
	sb.shadow_offset = Vector2(4, 4)
	btn_lari.add_theme_stylebox_override("normal", sb)
	btn_lari.add_theme_stylebox_override("hover", sb)
	btn_lari.add_theme_stylebox_override("pressed", sb)

func _buat_toolbar_edit_joy():
	edit_toolbar = PanelContainer.new()
	edit_toolbar.anchor_left = 0.5
	edit_toolbar.anchor_right = 0.5
	edit_toolbar.anchor_top = 0.0
	edit_toolbar.anchor_bottom = 0.0
	edit_toolbar.offset_left = -255
	edit_toolbar.offset_right = 255
	edit_toolbar.offset_top = 18
	edit_toolbar.offset_bottom = 78
	edit_toolbar.visible = false
	var ts = StyleBoxFlat.new()
	ts.bg_color = Color(0.06, 0.07, 0.12, 0.94)
	ts.border_color = Color(1.0, 0.82, 0.25, 0.90)
	ts.set_border_width_all(2)
	ts.set_corner_radius_all(14)
	ts.content_margin_left = 14
	ts.content_margin_right = 14
	ts.content_margin_top = 8
	ts.content_margin_bottom = 8
	edit_toolbar.add_theme_stylebox_override("panel", ts)
	joy_layer.add_child(edit_toolbar)

	var h = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	edit_toolbar.add_child(h)

	var l_tip = Label.new()
	l_tip.text = "Geser Analog  |"
	l_tip.add_theme_font_size_override("font_size", 13)
	l_tip.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	h.add_child(l_tip)

	var b_min = Button.new()
	b_min.text = " - "
	b_min.pressed.connect(func(): _ubah_ukuran_joy(-0.1))
	h.add_child(b_min)

	lbl_edit_scale = Label.new()
	lbl_edit_scale.text = "100%"
	lbl_edit_scale.custom_minimum_size = Vector2(44, 0)
	lbl_edit_scale.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_edit_scale.add_theme_font_size_override("font_size", 13)
	h.add_child(lbl_edit_scale)

	var b_plus = Button.new()
	b_plus.text = " + "
	b_plus.pressed.connect(func(): _ubah_ukuran_joy(0.1))
	h.add_child(b_plus)

	var b_reset = Button.new()
	b_reset.text = " ↺ Reset "
	b_reset.pressed.connect(func():
		joy_custom_pos = Vector2(-1, -1)
		joy_scale_val = 1.0
		terapkan_layout_joy(joy_custom_pos, joy_scale_val)
	)
	h.add_child(b_reset)

	var b_ok = Button.new()
	b_ok.text = " ✓ Simpan "
	var bs = StyleBoxFlat.new()
	bs.bg_color = Color(0.16, 0.68, 0.38, 1.0)
	bs.set_corner_radius_all(8)
	bs.content_margin_left = 10; bs.content_margin_right = 10
	bs.content_margin_top = 4; bs.content_margin_bottom = 4
	b_ok.add_theme_stylebox_override("normal", bs)
	b_ok.pressed.connect(_selesai_edit_joy)
	h.add_child(b_ok)

func _ubah_ukuran_joy(delta_s: float):
	joy_scale_val = clamp(round((joy_scale_val + delta_s) * 10.0) / 10.0, 0.7, 1.4)
	terapkan_layout_joy(joy_custom_pos, joy_scale_val)

func terapkan_layout_joy(pos_kustom: Vector2, skala: float):
	joy_custom_pos = pos_kustom
	joy_scale_val = clamp(skala, 0.7, 1.4)
	if joy_base == null:
		return
	var sz = 144.0 * joy_scale_val
	var knob_sz = 56.0 * joy_scale_val
	if pos_kustom.x >= 0.0 and pos_kustom.y >= 0.0:
		joy_base.anchor_left = 0.0
		joy_base.anchor_right = 0.0
		joy_base.anchor_top = 0.0
		joy_base.anchor_bottom = 0.0
		var vp_sz = get_viewport().get_visible_rect().size
		var px = clamp(pos_kustom.x, 8.0, max(8.0, vp_sz.x - sz - 8.0))
		var py = clamp(pos_kustom.y, 8.0, max(8.0, vp_sz.y - sz - 8.0))
		joy_base.offset_left = px
		joy_base.offset_top = py
		joy_base.offset_right = px + sz
		joy_base.offset_bottom = py + sz
	else:
		joy_base.anchor_left = 0.0
		joy_base.anchor_right = 0.0
		joy_base.anchor_top = 1.0
		joy_base.anchor_bottom = 1.0
		joy_base.offset_left = 34.0
		joy_base.offset_right = 34.0 + sz
		joy_base.offset_bottom = -34.0
		joy_base.offset_top = -34.0 - sz
	if joy_knob != null:
		joy_knob.custom_minimum_size = Vector2(knob_sz, knob_sz)
		joy_knob.size = Vector2(knob_sz, knob_sz)
		joy_knob.position = Vector2((sz - knob_sz) * 0.5, (sz - knob_sz) * 0.5)
	if lbl_edit_scale != null:
		lbl_edit_scale.text = str(int(round(joy_scale_val * 100.0))) + "%"

func mulai_edit_joystick(on_done: Callable):
	mode_edit_joy = true
	edit_dragging = false
	_on_edit_done_cb = on_done
	_reset_joystick()
	if joy_layer != null:
		joy_layer.layer = 60
	if joy_base != null:
		joy_base.visible = true
		joy_base.mouse_default_cursor_shape = Control.CURSOR_DRAG
	if edit_toolbar != null:
		edit_toolbar.visible = true
	if joy_ring != null:
		var rs = joy_ring.get_theme_stylebox("panel") as StyleBoxFlat
		if rs != null:
			rs.border_color = Color(1.0, 0.82, 0.25, 1.0)
	terapkan_layout_joy(joy_custom_pos, joy_scale_val)

func _selesai_edit_joy():
	mode_edit_joy = false
	edit_dragging = false
	if joy_layer != null:
		joy_layer.layer = 8
	if joy_base != null:
		joy_base.mouse_default_cursor_shape = Control.CURSOR_ARROW
	if edit_toolbar != null:
		edit_toolbar.visible = false
	if joy_ring != null:
		var rs = joy_ring.get_theme_stylebox("panel") as StyleBoxFlat
		if rs != null:
			rs.border_color = Color(0.35, 0.85, 1.0, 0.65)
	if _on_edit_done_cb.is_valid():
		_on_edit_done_cb.call(joy_custom_pos, joy_scale_val)

func _update_knob_pos(local_pos: Vector2):
	var center = joy_base.size * 0.5
	var max_r = JOY_RADIUS * joy_scale_val
	var delta_v = local_pos - center
	if delta_v.length() > max_r:
		delta_v = delta_v.normalized() * max_r
	joy_knob.position = center + delta_v - joy_knob.size * 0.5
	joy_vec = delta_v / max_r

func _reset_joystick():
	joy_active = false
	joy_touch_idx = -1
	joy_vec = Vector2.ZERO
	if joy_knob != null and joy_base != null:
		joy_knob.position = (joy_base.size - joy_knob.size) * 0.5

func _on_joy_input(event):
	if mode_edit_joy:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				edit_dragging = true
				edit_drag_offset = event.position
			else:
				edit_dragging = false
		elif event is InputEventMouseMotion and edit_dragging:
			var new_pos = joy_base.global_position + event.position - edit_drag_offset
			terapkan_layout_joy(new_pos, joy_scale_val)
		return

	if sedang_tidur:
		_reset_joystick()
		return
	if event is InputEventScreenTouch:
		if event.pressed and not joy_active:
			joy_active = true
			joy_touch_idx = event.index
			_update_knob_pos(event.position)
		elif not event.pressed and event.index == joy_touch_idx:
			_reset_joystick()
	elif event is InputEventScreenDrag and joy_active and event.index == joy_touch_idx:
		_update_knob_pos(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			joy_active = true
			_update_knob_pos(event.position)
		else:
			_reset_joystick()
	elif event is InputEventMouseMotion and joy_active and joy_touch_idx == -1:
		_update_knob_pos(event.position)

func _muat_semua_animasi(ap: AnimationPlayer):
	if ap == null:
		return
	var daftar = [
		["Walking", "res://assets/animations/Walking.fbx", true],
		["SlowRun", "res://assets/animations/Slow Run.fbx", true],
		["FastRun", "res://assets/animations/Fast Run.fbx", true],
		["anim_tidur", "res://assets/animations/anim_tidur.fbx", false],
		["Typing", "res://assets/animations/Typing.fbx", true],
		["Texting", "res://assets/animations/Texting.fbx", true],
		["Gaming", "res://assets/animations/Gaming.fbx", true]
	]
	for item in daftar:
		var nama_lib: String = item[0]
		if not ap.has_animation_library(nama_lib):
			var lib = load(item[1])
			if lib is AnimationLibrary:
				ap.add_animation_library(nama_lib, lib)
		if item[2] and ap.has_animation(nama_lib + "/mixamo_com"):
			ap.get_animation(nama_lib + "/mixamo_com").loop_mode = Animation.LOOP_LINEAR

func _physics_process(delta):
	if blob_shadow != null:
		blob_shadow.visible = not sedang_tidur
	if joy_base != null:
		joy_base.visible = mode_edit_joy or (tampilkan_joystick and (not sedang_tidur))
	if btn_lari != null:
		btn_lari.visible = (not mode_edit_joy) and tampilkan_joystick and (not sedang_tidur)
	if bar_stamina_lari != null:
		bar_stamina_lari.visible = (not mode_edit_joy) and tampilkan_joystick and (not sedang_tidur) and (stamina_lari < 99.5 or kelelahan_lari)
	if sedang_tidur or mode_edit_joy:
		if joy_active:
			_reset_joystick()
		sedang_lari = false
		tipe_lari_aktif = "jalan"
		if anim != null:
			anim.speed_scale = 1.0
		$rudi.rotation.x = 0.0
		return

	if not is_on_floor():
		velocity.y -= 9.8 * delta

	var input_x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var input_y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))

	# Gabungkan input Keyboard & Joystick Layar Sentuh
	if joy_vec.length() > 0.12:
		input_x = joy_vec.x
		input_y = joy_vec.y

	var arah = Vector3(input_x + input_y, 0, -input_x + input_y)
	if arah.length() > 1.0:
		arah = arah.normalized()

	# Tentukan mode gerak: Analog ikut tombol mode (🚶 Jalan / 🏃 Lari Pelan / ⚡ Lari Cepat); PC bisa tahan Ctrl/Shift!
	var mau_cepat = Input.is_key_pressed(KEY_SHIFT) or mode_lari_toggle == 2
	var mau_pelan = Input.is_key_pressed(KEY_CTRL) or mode_lari_toggle == 1
	var root_p = get_parent()
	var bergerak = (arah.length() > 0.08)

	# Kalau lapar/haus parah (< 20%), stamina lari isi ulang lebih pelan
	var mult_regen = 1.0
	if root_p != null and "lapar" in root_p and "haus" in root_p:
		if root_p.lapar < 20.0 or root_p.haus < 20.0:
			mult_regen = 0.55

	if bergerak and not kelelahan_lari and (mau_cepat or mau_pelan):
		if mau_cepat and stamina_lari > 12.0:
			tipe_lari_aktif = "cepat"
			stamina_lari = max(0.0, stamina_lari - 5.5 * delta)
			if root_p != null and root_p.has_method("tambah_haus"):
				root_p.tambah_haus(-0.045 * delta)
		else:
			tipe_lari_aktif = "pelan"
			stamina_lari = max(0.0, stamina_lari - 2.4 * delta)
			if root_p != null and root_p.has_method("tambah_haus"):
				root_p.tambah_haus(-0.02 * delta)
		sedang_lari = true
		if stamina_lari <= 0.0:
			kelelahan_lari = true
			sedang_lari = false
			tipe_lari_aktif = "jalan"
	else:
		sedang_lari = false
		tipe_lari_aktif = "jalan"
		# Stamina lari otomatis mengisi sendiri saat diam (+22/dtk) atau jalan (+12/dtk)!
		var laju_isi = (12.0 if bergerak else 22.0) * mult_regen
		stamina_lari = min(100.0, stamina_lari + laju_isi * delta)
		if kelelahan_lari and stamina_lari >= 25.0:
			kelelahan_lari = false

	if bar_stamina_lari != null:
		bar_stamina_lari.value = stamina_lari
		if fill_stamina_lari != null:
			if kelelahan_lari:
				fill_stamina_lari.bg_color = Color(0.96, 0.28, 0.34, 1.0)
			elif stamina_lari < 35.0:
				fill_stamina_lari.bg_color = Color(1.0, 0.72, 0.18, 1.0)
			else:
				fill_stamina_lari.bg_color = Color(0.30, 0.92, 0.56, 1.0)

	var spd_aktif = kecepatan
	if bergerak:
		var sudut_tujuan = atan2(arah.x, arah.z)
		$rudi.rotation.y = lerp_angle($rudi.rotation.y, sudut_tujuan, 10.0 * delta)
		$rudi.rotation.x = lerpf($rudi.rotation.x, 0.0, 10.0 * delta)
		anim.speed_scale = 1.0
		var target_anim = "Walking/mixamo_com"
		if tipe_lari_aktif == "cepat" and anim.has_animation("FastRun/mixamo_com"):
			target_anim = "FastRun/mixamo_com"
			spd_aktif = kecepatan_lari_cepat
		elif tipe_lari_aktif == "pelan" and anim.has_animation("SlowRun/mixamo_com"):
			target_anim = "SlowRun/mixamo_com"
			spd_aktif = kecepatan_lari_pelan
		if anim.current_animation != target_anim:
			anim.play(target_anim, 0.18)
	else:
		$rudi.rotation.x = lerpf($rudi.rotation.x, 0.0, 10.0 * delta)
		anim.speed_scale = 1.0
		if anim.current_animation != "IdleV4_2(maya_head)":
			anim.play("IdleV4_2(maya_head)", 0.2)

	velocity.x = arah.x * spd_aktif
	velocity.z = arah.z * spd_aktif
	move_and_slide()

	# Dinding tak terlihat otomatis mengikuti tepi Lantai kamar atau Area Luar!
	if pakai_batas_kustom:
		global_position.x = clamp(global_position.x, batas_kustom.position.x, batas_kustom.position.x + batas_kustom.size.x)
		global_position.z = clamp(global_position.z, batas_kustom.position.y, batas_kustom.position.y + batas_kustom.size.y)
	elif lantai != null:
		var half_x = (lantai.size.x * abs(lantai.scale.x)) * 0.5 - 0.55
		var half_z = (lantai.size.z * abs(lantai.scale.z)) * 0.5 - 0.55
		global_position.x = clamp(global_position.x, lantai.global_position.x - half_x, lantai.global_position.x + half_x)
		global_position.z = clamp(global_position.z, lantai.global_position.z - half_z, lantai.global_position.z + half_z)
