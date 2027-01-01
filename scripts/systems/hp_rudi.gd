extends Node

# ==========================================================
# RUDIPHONE OS - Smartphone Interaktif Lengkap & Modular
# Tekan [TAB] atau klik tombol HP di pojok kanan bawah!
# ==========================================================

var hp_terbuka = false
var app_aktif = "home"
var wallpaper_idx = 0

# Batas harian konten HP (reset otomatis saat ganti hari!)
var hari_terakhir_reset = 1
var sisa_tiktak = 2
var sisa_instaklik = 2
var sudah_klaim_sponsor = false

const WALLPAPERS = [
	["Gold Sunset", "res://assets/ui/phone/wp_gold.png"],
	["Cyber RGB", "res://assets/ui/phone/wp_cyber.png"],
	["Midnight Ocean", "res://assets/ui/phone/wp_ocean.png"]
]

const MENU_GOMAKAN = [
	["Kopi Susu Gula Aren", 12000, 20, "Bikin mata melek pas live!", "kopi_susu"],
	["Mie Instan + Telor", 15000, 28, "Makanan wajib anak kos & streamer.", "mie_instan"],
	["Nasi Goreng Spesial", 22000, 42, "Kenyang maksimal sampai subuh!", "nasi_goreng"],
	["Energy Drink RGB", 28000, 58, "Stamina ngebut buat maraton live!", "energy_rgb"]
]

var root_node: Node
var player_node: Node
var saklar_node: Node
var pc_node: Node
var audio_hp: AudioStreamPlayer
var sfx_hp: AudioStreamPlayer
var lagu_hp_aktif = ""
var hp_3d_attach: BoneAttachment3D
var hp_3d_light: OmniLight3D

# UI Utama Smartphone
var ui_layer: CanvasLayer
var btn_toggle_hp: Button
var phone_shell: Control
var wp_rect: TextureRect
var lbl_status_jam: Label
var lbl_home_jam: Label
var lbl_home_tgl: Label
var home_view: VBoxContainer
var app_view: PanelContainer
var lbl_app_title: Label
var app_scroll_box: VBoxContainer
var lbl_toast: PanelContainer
var lbl_toast_txt: Label

var y_terbuka = 0.0
var y_tertutup = 0.0

func _ready():
	root_node = get_parent()
	player_node = root_node.get_node_or_null("Player")
	saklar_node = root_node.get_node_or_null("saklar_lampu")
	pc_node = root_node.get_node_or_null("pc_setup")
	_buat_audio()
	_buat_ui_hp()

func _buat_audio():
	audio_hp = AudioStreamPlayer.new()
	audio_hp.volume_db = -10.0
	audio_hp.finished.connect(func():
		if lagu_hp_aktif != "" and audio_hp.stream != null:
			audio_hp.play()
	)
	add_child(audio_hp)

	sfx_hp = AudioStreamPlayer.new()
	sfx_hp.volume_db = -5.0
	add_child(sfx_hp)

func _sfx(path: String):
	var st = load(path)
	if st != null:
		sfx_hp.stream = st
		sfx_hp.play()

func _st(bg: Color, border: Color = Color(0, 0, 0, 0), rad: int = 12, bw: int = 0, ph: int = 10, pv: int = 8) -> StyleBoxFlat:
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

func _fmt_rp(n: int) -> String:
	var s = str(abs(n))
	var out = ""
	var c = 0
	for i in range(s.length() - 1, -1, -1):
		if c > 0 and c % 3 == 0:
			out = "." + out
		out = s[i] + out
		c += 1
	return ("-Rp " + out) if n < 0 else ("Rp " + out)

