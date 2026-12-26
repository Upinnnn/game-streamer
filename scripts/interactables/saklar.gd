extends Node3D

var lampu_nyala = true
var jarak_interaksi = 1.0

@onready var player = get_parent().get_node_or_null("Player")
@onready var lampu = get_parent().get_node_or_null("DirectionalLight3D2")
@onready var env = get_parent().get_node_or_null("WorldEnvironment")
@onready var neon = get_parent().get_node_or_null("lampu_neon")
@onready var led_atas = get_parent().get_node_or_null("led_atas")
@onready var rak_dinding = get_parent().get_node_or_null("rak_dinding")
@onready var lemari_led = get_parent().get_node_or_null("lemari_led")
@onready var kasur_modern = get_parent().get_node_or_null("kasur_modern")
@onready var pc_setup = get_parent().get_node_or_null("pc_setup")

var ui_layer: CanvasLayer
var ui_panel: PanelContainer
var label_info: Label
var neon_lights: Array[OmniLight3D] = []
var neon_mat: StandardMaterial3D
var led_atas_mat: StandardMaterial3D

func _ready():
	# Membuat UI interaksi 2D di bagian bawah tengah layar (tidak akan terpotong dinding!)
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)

	ui_panel = PanelContainer.new()
	ui_panel.anchor_left = 0.5
	ui_panel.anchor_right = 0.5
	ui_panel.anchor_top = 1.0
	ui_panel.anchor_bottom = 1.0
	ui_panel.offset_left = -130
	ui_panel.offset_right = 130
	ui_panel.offset_top = -80
	ui_panel.offset_bottom = -32
	ui_panel.visible = false
	ui_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui_panel.gui_input.connect(func(ev):
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed):
			toggle_lampu()
	)

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.14, 0.85)
	style.border_color = Color(0.3, 0.82, 1.0, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	ui_panel.add_theme_stylebox_override("panel", style)
	ui_layer.add_child(ui_panel)

	label_info = Label.new()
	label_info.text = "[E] Matikan Lampu"
	label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_info.add_theme_font_size_override("font_size", 18)
	label_info.add_theme_color_override("font_color", Color(1, 1, 1))
	ui_panel.add_child(label_info)

	# 1. Setup lampu_neon (gelombang detak jantung - warna merah neon)
	if neon != null:
		neon_mat = StandardMaterial3D.new()
		neon_mat.albedo_color = Color(0.95, 0.85, 0.85)
		neon_mat.emission_enabled = true
		neon_mat.emission = Color(0.92, 0.25, 1.0)
		neon_mat.emission_energy_multiplier = 0.0

		var mesh_node = neon.find_child("LampuNeon", true, false)
		if mesh_node is MeshInstance3D:
			mesh_node.set_surface_override_material(0, neon_mat)

		for x_pos in [-1.1, 0.0, 1.1]:
			var l = OmniLight3D.new()
			l.light_color = Color(0.92, 0.25, 1.0)
			l.light_energy = 1.6
			l.omni_range = 4.2
			l.position = Vector3(x_pos, 0.0, 0.35)
			l.visible = false
			neon.add_child(l)
			neon_lights.append(l)

	# 2. Setup led_atas (garis LED biru di pinggir atas kedua dinding)
	if led_atas != null:
		led_atas_mat = StandardMaterial3D.new()
		led_atas_mat.albedo_color = Color(0.88, 0.94, 1.0)
		led_atas_mat.emission_enabled = true
		led_atas_mat.emission = Color(0.15, 0.72, 1.0)
		led_atas_mat.emission_energy_multiplier = 0.0

		var led_mesh = led_atas.find_child("LedStripAtas", true, false)
		if led_mesh is MeshInstance3D:
			led_mesh.set_surface_override_material(0, led_atas_mat)

		var titik_lampu = [
			Vector3(-3.5, 3.6, -5.2),
			Vector3(0.0, 3.6, -5.2),
			Vector3(3.5, 3.6, -5.2),
			Vector3(-5.2, 3.6, -3.5),
			Vector3(-5.2, 3.6, 0.0),
			Vector3(-5.2, 3.6, 3.5)
		]
		for pos in titik_lampu:
			var l = OmniLight3D.new()
			l.light_color = Color(0.18, 0.68, 1.0)
			l.light_energy = 1.3
			l.omni_range = 5.5
			l.position = pos
			l.visible = false
			led_atas.add_child(l)
			neon_lights.append(l)

	# 3. Tambah pancaran cahaya ungu/pink lembut di rak_dinding & lemari_led saat gelap!
	if rak_dinding != null:
		var l_rak = OmniLight3D.new()
		l_rak.light_color = Color(0.95, 0.28, 1.0)
		l_rak.light_energy = 1.2
		l_rak.omni_range = 3.2
		l_rak.position = Vector3(0, 0.0, 0.45)
		l_rak.visible = false
		rak_dinding.add_child(l_rak)
		neon_lights.append(l_rak)

	if lemari_led != null:
		var l_lem = OmniLight3D.new()
		l_lem.light_color = Color(0.92, 0.25, 1.0)
		l_lem.light_energy = 1.4
		l_lem.omni_range = 3.6
		l_lem.position = Vector3(0, 1.4, 0.55)
		l_lem.visible = false
		lemari_led.add_child(l_lem)
		neon_lights.append(l_lem)

	# 4. Lampu LED biru di belakang headboard & LED pink kolong kasur_modern!
	if kasur_modern != null:
		var l_head = OmniLight3D.new()
		l_head.light_color = Color(0.18, 0.72, 1.0)
		l_head.light_energy = 1.1
		l_head.omni_range = 2.8
		l_head.position = Vector3(0, 1.05, -0.95)
		l_head.visible = false
		kasur_modern.add_child(l_head)
		neon_lights.append(l_head)

		var l_under = OmniLight3D.new()
		l_under.light_color = Color(1.0, 0.30, 0.85)
		l_under.light_energy = 1.2
		l_under.omni_range = 2.6
		l_under.position = Vector3(-1.05, 0.15, 0.1)
		l_under.visible = false
		kasur_modern.add_child(l_under)
		neon_lights.append(l_under)

	# 5. Cahaya RGB pink-ungu & biru dari pc_setup saat lampu kamar dimatikan!
	if pc_setup != null:
		var l_pc1 = OmniLight3D.new()
		l_pc1.light_color = Color(0.85, 0.32, 1.0)
		l_pc1.light_energy = 1.4
		l_pc1.omni_range = 3.5
		l_pc1.position = Vector3(0.1, 1.2, 0.3)
		l_pc1.visible = false
		pc_setup.add_child(l_pc1)
		neon_lights.append(l_pc1)

		var l_pc2 = OmniLight3D.new()
		l_pc2.light_color = Color(0.25, 0.78, 1.0)
		l_pc2.light_energy = 1.1
		l_pc2.omni_range = 3.2
		l_pc2.position = Vector3(-0.9, 1.1, 0.2)
		l_pc2.visible = false
		pc_setup.add_child(l_pc2)
		neon_lights.append(l_pc2)

func _process(_delta):
	if player == null:
		return

	var pos_player = Vector2(player.global_position.x, player.global_position.z)
	var pos_saklar = Vector2(global_position.x, global_position.z)
	ui_panel.visible = pos_player.distance_to(pos_saklar) <= jarak_interaksi

func _unhandled_input(event):
	if player == null:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		var pos_player = Vector2(player.global_position.x, player.global_position.z)
		var pos_saklar = Vector2(global_position.x, global_position.z)
		if pos_player.distance_to(pos_saklar) <= jarak_interaksi:
			toggle_lampu()

func toggle_lampu():
	lampu_nyala = !lampu_nyala
	if lampu != null:
		lampu.visible = lampu_nyala
	if env != null and env.environment != null:
		env.environment.ambient_light_energy = 0.3 if lampu_nyala else 0.05

	var neon_aktif = not lampu_nyala
	if neon_mat != null:
		neon_mat.emission_energy_multiplier = 3.5 if neon_aktif else 0.0
	if led_atas_mat != null:
		led_atas_mat.emission_energy_multiplier = 4.0 if neon_aktif else 0.0
	for l in neon_lights:
		l.visible = neon_aktif

	label_info.text = "[E] Matikan Lampu" if lampu_nyala else "[E] Nyalakan Lampu"
