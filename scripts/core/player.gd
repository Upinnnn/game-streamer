extends CharacterBody3D

var kecepatan = 2.5
var sedang_tidur = false
var tampilkan_joystick = true
@onready var anim = $rudi/AnimationPlayer
@onready var lantai = get_parent().get_node_or_null("Lantai")

# Virtual Joystick (untuk layar sentuh HP Android & bisa dites drag pakai mouse di PC!)
var joy_layer: CanvasLayer
var joy_base: Control
var joy_knob: PanelContainer
var joy_vec: Vector2 = Vector2.ZERO
var joy_active: bool = false
var joy_touch_idx: int = -1
const JOY_RADIUS: float = 46.0

func _ready():
	_muat_semua_animasi(anim)
	_buat_joystick_ui()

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

	# Lingkaran Luar Joystick (Glassmorphism)
	var ring = PanelContainer.new()
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rs = StyleBoxFlat.new()
	rs.bg_color = Color(0.06, 0.08, 0.14, 0.45)
	rs.border_color = Color(0.35, 0.85, 1.0, 0.65)
	rs.set_border_width_all(3)
	rs.set_corner_radius_all(72)
	ring.add_theme_stylebox_override("panel", rs)
	joy_base.add_child(ring)

	# Tombol Tengah (Knob)
	joy_knob = PanelContainer.new()
	joy_knob.custom_minimum_size = Vector2(56, 56)
	joy_knob.size = Vector2(56, 56)
	joy_knob.position = Vector2(44, 44)
	joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ks = StyleBoxFlat.new()
	ks.bg_color = Color(0.92, 0.96, 1.0, 0.82)
	ks.border_color = Color(0.32, 0.88, 1.0, 1.0)
	ks.set_border_width_all(3)
	ks.set_corner_radius_all(28)
	ks.shadow_color = Color(0, 0, 0, 0.45)
	ks.shadow_size = 8
	joy_knob.add_theme_stylebox_override("panel", ks)
	joy_base.add_child(joy_knob)

func _update_knob_pos(local_pos: Vector2):
	var center = joy_base.size * 0.5
	var delta_v = local_pos - center
	if delta_v.length() > JOY_RADIUS:
		delta_v = delta_v.normalized() * JOY_RADIUS
	joy_knob.position = center + delta_v - joy_knob.size * 0.5
	joy_vec = delta_v / JOY_RADIUS

func _reset_joystick():
	joy_active = false
	joy_touch_idx = -1
	joy_vec = Vector2.ZERO
	if joy_knob != null and joy_base != null:
		joy_knob.position = (joy_base.size - joy_knob.size) * 0.5

func _on_joy_input(event):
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
		["anim_tidur", "res://assets/animations/anim_tidur.fbx", false],
		["Typing", "res://assets/animations/Typing.fbx", true],
		["Texting", "res://assets/animations/Texting.fbx", true]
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
	if joy_base != null:
		joy_base.visible = tampilkan_joystick and (not sedang_tidur)
	if sedang_tidur:
		if joy_active:
			_reset_joystick()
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

	if arah.length() > 0.08:
		var sudut_tujuan = atan2(arah.x, arah.z)
		$rudi.rotation.y = lerp_angle($rudi.rotation.y, sudut_tujuan, 10.0 * delta)
		if anim.current_animation != "Walking/mixamo_com":
			anim.play("Walking/mixamo_com", 0.2)
	else:
		if anim.current_animation != "IdleV4_2(maya_head)":
			anim.play("IdleV4_2(maya_head)", 0.2)

	velocity.x = arah.x * kecepatan
	velocity.z = arah.z * kecepatan
	move_and_slide()

	# Dinding tak terlihat otomatis mengikuti tepi Lantai agar Rudi tidak jatuh!
	if lantai != null:
		var half_x = (lantai.size.x * abs(lantai.scale.x)) * 0.5 - 0.55
		var half_z = (lantai.size.z * abs(lantai.scale.z)) * 0.5 - 0.55
		global_position.x = clamp(global_position.x, lantai.global_position.x - half_x, lantai.global_position.x + half_x)
		global_position.z = clamp(global_position.z, lantai.global_position.z - half_z, lantai.global_position.z + half_z)