func _buat_ui_hp():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 18
	add_child(ui_layer)

	# 1. Tombol Ikon HP Mini di Pojok Kanan Bawah HUD (tanpa teks, langsung touch/klik!)
	btn_toggle_hp = Button.new()
	btn_toggle_hp.text = ""
	btn_toggle_hp.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_toggle_hp.anchor_left = 1.0
	btn_toggle_hp.anchor_right = 1.0
	btn_toggle_hp.anchor_top = 1.0
	btn_toggle_hp.anchor_bottom = 1.0
	btn_toggle_hp.offset_left = -88
	btn_toggle_hp.offset_right = -20
	btn_toggle_hp.offset_top = -90
	btn_toggle_hp.offset_bottom = -22
	var hp_sn = _st(Color(1.0, 0.85, 0.24, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 8, 8)
	hp_sn.shadow_color = Color(0.08, 0.08, 0.10, 1.0); hp_sn.shadow_size = 1; hp_sn.shadow_offset = Vector2(4, 4)
	var hp_sh = _st(Color(1.0, 0.91, 0.42, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 8, 8)
	hp_sh.shadow_color = Color(0.08, 0.08, 0.10, 1.0); hp_sh.shadow_size = 1; hp_sh.shadow_offset = Vector2(4, 4)
	btn_toggle_hp.add_theme_stylebox_override("normal", hp_sn)
	btn_toggle_hp.add_theme_stylebox_override("hover", hp_sh)
	btn_toggle_hp.add_theme_stylebox_override("pressed", hp_sh)
	btn_toggle_hp.pressed.connect(toggle_hp)
	ui_layer.add_child(btn_toggle_hp)

	var ico_hp = TextureRect.new()
	ico_hp.set_anchors_preset(Control.PRESET_FULL_RECT)
	ico_hp.offset_left = 8
	ico_hp.offset_right = -8
	ico_hp.offset_top = 6
	ico_hp.offset_bottom = -6
	ico_hp.texture = load("res://assets/ui/phone/btn_hp_icon.png")
	ico_hp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico_hp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico_hp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_toggle_hp.add_child(ico_hp)

	# 2. Wadah Frame Smartphone (di sisi kanan bawah, slide-up mulus!)
	phone_shell = Control.new()
	phone_shell.anchor_left = 1.0
	phone_shell.anchor_right = 1.0
	phone_shell.anchor_top = 1.0
	phone_shell.anchor_bottom = 1.0
	phone_shell.offset_left = -336
	phone_shell.offset_right = -20
	y_terbuka = -616.0
	y_tertutup = 40.0
	phone_shell.offset_top = y_tertutup
	phone_shell.offset_bottom = y_tertutup + 596.0
	phone_shell.visible = false
	ui_layer.add_child(phone_shell)

	# Tombol Fisik Samping Kiri (Volume) & Kanan (Power)
	var btn_vol1 = ColorRect.new()
	btn_vol1.color = Color(0.28, 0.30, 0.36)
	btn_vol1.position = Vector2(-3, 120)
	btn_vol1.size = Vector2(4, 34)
	phone_shell.add_child(btn_vol1)

	var btn_vol2 = ColorRect.new()
	btn_vol2.color = Color(0.28, 0.30, 0.36)
	btn_vol2.position = Vector2(-3, 162)
	btn_vol2.size = Vector2(4, 34)
	phone_shell.add_child(btn_vol2)

	var btn_pwr = ColorRect.new()
	btn_pwr.color = Color(0.28, 0.30, 0.36)
	btn_pwr.position = Vector2(315, 140)
	btn_pwr.size = Vector2(4, 52)
	phone_shell.add_child(btn_pwr)

	# Bezel Luar Titanium / Hitam Mengilap
	var bezel = PanelContainer.new()
	bezel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var b_style = _st(Color(0.05, 0.055, 0.07, 1.0), Color(0.42, 0.44, 0.50, 0.95), 40, 4, 10, 10)
	b_style.shadow_color = Color(0, 0, 0, 0.72)
	b_style.shadow_size = 24
	bezel.add_theme_stylebox_override("panel", b_style)
	phone_shell.add_child(bezel)

	# Layar Dalam Smartphone (clip_children agar wallpaper melengkung rapi di sudut!)
	var screen = PanelContainer.new()
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	screen.add_theme_stylebox_override("panel", _st(Color(0.04, 0.04, 0.06, 1.0), Color(0, 0, 0, 0), 32, 0, 0, 0))
	bezel.add_child(screen)

	var screen_root = Control.new()
	screen_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(screen_root)

	# Wallpaper HP (Gold Sunset ala referensi iPhone!)
	wp_rect = TextureRect.new()
	wp_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	wp_rect.texture = load(WALLPAPERS[0][1])
	wp_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wp_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	screen_root.add_child(wp_rect)

	# Layout Vertikal Layar HP (Status Bar + Isi + Home Bar)
	var main_v = VBoxContainer.new()
	main_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_v.add_theme_constant_override("separation", 4)
	screen_root.add_child(main_v)

	# --- STATUS BAR + DYNAMIC ISLAND NOTCH ---
	var status_pad = MarginContainer.new()
	status_pad.add_theme_constant_override("margin_left", 18)
	status_pad.add_theme_constant_override("margin_right", 16)
	status_pad.add_theme_constant_override("margin_top", 10)
	main_v.add_child(status_pad)

	var status_h = HBoxContainer.new()
	status_pad.add_child(status_h)

	lbl_status_jam = Label.new()
	lbl_status_jam.text = "18:50"
	lbl_status_jam.custom_minimum_size = Vector2(54, 0)
	lbl_status_jam.add_theme_font_size_override("font_size", 12)
	lbl_status_jam.add_theme_color_override("font_color", Color(1, 1, 1))
	status_h.add_child(lbl_status_jam)

	var sp1 = Control.new()
	sp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_h.add_child(sp1)

	# Dynamic Island / Notch dengan lensa kamera depan
	var notch = PanelContainer.new()
	notch.custom_minimum_size = Vector2(90, 22)
	notch.add_theme_stylebox_override("panel", _st(Color(0.02, 0.02, 0.03, 1.0), Color(0.18, 0.20, 0.24, 0.8), 11, 1, 8, 2))
	status_h.add_child(notch)

	var nh = HBoxContainer.new()
	nh.alignment = BoxContainer.ALIGNMENT_END
	notch.add_child(nh)
	var lens = PanelContainer.new()
	lens.custom_minimum_size = Vector2(10, 10)
	lens.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lens.add_theme_stylebox_override("panel", _st(Color(0.08, 0.14, 0.26, 1.0), Color(0.28, 0.42, 0.65, 0.7), 5, 1, 0, 0))
	nh.add_child(lens)

	var sp2 = Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_h.add_child(sp2)

	var lbl_sig = Label.new()
	lbl_sig.text = "5G 🔋"
	lbl_sig.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_sig.custom_minimum_size = Vector2(54, 0)
	lbl_sig.add_theme_font_size_override("font_size", 11)
	lbl_sig.add_theme_color_override("font_color", Color(1, 1, 1))
	status_h.add_child(lbl_sig)

	# --- AREA TENGAH: HOME SCREEN vs APP VIEW ---
	var content_slot = Control.new()
	content_slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_v.add_child(content_slot)

	_buat_home_screen(content_slot)
	_buat_app_view(content_slot)

	# Toast Notifikasi Melayang di dalam HP
	lbl_toast = PanelContainer.new()
	lbl_toast.anchor_left = 0.08
	lbl_toast.anchor_right = 0.92
	lbl_toast.anchor_top = 0.08
	lbl_toast.anchor_bottom = 0.08
	lbl_toast.offset_top = 28
	lbl_toast.offset_bottom = 64
	lbl_toast.visible = false
	lbl_toast.add_theme_stylebox_override("panel", _st(Color(0.08, 0.09, 0.14, 0.95), Color(0.95, 0.76, 0.30, 0.9), 12, 1, 10, 6))
	screen_root.add_child(lbl_toast)

	lbl_toast_txt = Label.new()
	lbl_toast_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_toast_txt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_toast_txt.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_toast_txt.add_theme_font_size_override("font_size", 11)
	lbl_toast_txt.add_theme_color_override("font_color", Color(1, 1, 1))
	lbl_toast.add_child(lbl_toast_txt)

	# --- HOME INDICATOR BAR DI BAWAH (Klik: Kembali ke Home, atau Tutup HP jika sudah di Home!) ---
	var home_bar_wrap = CenterContainer.new()
	home_bar_wrap.custom_minimum_size = Vector2(0, 26)
	main_v.add_child(home_bar_wrap)

	var btn_home_bar = Button.new()
	btn_home_bar.custom_minimum_size = Vector2(130, 22)
	btn_home_bar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_home_bar.add_theme_stylebox_override("normal", _st(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, 0, 0))
	btn_home_bar.add_theme_stylebox_override("hover", _st(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 10, 0, 0, 0))
	btn_home_bar.add_theme_stylebox_override("pressed", _st(Color(1, 1, 1, 0.15), Color(0, 0, 0, 0), 10, 0, 0, 0))
	btn_home_bar.pressed.connect(func():
		if app_aktif != "home":
			_ke_home()
		else:
			paksa_tutup()
	)
	home_bar_wrap.add_child(btn_home_bar)

	var pill_center = CenterContainer.new()
	pill_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pill_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_home_bar.add_child(pill_center)

	var pill_vis = PanelContainer.new()
	pill_vis.custom_minimum_size = Vector2(108, 6)
	pill_vis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill_vis.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.85), Color(0, 0, 0, 0), 3, 0, 0, 0))
	pill_center.add_child(pill_vis)

func _buat_ikon_app(path_ikon: String, nama: String, aksi: Callable, tampil_nama: bool = true) -> VBoxContainer:
	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(60, 74 if tampil_nama else 54)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 3)

	var btn = TextureButton.new()
	btn.texture_normal = load(path_ikon)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.custom_minimum_size = Vector2(50, 50)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(aksi)
	box.add_child(btn)

	if tampil_nama:
		var l = Label.new()
		l.text = nama
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 10)
		l.add_theme_color_override("font_color", Color(1, 1, 1))
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
		l.add_theme_constant_override("shadow_offset_x", 1)
		l.add_theme_constant_override("shadow_offset_y", 1)
		box.add_child(l)
	return box

func _buat_home_screen(parent: Control):
	home_view = VBoxContainer.new()
	home_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	home_view.add_theme_constant_override("separation", 8)
	parent.add_child(home_view)

	# Widget Jam & Tanggal Elegan di Atas (ala iOS Lock/Home Widget)
	var widget_pad = MarginContainer.new()
	widget_pad.add_theme_constant_override("margin_top", 10)
	widget_pad.add_theme_constant_override("margin_bottom", 8)
	home_view.add_child(widget_pad)

	var wv = VBoxContainer.new()
	wv.alignment = BoxContainer.ALIGNMENT_CENTER
	wv.add_theme_constant_override("separation", 0)
	widget_pad.add_child(wv)

	lbl_home_jam = Label.new()
	lbl_home_jam.text = "18:50"
	lbl_home_jam.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_home_jam.add_theme_font_size_override("font_size", 42)
	lbl_home_jam.add_theme_color_override("font_color", Color(1, 1, 1))
	lbl_home_jam.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	lbl_home_jam.add_theme_constant_override("shadow_offset_y", 2)
	wv.add_child(lbl_home_jam)

	lbl_home_tgl = Label.new()
	lbl_home_tgl.text = "Jumat, 1 Jan 2027"
	lbl_home_tgl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_home_tgl.add_theme_font_size_override("font_size", 12)
	lbl_home_tgl.add_theme_color_override("font_color", Color(1, 0.94, 0.84, 0.92))
	wv.add_child(lbl_home_tgl)

	# Grid 4x2 Aplikasi Parodi Utama
	var grid_pad = MarginContainer.new()
	grid_pad.add_theme_constant_override("margin_left", 16)
	grid_pad.add_theme_constant_override("margin_right", 16)
	home_view.add_child(grid_pad)

	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 12)
	grid_pad.add_child(grid)

	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_watsup.png", "WatsUp", func(): _buka_app("watsup")))
	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_gomakan.png", "GoMakan", func(): _buka_app("gomakan")))
	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_dompetku.png", "DompetKu", func(): _buka_app("dompetku")))
	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_tiktak.png", "TikTak", func(): _buka_app("tiktak")))
	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_instaklik.png", "Instaklik", func(): _buka_app("instaklik")))
	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_belanjain.png", "BelanjaIn", func(): _buka_app("belanjain")))
	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_smarthome.png", "KamarKu", func(): _buka_app("kamarku")))
	grid.add_child(_buat_ikon_app("res://assets/ui/phone/hp_kalender.png", "Kalender", func(): _buka_app("kalender")))

	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_view.add_child(spacer)

	# Dock Kaca Buram di Bawah (4 Ikon Utama seperti referensi!)
	var dock_pad = MarginContainer.new()
	dock_pad.add_theme_constant_override("margin_left", 12)
	dock_pad.add_theme_constant_override("margin_right", 12)
	dock_pad.add_theme_constant_override("margin_bottom", 4)
	home_view.add_child(dock_pad)

	var dock = PanelContainer.new()
	dock.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.20), Color(1, 1, 1, 0.28), 22, 1, 8, 8))
	dock_pad.add_child(dock)

	var dh = HBoxContainer.new()
	dh.alignment = BoxContainer.ALIGNMENT_CENTER
	dh.add_theme_constant_override("separation", 6)
	dock.add_child(dh)

	dh.add_child(_buat_ikon_app("res://assets/ui/phone/hp_telepon.png", "Panggil", func(): _buka_app("telepon"), false))
	dh.add_child(_buat_ikon_app("res://assets/ui/phone/hp_ruditube.png", "RudiTube", func(): _buka_app("ruditube"), false))
	dh.add_child(_buat_ikon_app("res://assets/ui/phone/hp_spotifly.png", "Spotifly", func(): _buka_app("spotifly"), false))
	dh.add_child(_buat_ikon_app("res://assets/ui/phone/hp_setelan.png", "Setelan", func(): _buka_app("setelan"), false))

func _buat_app_view(parent: Control):
	app_view = PanelContainer.new()
	app_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	app_view.visible = false
	app_view.add_theme_stylebox_override("panel", _st(Color(0.08, 0.09, 0.13, 0.97), Color(0, 0, 0, 0), 0, 0, 12, 8))
	parent.add_child(app_view)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	app_view.add_child(v)

	# Header Aplikasi (Tombol Back ‹ + Judul App)
	var head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	v.add_child(head)

	var btn_back = Button.new()
	btn_back.text = " ‹ Home "
	btn_back.add_theme_stylebox_override("normal", _st(Color(1, 1, 1, 0.10), Color(0, 0, 0, 0), 8, 0, 8, 3))
	btn_back.add_theme_stylebox_override("hover", _st(Color(1, 1, 1, 0.22), Color(0, 0, 0, 0), 8, 0, 8, 3))
	btn_back.add_theme_font_size_override("font_size", 11)
	btn_back.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
	btn_back.pressed.connect(_ke_home)
	head.add_child(btn_back)

	lbl_app_title = Label.new()
	lbl_app_title.text = "App"
	lbl_app_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_app_title.add_theme_font_size_override("font_size", 15)
	lbl_app_title.add_theme_color_override("font_color", Color(1, 1, 1))
	head.add_child(lbl_app_title)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(1, 1, 1, 0.12)
	v.add_child(sep)

	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	app_scroll_box = VBoxContainer.new()
	app_scroll_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	app_scroll_box.add_theme_constant_override("separation", 8)
	sc.add_child(app_scroll_box)

func _toast(pesan: String):
	lbl_toast_txt.text = pesan
	lbl_toast.visible = true
	lbl_toast.modulate.a = 1.0
	var tw = create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(lbl_toast, "modulate:a", 0.0, 0.4)
	tw.finished.connect(func(): lbl_toast.visible = false)

func _cek_reset_harian():
	if root_node != null and "hari" in root_node and root_node.hari != hari_terakhir_reset:
		hari_terakhir_reset = root_node.hari
		sisa_tiktak = 2
		sisa_instaklik = 2
		sudah_klaim_sponsor = false

func _bersihkan_isi_app():
	for c in app_scroll_box.get_children():
		c.queue_free()

func _tambah_kartu(judul: String, sub: String, warna: Color = Color(0.14, 0.16, 0.22, 1.0), tombol_teks: String = "", aksi: Callable = Callable()):
	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _st(warna, Color(1, 1, 1, 0.10), 12, 1, 10, 8))
	app_scroll_box.add_child(card)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	card.add_child(v)

	var l1 = Label.new()
	l1.text = judul
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD
	l1.add_theme_font_size_override("font_size", 12)
	l1.add_theme_color_override("font_color", Color(1, 1, 1))
	v.add_child(l1)

	if sub != "":
		var l2 = Label.new()
		l2.text = sub
		l2.autowrap_mode = TextServer.AUTOWRAP_WORD
		l2.add_theme_font_size_override("font_size", 11)
		l2.add_theme_color_override("font_color", Color(0.76, 0.80, 0.90))
		v.add_child(l2)

	if tombol_teks != "":
		var b = Button.new()
		b.text = tombol_teks
		b.custom_minimum_size = Vector2(0, 28)
		b.add_theme_stylebox_override("normal", _st(Color(0.22, 0.56, 0.96, 1.0), Color(0, 0, 0, 0), 8, 0, 8, 4))
		b.add_theme_stylebox_override("hover", _st(Color(0.30, 0.65, 1.0, 1.0), Color(0, 0, 0, 0), 8, 0, 8, 4))
		b.add_theme_font_size_override("font_size", 11)
		b.add_theme_color_override("font_color", Color(1, 1, 1))
		if aksi.is_valid():
			b.pressed.connect(aksi)
		v.add_child(b)

func _ke_home():
	app_aktif = "home"
	home_view.visible = true
	app_view.visible = false

func _buka_app(id: String):
	_cek_reset_harian()
	app_aktif = id
	home_view.visible = false
	app_view.visible = true
	_bersihkan_isi_app()

	if id == "watsup":
		lbl_app_title.text = "WatsUp"
		_tambah_kartu("👩 Ibu", "\"Rud, jangan begadang terus ya nak. Maksimal jam 4 pagi harus udah tidur!\"", Color(0.11, 0.22, 0.16, 1.0))
		_tambah_kartu("🎮 Budi (Teman Mabar)", "\"Woy Rud! Jam 7 malam nanti live horror gak? Gua siap nonton nih!\"", Color(0.14, 0.16, 0.24, 1.0))
		if not sudah_klaim_sponsor:
			_tambah_kartu("💼 KopiKenceng Sponsor", "\"Halo Rudi! Ada bonus endorse harian Rp 8.000 buat kamu hari ini!\"", Color(0.22, 0.18, 0.10, 1.0), "Klaim Rp 8.000", func():
				sudah_klaim_sponsor = true
				if root_node != null and root_node.has_method("tambah_uang"):
					root_node.tambah_uang(8000, "Endorse WatsUp")
				_sfx("res://assets/audio/sfx_notif.wav")
				_toast("Bonus Endorse +Rp 8.000 masuk!")
				_buka_app("watsup")
			)
		else:
			_tambah_kartu("💼 KopiKenceng Sponsor", "\"Bonus endorse hari ini sudah kamu klaim. Cek lagi besok ya!\"", Color(0.13, 0.15, 0.20, 1.0))

	elif id == "gomakan":
		lbl_app_title.text = "GoMakan"
		var saldo_s = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
		_tambah_kartu("🛵 Pesan Makanan & Minuman", "Saldo: " + saldo_s + "  •  Langsung antar ke kamar!", Color(0.24, 0.12, 0.10, 1.0))
		for m in MENU_GOMAKAN:
			var nama_m: String = m[0]
			var harga_m: int = m[1]
			var stm_m: int = m[2]
			var desc_m: String = m[3]
			var id_item_m: String = m[4]
			_tambah_kartu(nama_m + "  (+" + str(stm_m) + " Stamina)", desc_m, Color(0.14, 0.15, 0.21, 1.0), "Beli ke Tas • " + _fmt_rp(harga_m), func():
				if root_node == null or not ("uang" in root_node):
					return
				if root_node.uang < harga_m:
					_sfx("res://assets/audio/sfx_fail.wav")
					_toast("Saldo kurang! Butuh " + _fmt_rp(harga_m))
					return
				root_node.tambah_uang(-harga_m, "GoMakan: " + nama_m)
				var tas = root_node.get_node_or_null("TasRudi")
				if tas != null and tas.has_method("tambah_item"):
					tas.tambah_item(id_item_m, 1)
				elif root_node.has_method("tambah_energi"):
					root_node.tambah_energi(stm_m)
				_sfx("res://assets/audio/sfx_notif.wav")
				_toast("Masuk ke Tas: " + nama_m + "!")
				_buka_app("gomakan")
			)

	elif id == "dompetku":
		lbl_app_title.text = "DompetKu"
		var sld = root_node.uang if (root_node != null and "uang" in root_node) else 0
		_tambah_kartu("💳 SALDO AKTIF", _fmt_rp(sld) + "\nAkun: RUDI LIVE (Terverifikasi)", Color(0.10, 0.22, 0.34, 1.0))
		if root_node != null and "riwayat_transaksi" in root_node and root_node.riwayat_transaksi.size() > 0:
			var list_t = root_node.riwayat_transaksi
			for i in range(list_t.size() - 1, max(-1, list_t.size() - 7), -1):
				var t = list_t[i]
				_tambah_kartu(t["ket"], t["nominal"] + "  •  " + t["jam"], Color(0.13, 0.15, 0.20, 1.0))
		else:
			_tambah_kartu("Riwayat Transaksi", "Belum ada transaksi hari ini.", Color(0.13, 0.15, 0.20, 1.0))

	elif id == "tiktak":
		lbl_app_title.text = "TikTak"
		_tambah_kartu("🎬 Upload Klip Pendek (15 detik)", "Sisa upload hari ini: " + str(sisa_tiktak) + " / 2\nBiaya: -10 Stamina\nHadiah: +Subs & AdSense acak!", Color(0.18, 0.10, 0.22, 1.0), "Upload Video Sekarang" if sisa_tiktak > 0 else "Batas Harian Habis", func():
			if sisa_tiktak <= 0:
				_toast("Besok upload lagi ya!")
				return
			if root_node != null and root_node.has_method("pakai_energi") and not root_node.pakai_energi(10):
				_sfx("res://assets/audio/sfx_fail.wav")
				_toast("Stamina kurang! Pesan GoMakan / tidur dulu.")
				return
			sisa_tiktak -= 1
			var d_sub = randi_range(2, 6)
			var d_rp = randi_range(2500, 6500)
			if root_node.has_method("tambah_subs"): root_node.tambah_subs(d_sub)
			if root_node.has_method("tambah_uang"): root_node.tambah_uang(d_rp, "AdSense TikTak")
			_sfx("res://assets/audio/sfx_notif.wav")
			_toast("FYP! +" + str(d_sub) + " Subs & " + _fmt_rp(d_rp))
			_buka_app("tiktak")
		)

	elif id == "instaklik":
		lbl_app_title.text = "Instaklik"
		_tambah_kartu("📸 Posting Foto Setup & Story", "Sisa posting hari ini: " + str(sisa_instaklik) + " / 2\nBiaya: -5 Stamina\nBikin fans makin kenal kamarmu!", Color(0.24, 0.12, 0.20, 1.0), "Post Story Kamar RGB" if sisa_instaklik > 0 else "Batas Harian Habis", func():
			if sisa_instaklik <= 0:
				_toast("Sudah posting 2x hari ini!")
				return
			if root_node != null and root_node.has_method("pakai_energi") and not root_node.pakai_energi(5):
				_sfx("res://assets/audio/sfx_fail.wav")
				_toast("Stamina kurang!")
				return
			sisa_instaklik -= 1
			var d_sub = randi_range(1, 4)
			var likes = randi_range(35, 180)
			if root_node.has_method("tambah_subs"): root_node.tambah_subs(d_sub)
			_sfx("res://assets/audio/sfx_notif.wav")
			_toast("❤️ " + str(likes) + " Likes • +" + str(d_sub) + " Subs!")
			_buka_app("instaklik")
		)

	elif id == "belanjain":
		lbl_app_title.text = "BelanjaIn"
		_tambah_kartu("🛍️ Katalog Gear Streaming", "Upgrade Mic, Webcam 4K, dan Internet Fiber bisa dilakukan di PC (RudiShop).", Color(0.10, 0.22, 0.18, 1.0))
		if pc_node != null and "lv_mic" in pc_node:
			_tambah_kartu("Status Gear Kamu", "• Mic Condenser: Lv." + str(pc_node.lv_mic) + " / 5\n• Webcam 4K: Lv." + str(pc_node.lv_cam) + " / 5\n• Internet Fiber: Lv." + str(pc_node.lv_net) + " / 5", Color(0.14, 0.16, 0.22, 1.0))
		_tambah_kartu("⚡ Voucher Promo Story (+8 Subs)", "Simpan di Tas & pakai kapan saja buat naikkan Subs!", Color(0.16, 0.14, 0.24, 1.0), "Beli ke Tas • Rp 18.000", func():
			if root_node == null or root_node.uang < 18000:
				_sfx("res://assets/audio/sfx_fail.wav")
				_toast("Saldo belum cukup (butuh Rp 18.000)")
				return
			root_node.tambah_uang(-18000, "BelanjaIn: Voucher")
			var tas = root_node.get_node_or_null("TasRudi")
			if tas != null and tas.has_method("tambah_item"):
				tas.tambah_item("voucher_promo", 1)
			else:
				root_node.tambah_subs(8)
			_sfx("res://assets/audio/sfx_notif.wav")
			_toast("Voucher masuk ke Tas!")
		)

	elif id == "kamarku":
		lbl_app_title.text = "KamarKu Smart"
		var nyala = saklar_node != null and "lampu_nyala" in saklar_node and saklar_node.lampu_nyala
		var status_t = "Lampu Utama: NYALA\nMode RGB: NONAKTIF" if nyala else "Lampu Utama: MATI\nMode RGB: ✨ AKTIF (+25% Bonus Live!)"
		_tambah_kartu("💡 Kontrol Pencahayaan Kamar", status_t, Color(0.16, 0.12, 0.28, 1.0), "Matikan Lampu (Mode RGB)" if nyala else "Nyalakan Lampu Utama", func():
			if saklar_node != null and saklar_node.has_method("toggle_lampu"):
				saklar_node.toggle_lampu()
				_sfx("res://assets/audio/sfx_notif.wav")
				_toast("Lampu kamar diubah dari HP!")
				_buka_app("kamarku")
		)

	elif id == "kalender":
		lbl_app_title.text = "Kalender 2027"
		var tgl_t = root_node.get_teks_tanggal() if (root_node != null and root_node.has_method("get_teks_tanggal")) else "Jumat, 1 Jan 2027"
		var jam_t = root_node.get_teks_jam() if (root_node != null and root_node.has_method("get_teks_jam")) else "18:50"
		_tambah_kartu("📅 Hari Ini", tgl_t + "\nJam Sekarang: " + jam_t, Color(0.24, 0.12, 0.14, 1.0))
		_tambah_kartu("⏰ Jadwal Rutin Streamer", "• Live Stream: 19:00 - 02:00\n• Jam Tidur: 22:00 - 04:00\n• Bangun: +7 jam dari tidur\n• Lewat 07:00 = Kesiangan!", Color(0.14, 0.16, 0.22, 1.0))

	elif id == "telepon":
		lbl_app_title.text = "Panggil"
		_tambah_kartu("👩 Ibu", "Keluarga", Color(0.14, 0.16, 0.22, 1.0), "📞 Telepon Ibu", func():
			_sfx("res://assets/audio/sfx_notif.wav")
			_toast("Ibu: \"Jangan lupa makan & jaga kesehatan ya Rud!\"")
		)
		_tambah_kartu("🎮 Budi Gaming", "Teman Mabar", Color(0.14, 0.16, 0.22, 1.0), "📞 Telepon Budi", func():
			_sfx("res://assets/audio/sfx_notif.wav")
			_toast("Budi: \"Gasss malam ini live lagi bang!\"")
		)
		_tambah_kartu("🌐 CS Internet Fiber", "Layanan 24 Jam", Color(0.14, 0.16, 0.22, 1.0), "📞 Cek Sinyal", func():
			_sfx("res://assets/audio/sfx_notif.wav")
			_toast("CS: \"Sinyal Fiber stabil 100% tanpa lag!\"")
		)

	elif id == "ruditube":
		lbl_app_title.text = "RudiTube"
		var subs = root_node.subscribers if (root_node != null and "subscribers" in root_node) else 0
		var rank = "Superstar" if subs >= 1000 else ("Pro Streamer" if subs >= 300 else ("Rising Star" if subs >= 100 else ("Creator Aktif" if subs >= 30 else "Pemula")))
		_tambah_kartu("▶ RUDI LIVE OFFICIAL", "Rank: " + rank + "\nSubscribers: " + str(subs), Color(0.26, 0.10, 0.14, 1.0))
		var live_x = pc_node.total_stream if (pc_node != null and "total_stream" in pc_node) else 0
		_tambah_kartu("📊 Ringkasan Channel", "Total Live Stream: " + str(live_x) + "x\nStatus Jadwal: " + ("SIAP LIVE!" if (root_node != null and root_node.boleh_stream()) else "Menunggu 19:00"), Color(0.14, 0.16, 0.22, 1.0))

	elif id == "spotifly":
		lbl_app_title.text = "Spotifly"
		_tambah_kartu("🎵 Pemutar Musik HP", "Sedang diputar: " + (lagu_hp_aktif if lagu_hp_aktif != "" else "Tidak ada"), Color(0.10, 0.24, 0.15, 1.0))
		for track in [
			["Lo-Fi Santai", "res://assets/audio/bgm_santai.wav"],
			["Akustik Gitar", "res://assets/audio/bgm_musik.wav"],
			["Ambience Horror", "res://assets/audio/bgm_horror.wav"]
		]:
			var tn: String = track[0]
			var tp: String = track[1]
			_tambah_kartu("🎶 " + tn, "Playlist Streamer Rudi", Color(0.14, 0.16, 0.22, 1.0), "▶ Putar", func():
				var st = load(tp)
				if st != null:
					audio_hp.stream = st
					audio_hp.play()
					lagu_hp_aktif = tn
					_toast("Memutar: " + tn)
					_buka_app("spotifly")
			)
		if lagu_hp_aktif != "":
			_tambah_kartu("⏹ Hentikan Musik", "", Color(0.24, 0.12, 0.14, 1.0), "Stop Musik", func():
				audio_hp.stop()
				lagu_hp_aktif = ""
				_toast("Musik dihentikan.")
				_buka_app("spotifly")
			)

	elif id == "setelan":
		lbl_app_title.text = "Setelan HP"
		_tambah_kartu("🖼️ Wallpaper RudiPhone", "Tema aktif: " + WALLPAPERS[wallpaper_idx][0], Color(0.14, 0.16, 0.22, 1.0), "Ganti Wallpaper", func():
			wallpaper_idx = (wallpaper_idx + 1) % WALLPAPERS.size()
			wp_rect.texture = load(WALLPAPERS[wallpaper_idx][1])
			_sfx("res://assets/audio/sfx_notif.wav")
			if root_node != null and root_node.has_method("simpan_game"):
				root_node.simpan_game()
			_toast("Wallpaper: " + WALLPAPERS[wallpaper_idx][0])
			_buka_app("setelan")
		)
		_tambah_kartu("💾 Simpan Data Game", "Progres uang, subs, jam, tanggal, gear & baju otomatis tersimpan.", Color(0.10, 0.22, 0.16, 1.0), "Simpan Sekarang", func():
			if root_node != null and root_node.has_method("simpan_game"):
				root_node.simpan_game()
				_sfx("res://assets/audio/sfx_notif.wav")
				_toast("Data berhasil disimpan!")
		)
		_tambah_kartu("🔄 Mulai Baru (Reset Save)", "Hapus semua progres dan mulai ulang dari Hari 1.", Color(0.24, 0.10, 0.12, 1.0), "Reset Data", func():
			if root_node != null and root_node.has_method("reset_save"):
				root_node.reset_save()
		)
		_tambah_kartu("🎮 Kontrol Game", "• WASD / Joystick: Jalan\n• [E] / Tap Prompt: Interaksi\n• [TAB] / Tombol HP: Buka HP\n• Home Bar / [ESC]: Tutup HP", Color(0.14, 0.16, 0.22, 1.0))

func _pastikan_hp_3d_di_tangan():
	if player_node == null:
		return
	var skel = player_node.find_child("GeneralSkeleton", true, false) as Skeleton3D
	if skel == null:
		return
	if is_instance_valid(hp_3d_attach) and hp_3d_attach.get_parent() == skel:
		return

	# Pasang BoneAttachment3D di tangan kanan Rudi (otomatis terpasang lagi kalau ganti baju!)
	hp_3d_attach = BoneAttachment3D.new()
	hp_3d_attach.name = "HpTanganAttachment"
	hp_3d_attach.bone_name = "RightHand"
	skel.add_child(hp_3d_attach)

	var hp_holder = Node3D.new()
	hp_holder.position = Vector3(-0.02, 0.08, 0.03)
	hp_holder.rotation_degrees = Vector3(-25, 165, 12)
	hp_3d_attach.add_child(hp_holder)

	var scene_hp = load("res://assets/int_rumah/hp_3d.glb") as PackedScene
	if scene_hp != null:
		var model_hp = scene_hp.instantiate()
		hp_holder.add_child(model_hp)

	# Sedikit cahaya lembut dari layar HP (menerangi wajah & tangan Rudi!)
	hp_3d_light = OmniLight3D.new()
	hp_3d_light.light_color = Color(0.64, 0.85, 1.0)
	hp_3d_light.light_energy = 0.85
	hp_3d_light.omni_range = 1.65
	hp_3d_light.position = Vector3(0.0, 0.02, 0.09)
	hp_holder.add_child(hp_3d_light)

	hp_3d_attach.visible = false

func _atur_anim_dan_hp_3d(buka: bool):
	if player_node == null:
		return
	_pastikan_hp_3d_di_tangan()
	if is_instance_valid(hp_3d_attach):
		hp_3d_attach.visible = buka
	if is_instance_valid(hp_3d_light):
		hp_3d_light.visible = buka

	var anim = player_node.get_node_or_null("rudi/AnimationPlayer") as AnimationPlayer
	if buka:
		if "sedang_tidur" in player_node:
			player_node.sedang_tidur = true
		if anim != null:
			if not anim.has_animation_library("Texting"):
				var lib = load("res://assets/animations/Texting.fbx")
				if lib is AnimationLibrary:
					anim.add_animation_library("Texting", lib)
			for nama in anim.get_animation_list():
				if "texting" in nama.to_lower():
					var clip = anim.get_animation(nama)
					if clip != null:
						clip.loop_mode = Animation.LOOP_LINEAR
					anim.play(nama, 0.2)
					break
	else:
		if "sedang_tidur" in player_node:
			player_node.sedang_tidur = false
		if anim != null and anim.has_animation("IdleV4_2(maya_head)"):
			anim.play("IdleV4_2(maya_head)", 0.2)

func toggle_hp():
	# Jangan buka HP saat layar PC sedang full-screen
	if pc_node != null and "menu_terbuka" in pc_node and pc_node.menu_terbuka:
		return
	if hp_terbuka:
		paksa_tutup()
		return
	hp_terbuka = true
	_ke_home()
	phone_shell.visible = true
	btn_toggle_hp.visible = false
	_atur_anim_dan_hp_3d(true)
	var tw = create_tween()
	tw.tween_property(phone_shell, "offset_top", y_terbuka, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(phone_shell, "offset_bottom", y_terbuka + 596.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func paksa_tutup():
	if not hp_terbuka and not phone_shell.visible:
		return
	hp_terbuka = false
	btn_toggle_hp.visible = true
	_atur_anim_dan_hp_3d(false)
	var tw = create_tween()
	tw.tween_property(phone_shell, "offset_top", y_tertutup, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(phone_shell, "offset_bottom", y_tertutup + 596.0, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.finished.connect(func():
		if not hp_terbuka:
			phone_shell.visible = false
	)

func _process(_delta):
	if root_node == null:
		return
	# Sembunyikan tombol HP saat sedang buka PC atau di Main Menu / Splash
	var menu_lain = (pc_node != null and "menu_terbuka" in pc_node and pc_node.menu_terbuka)
	var mm = root_node.get_node_or_null("MainMenu")
	if mm != null and "menu_terbuka" in mm and mm.menu_terbuka:
		menu_lain = true
	if root_node.get_node_or_null("SplashIntro") != null:
		menu_lain = true
	if menu_lain:
		if hp_terbuka:
			paksa_tutup()
		btn_toggle_hp.visible = false
		return
	elif not hp_terbuka:
		btn_toggle_hp.visible = true

	if hp_terbuka and root_node.has_method("get_teks_jam"):
		var j = root_node.get_teks_jam()
		lbl_status_jam.text = j
		lbl_home_jam.text = j
		if root_node.has_method("get_teks_tanggal"):
			lbl_home_tgl.text = root_node.get_teks_tanggal()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and hp_terbuka:
			paksa_tutup()
			get_viewport().set_input_as_handled()
