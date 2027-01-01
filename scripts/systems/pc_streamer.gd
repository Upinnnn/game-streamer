extends Node3D

const DataPertanyaan = preload("res://scripts/core/data_pertanyaan.gd")
const DataChat = preload("res://scripts/core/data_chat.gd")

var jarak_interaksi = 2.6
var menu_terbuka = false
var sedang_transisi = false
var sedang_live = false
var posisi_sebelum_duduk: Vector3

# Durasi Live Stream OOC (detik): minimal 5 menit (300d), maksimal 7 menit (420d)
const MIN_LIVE_DETIK = 300.0
const MAX_LIVE_DETIK = 420.0
const WAKTU_JAWAB_DETIK = 12.0

# Level Upgrade Gear & Statistik
var lv_mic = 1
var lv_cam = 1
var lv_net = 1
var total_stream = 0
var total_penghasilan = 0

# Tulang untuk pose duduk otomatis di kursi gaming (fallback jika anim Typing belum dimuat)
var pakai_pose_manual = false
var skel: Skeleton3D
var idx_l_thigh = -1
var idx_r_thigh = -1
var idx_l_shin = -1
var idx_r_shin = -1
var base_l_thigh: Quaternion
var base_r_thigh: Quaternion
var base_l_shin: Quaternion
var base_r_shin: Quaternion

@onready var root = get_parent()
@onready var player = get_parent().get_node_or_null("Player")
@onready var saklar = get_parent().get_node_or_null("saklar_lampu")
@onready var cam_utama = get_parent().get_node_or_null("Camera3D") as Camera3D

var cam_monitor: Camera3D
var cam_facecam: Camera3D
var facecam_vp: SubViewport

# Audio Players (BGM sesuai jenis konten + SFX notifikasi/gagal)
var audio_bgm: AudioStreamPlayer
var audio_sfx: AudioStreamPlayer

var ui_layer: CanvasLayer
var ui_prompt: PanelContainer
var ui_desktop: PanelContainer

# Jendela Aplikasi di atas Desktop
var win_obs: PanelContainer
var win_shop: PanelContainer
var win_channel: PanelContainer
var win_note: PanelContainer
var win_info: PanelContainer
var start_menu: PanelContainer
var lbl_info_title: Label
var lbl_info_body: Label
var icon_info_title: TextureRect
var musik_spotify_nyala = false

# Elemen dalam aplikasi
var lbl_rgb_bonus: Label
var lbl_status_obs: Label
var lbl_status_shop: Label
var lbl_stream_title: Label
var lbl_stream_sub: Label
var lbl_viewer: Label
var lbl_live_badge: Label
var lbl_timer_jawab: Label
var badge_style: StyleBoxFlat
var chat_list: RichTextLabel
var bar_live: ProgressBar
var bar_jawab: ProgressBar
var btn_stop_live: Button
var btn_upg_mic: Button
var btn_upg_cam: Button
var btn_upg_net: Button
var lbl_shop_saldo: Label
var lbl_lv_mic: Label
var lbl_lv_cam: Label
var lbl_lv_net: Label
var bar_lv_mic: ProgressBar
var bar_lv_cam: ProgressBar
var bar_lv_net: ProgressBar
var lbl_ch_rank: Label
var lbl_ch_subs: Label
var lbl_ch_live: Label
var lbl_ch_uang: Label
var lbl_ch_gear: Label
var box_vlog_pc: VBoxContainer
var lbl_vlog_status: Label
var sedang_upload_vlog: bool = false
var lbl_ch_next: Label
var bar_ch_rank: ProgressBar
var lbl_channel_info: Label
var lbl_taskbar_clock: Label
var konten_h: HBoxContainer
var box_pilihan: VBoxContainer
var btn_pilihan: Array[Button] = []

# State sesi Live Stream Real-Time (5-7 menit)
var live_judul = ""
var live_kategori = "santai"
var live_base_rp = 0
var live_base_sub = 0
var live_waktu_berjalan = 0.0
var live_hype = 45
var live_bonus_rp = 0
var live_bonus_sub = 0
var live_chat_cd = 0.0
var live_event_cd = 0.0
var sedang_tanya = false
var sisa_waktu_jawab = 0.0
var event_sekarang: Dictionary = {}
var antrean_kategori: Array = []
var antrean_umum: Array = []
var antrean_komen_biasa: Array = []
var antrean_thread_interaksi: Array = []
var antrean_balasan_aktif: Array = []

const CHAT_PENONTON = [
	["BudiGaming", "#58d68d", "Hadir bang Rudiii!"],
	["Siti_99", "#f5b041", "Kamar RGB-nya keren banget bang"],
	["BocilEpep", "#5dade2", "Bang mabar dong banggg"],
	["MasAgus", "#ec7063", "Baru mampir nih, salam kenal!"],
	["DindaChan", "#af7ac5", "Suara mic-nya enak didenger"],
	["Raka_ID", "#48c9b0", "WKWKWK santai banget streamnya"],
	["SultanSawer", "#f4d03f", "Semangat terus bang ngontennya!"],
	["KopiSusu", "#eb984e", "Nonton sambil ngopi dulu~"],
	["Nadia07", "#f1948a", "Bang sapa aku dong!"],
	["ProPlayer99", "#85c1e9", "Gas terus bang jangan kasih kendor!"],
	["WargaKos", "#a3e4d7", "Enak banget nemenin lembur"],
	["Dimas_21", "#f9e79f", "Bang udah makan belum?"]
]

const CHAT_AFK = [
	["BocilEpep", "#ec7063", "Bang kok diem aja sih?? AFK ya?"],
	["Siti_99", "#ec7063", "Yah dicuekin chat-nya..."],
	["Raka_ID", "#f5b041", "Streamer-nya nge-freeze wkwk"],
	["MasAgus", "#ec7063", "Cuek amat bang, gak dibaca komennya..."]
]

# 18 Pertanyaan & Momen Streamer Acak (Ekonomi realistis & seimbang!)
const EVENT_STREAM = [
	{
		"tanya": "Penonton toxic spam di chat:\n'Mainnya cupu banget bang, mending tidur!'",
		"opsi": [
			["Balas bercanda santai & ketawa", 10, 600, 1, "Siti_99", "#58d68d", "WKWK bang Rudi sabar banget, love!"],
			["Tantang balik 1v1 biar ramai!", 18, 1500, 2, "ProPlayer99", "#f4d03f", "GASSS!! KLIP INI BAKAL RAME!!"],
			["Marah-marah gak jelas", -12, 0, -1, "BocilEpep", "#ec7063", "Waduh serem bang jangan emosi..."]
		]
	},
	{
		"tanya": "SultanSawer nanya di chat:\n'Bang, kalau aku sawer mau nyanyi 1 bait gak?'",
		"opsi": [
			["GAS! Langsung nyanyi depan Facecam!", 18, 2500, 2, "SultanSawer", "#f4d03f", "[SAWERIA] GOKIL!! Mantap bang Rudi!!"],
			["Boleh, tapi lagu pelan aja ya", 10, 1200, 1, "DindaChan", "#af7ac5", "Asik suaranya adem banget bang~"],
			["Maaf, lagi fokus konten dulu", 3, 300, 0, "KopiSusu", "#eb984e", "Oke deh bang, tetap semangat!"]
		]
	},
	{
		"tanya": "Tiba-tiba ada momen kaget / jumpscare pas lagi live!",
		"opsi": [
			["Teriak kaget sampai hampir jatuh!", 16, 1400, 2, "Raka_ID", "#48c9b0", "WKWKWK NGAKAK PARAH KAGETNYA 😂"],
			["Sok cool & pura-pura gak kaget", 8, 500, 1, "MasAgus", "#5dade2", "Hahaha kelihatan tangannya gemeter"],
			["Langsung pause & diem lama", -8, 0, 0, "Nadia07", "#f1948a", "Kok malah diem bang, lanjut dong..."]
		]
	},
	{
		"tanya": "Penonton salfok sama kamarmu:\n'Bang spill setup PC & lampu RGB-nya dong!'",
		"opsi": [
			["Ceritain detail setup-nya dengan antusias!", 14, 1100, 2, "BudiGaming", "#58d68d", "Keren parah setup-nya! Auto subs!"],
			["Candaan: 'Rakitan modal nekat wkwk'", 12, 900, 1, "Raka_ID", "#f5b041", "Merendah untuk meroket nih bang 😂"],
			["Gak usah dibahas, lanjut aja", -8, 0, -1, "Siti_99", "#ec7063", "Yah pelit amat bang gak mau spill..."]
		]
	},
	{
		"tanya": "Koneksi internet sempat nge-lag 2 detik pas momen penting!",
		"opsi": [
			["Bikin candaan soal sinyal biar chat ketawa", 12, 800, 1, "KopiSusu", "#48c9b0", "Wkwk sinyal lokal penuh drama"],
			["Cepat cek router & minta maaf sopan", 8, 500, 1, "MasAgus", "#5dade2", "Aman bang udah lancar lagi kok!"],
			["Banting meja kesal ke kamera", -14, 0, -1, "DindaChan", "#ec7063", "Waduh kasihan mejanya bang..."]
		]
	},
	{
		"tanya": "Ada penonton baru tanya:\n'Bang jadwal live-nya jam berapa aja sih?'",
		"opsi": [
			["Jelasin ramah + ajak aktifkan lonceng!", 12, 700, 2, "Nadia07", "#58d68d", "Siap bang udah nyalain lonceng!"],
			["Jawab singkat: 'Tergantung mood wkwk'", 6, 400, 1, "WargaKos", "#f5b041", "Wkwk jujur banget bang"],
			["Bilang: 'Baca aja di deskripsi!'", -10, 0, -1, "Dimas_21", "#ec7063", "Duh galak banget bang..."]
		]
	},
	{
		"tanya": "Ada penonton request:\n'Bang coba lepas kacamata / gaya keren dong!'",
		"opsi": [
			["Ikutin gaya keren depan Facecam!", 15, 1300, 2, "DindaChan", "#af7ac5", "Wih ganteng juga bang Rudi!! ✨"],
			["Senyum & lambaikan tangan aja", 8, 600, 1, "Siti_99", "#58d68d", "Ramah banget bang!"],
			["Tolak jutek: 'Gak mau ah'", -8, 0, 0, "BocilEpep", "#ec7063", "Yah gak asik bang..."]
		]
	},
	{
		"tanya": "Tiba-tiba suara motor knalpot brong lewat depan rumah!",
		"opsi": [
			["Ketawa: 'Backsound kearifan lokal guys!'", 14, 1000, 2, "Raka_ID", "#48c9b0", "WKWKWK relate banget di Indo 😂"],
			["Mute mic 2 detik lalu lanjut profesional", 9, 600, 1, "MasAgus", "#5dade2", "Mantap bang gercep mute-nya"],
			["Ngomel panjang lebar soal tetangga", -10, 0, -1, "KopiSusu", "#ec7063", "Aduh jadi bahas tetangga mulu..."]
		]
	},
	{
		"tanya": "Nadia07 nanya di chat:\n'Bang kasih tips dong biar pede ngomong di kamera!'",
		"opsi": [
			["Kasih tips tulus & semangatin dia!", 15, 1100, 2, "Nadia07", "#58d68d", "Makasih banyak bang, jadi semangat!"],
			["Bilang: 'Anggap aja ngobrol sama temen'", 10, 700, 1, "WargaKos", "#f5b041", "Bener juga sih bang, simpel!"],
			["Jawab: 'Ya tinggal ngomong aja susah amat'", -12, 0, -1, "Siti_99", "#ec7063", "Yah jawabannya ngegas banget..."]
		]
	},
	{
		"tanya": "Ada streamer kecil lain masuk chat:\n'Halo bang Rudi, semangat live-nya!'",
		"opsi": [
			["Sapa balik & promosiin channel-nya juga!", 16, 1200, 3, "BudiGaming", "#58d68d", "Respect banget bang saling support!!"],
			["Sapa ramah: 'Makasih bro, semangat juga!'", 10, 700, 1, "MasAgus", "#5dade2", "Asik banget komunitasnya positif"],
			["Tuduh dia numpang promosi", -14, 0, -2, "ProPlayer99", "#ec7063", "Loh padahal dia cuma nyapa bang..."]
		]
	},
	{
		"tanya": "Mic kamu tiba-tiba agak kegeser jadi suara mengecil!",
		"opsi": [
			["Cepat benerin sambil cek sound 'Tes 1-2-3'", 10, 600, 1, "DindaChan", "#58d68d", "Nah udah jelas lagi bang!"],
			["Bercanda ala penyiar radio sambil benerin", 15, 1100, 2, "KopiSusu", "#f5b041", "Wkwk cocok jadi penyiar radio bang!"],
			["Gak sadar & biarin aja kecil", -12, 0, -1, "Dimas_21", "#ec7063", "Gak kedengeran bang suaranya..."]
		]
	},
	{
		"tanya": "Penonton pada debat di chat soal game terbaik sepanjang masa!",
		"opsi": [
			["Bikin polling seru & bahas bareng chat!", 16, 1300, 2, "ProPlayer99", "#58d68d", "Seru banget diskusinya bang!!"],
			["Bela satu game favoritmu dengan alasan lucu", 11, 800, 1, "Raka_ID", "#f5b041", "Setuju bang, itu emang legend!"],
			["Suruh semua diam gak usah bahas game lain", -10, 0, -1, "BocilEpep", "#ec7063", "Yah kaku banget bang..."]
		]
	},
	{
		"tanya": "Ada penonton curhat di chat:\n'Bang lagi capek banget hari ini...'",
		"opsi": [
			["Kasih semangat hangat & putar vibe santai", 16, 1400, 2, "WargaKos", "#58d68d", "Makasih bang, stream-nya bikin tenang ❤️"],
			["Ajak ketawa biar lupa capeknya", 13, 1000, 2, "Siti_99", "#f5b041", "Beneran jadi ketawa lagi nih wkwk"],
			["Bilang: 'Jangan curhat di sini dong'", -15, 0, -2, "DindaChan", "#ec7063", "Jahat banget bang jawabnya..."]
		]
	},
	{
		"tanya": "Penonton tantang kamu main/ngonten tanpa salah selama 1 menit!",
		"opsi": [
			["Terima tantangan penuh percaya diri!", 17, 1600, 2, "ProPlayer99", "#f4d03f", "WOOOH BERHASIL!! PRO PLAYER!!"],
			["Terima sambil bilang: 'Kalau gagal jangan ketawa ya'", 12, 900, 1, "Raka_ID", "#48c9b0", "Siap bang kita pantau wkwk"],
			["Tolak: 'Males ah ribet'", -9, 0, 0, "BocilEpep", "#ec7063", "Yah gak seru bang..."]
		]
	},
	{
		"tanya": "Dimas_21 tanya di chat:\n'Bang lagu favorit buat nemenin begadang apa?'",
		"opsi": [
			["Rekomendasiin lagu indie + nyanyi dikit!", 14, 1100, 2, "Dimas_21", "#af7ac5", "Wih selera musiknya bagus bang!"],
			["Sebutin playlist lo-fi santai", 9, 600, 1, "KopiSusu", "#58d68d", "Langsung aku masukin playlist!"],
			["Jawab: 'Gak suka dengerin musik'", 2, 200, 0, "Nadia07", "#eb984e", "Oh gitu ya bang wkwk"]
		]
	},
	{
		"tanya": "Tiba-tiba ada penonton ngasih ide konten gokil buat besok!",
		"opsi": [
			["Catat idenya & sebut nama dia di live!", 16, 1200, 2, "BudiGaming", "#58d68d", "YEAY ideku dipakai bang Rudi!!"],
			["Bilang: 'Menarik tuh, nanti dipikirin ya'", 9, 600, 1, "MasAgus", "#5dade2", "Ditunggu banget kontennya bang!"],
			["Bilang: 'Ah ide gitu udah pasaran'", -12, 0, -1, "BudiGaming", "#ec7063", "Yah padahal udah niat kasih ide..."]
		]
	},
	{
		"tanya": "Layar monitor kedua tiba-tiba muncul notifikasi pesan masuk!",
		"opsi": [
			["Candaan: 'Tenang guys, cuma tagihan listrik wkwk'", 14, 1000, 2, "WargaKos", "#f5b041", "WKWKWK relate banget tagihan 😂"],
			["Langsung tutup notif & lanjut santai", 8, 500, 1, "Siti_99", "#58d68d", "Aman bang gak kelihatan kok"],
			["Panik & matiin facecam sebentar", -6, 200, 0, "Raka_ID", "#eb984e", "Lah kok panik bang ada apa tuh wkwk"]
		]
	},
	{
		"tanya": "Penonton ramai minta kamu bikin nama panggilan buat fans!",
		"opsi": [
			["Resmikan nama keren: 'Pasukan RGB Rudi!'", 18, 1500, 3, "SultanSawer", "#f4d03f", "PASUKAN RGB HADIR!! 🔥🌈"],
			["Ajak penonton vote bareng di chat!", 14, 1000, 2, "Nadia07", "#af7ac5", "Asik banget penonton ikut dilibatin!"],
			["Bilang: 'Gak perlu nama fans lah'", -10, 0, -1, "BocilEpep", "#ec7063", "Yah padahal pengen punya panggilan..."]
		]
	}
]

func _ready():
	_buat_audio()
	_buat_kamera_monitor()
	_buat_ui()

func _buat_audio():
	audio_bgm = AudioStreamPlayer.new()
	audio_bgm.volume_db = -8.0
	audio_bgm.finished.connect(func():
		if sedang_live and audio_bgm.stream != null:
			audio_bgm.play()
	)
	add_child(audio_bgm)

	audio_sfx = AudioStreamPlayer.new()
	audio_sfx.volume_db = -4.0
	add_child(audio_sfx)

func _putar_sfx(path: String):
	var st = load(path)
	if st != null:
		audio_sfx.stream = st
		audio_sfx.play()

func _buat_kamera_monitor():
	cam_monitor = Camera3D.new()
	cam_monitor.fov = 50.0
	cam_monitor.position = Vector3(0.05, 1.12, 0.55)
	add_child(cam_monitor)
	cam_monitor.look_at(to_global(Vector3(0.05, 1.05, -0.22)), Vector3.UP)

func _box_style(bg: Color, border: Color, radius: int = 12, bw: int = 1, pad_h: int = 14, pad_v: int = 10) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_h
	s.content_margin_right = pad_h
	s.content_margin_top = pad_v
	s.content_margin_bottom = pad_v
	return s

func _style_button(btn: Button, accent: Color, bg: Color = Color(0.11, 0.12, 0.19, 1.0)):
	var normal = _box_style(bg, Color(1, 1, 1, 0.10), 10, 1, 12, 8)
	normal.border_width_left = 4
	normal.border_color = accent
	var hover = _box_style(bg.lightened(0.08), accent, 10, 1, 12, 8)
	hover.border_width_left = 4
	var pressed = _box_style(bg.darkened(0.1), accent, 10, 1, 12, 8)
	pressed.border_width_left = 4
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	btn.add_theme_font_size_override("font_size", 13)

func _style_close_btn(btn: Button):
	var n = _box_style(Color(0.20, 0.12, 0.16, 0.9), Color(1, 0.35, 0.45, 0.4), 6, 1, 10, 3)
	var h = _box_style(Color(0.85, 0.18, 0.28, 1.0), Color(1, 0.4, 0.5, 1.0), 6, 1, 10, 3)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color(1, 1, 1))
	btn.add_theme_font_size_override("font_size", 12)

func _buat_ikon_desktop(path_ikon: String, label_nama: String, aksi: Callable) -> VBoxContainer:
	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(88, 92)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)

	var btn = TextureButton.new()
	btn.texture_normal = load(path_ikon)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.custom_minimum_size = Vector2(56, 56)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(aksi)
	box.add_child(btn)

	var lbl = Label.new()
	lbl.text = label_nama
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(1, 1, 1))
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	box.add_child(lbl)
	return box

func _buat_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 15
	add_child(ui_layer)

	# 1. Prompt [E] Nyalakan Komputer
	ui_prompt = PanelContainer.new()
	ui_prompt.anchor_left = 0.5
	ui_prompt.anchor_right = 0.5
	ui_prompt.anchor_top = 1.0
	ui_prompt.anchor_bottom = 1.0
	ui_prompt.offset_left = -155
	ui_prompt.offset_right = 155
	ui_prompt.offset_top = -80
	ui_prompt.offset_bottom = -32
	ui_prompt.visible = false
	ui_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui_prompt.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_buka_pc_interaksi()
	)
	var sp_pc = _box_style(Color(1.0, 0.85, 0.24, 1.0), Color(0.08, 0.08, 0.10, 1.0), 14, 3, 16, 8)
	sp_pc.shadow_color = Color(0.08, 0.08, 0.10, 1.0); sp_pc.shadow_size = 1; sp_pc.shadow_offset = Vector2(4, 4)
	ui_prompt.add_theme_stylebox_override("panel", sp_pc)
	ui_layer.add_child(ui_prompt)

	var lbl_p = Label.new()
	lbl_p.text = "[E] Nyalakan Komputer"
	lbl_p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_p.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_p.add_theme_font_size_override("font_size", 16)
	lbl_p.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	ui_prompt.add_child(lbl_p)

	# 2. FULL-SCREEN WINDOWS DESKTOP
	ui_desktop = PanelContainer.new()
	ui_desktop.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_desktop.visible = false
	ui_desktop.add_theme_stylebox_override("panel", _box_style(Color(0.05, 0.08, 0.12, 1.0), Color(0, 0, 0, 0), 0, 0, 0, 0))
	ui_layer.add_child(ui_desktop)

	var desk_root = Control.new()
	desk_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desk_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ui_desktop.add_child(desk_root)

	var wp = TextureRect.new()
	wp.set_anchors_preset(Control.PRESET_FULL_RECT)
	wp.texture = load("res://assets/ui/pc/wallpaper.png")
	wp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	desk_root.add_child(wp)

	# Ikon Aplikasi Windows Lengkap (2 Kolom rapi di kiri desktop seperti Windows asli!)
	var grid_apps = GridContainer.new()
	grid_apps.columns = 2
	grid_apps.position = Vector2(16, 18)
	grid_apps.add_theme_constant_override("h_separation", 8)
	grid_apps.add_theme_constant_override("v_separation", 8)
	desk_root.add_child(grid_apps)

	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_thispc.png", "This PC", func(): _buka_info("This PC", "res://assets/ui/pc/icon_thispc.png", "RUDI-STREAMING-PC (Windows 11 Pro)\n\nPenyimpanan:\n• Local Disk (C:)  —  342 GB kosong dari 512 GB SSD\n• Data Konten (D:)  —  810 GB kosong dari 1 TB\n\nHardware Aktif:\n• Mic Condenser Lv." + str(lv_mic) + "\n• Webcam 4K Lv." + str(lv_cam) + "\n• Internet Fiber Lv." + str(lv_net))))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_obs.png", "OBS Studio", func(): _buka_app("obs")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_recycle.png", "Recycle Bin", func(): _buka_info("Recycle Bin", "res://assets/ui/pc/icon_recycle.png", "Recycle Bin kosong.\n\nBelum ada file rekaman yang dihapus.")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_shop.png", "Toko Gear", func(): _buka_app("shop")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_explorer.png", "File Explorer", func(): _buka_info("File Explorer", "res://assets/ui/pc/icon_explorer.png", "Quick Access:\n• 📁 Desktop\n• 📁 Downloads (rudi.glb, Typing.fbx)\n• 📁 Videos / Rekaman Live (" + str(total_stream) + " video)\n• 📁 Pictures / Thumbnail RudiTube")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_tube.png", "RudiTube", func(): _buka_app("channel")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_browser.png", "Browser", func(): _buka_app("shop")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_note.png", "Catatan", func(): _buka_app("note")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_spotify.png", "Spotify", func(): _toggle_spotify()))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_discord.png", "Discord", func(): _buka_info("Discord • Pasukan RGB", "res://assets/ui/pc/icon_discord.png", "Server: Komunitas Rudi Live Official\nStatus: Online (🟢)\n\n#pengumuman: Jadwal Live setiap hari 19:00 - 02:00!\n#obrolan-umum: Penonton sudah nungguin stream berikutnya bang!")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_steam.png", "Steam", func(): _buka_info("Steam Library", "res://assets/ui/pc/icon_steam.png", "Game Terpasang di PC Rudi:\n• 👻 Horror Night Survival (Siap Live di OBS)\n• 🎸 Guitar Studio Simulator (Siap Cover Musik)\n• 💬 Chat & Chill Lounge\n\nBuka OBS Studio untuk mulai main sambil Live Stream!")))
	grid_apps.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_settings.png", "Settings", func(): _buka_info("Windows Settings", "res://assets/ui/pc/icon_settings.png", "Pengaturan Sistem PC Rudi:\n• Resolusi: 1920 x 1080 (60 Hz)\n• Mode RGB Kamar: " + ("AKTIF (+25% Bonus)" if _is_rgb_aktif() else "NONAKTIF (Matikan lampu kamar)") + "\n• Jadwal Live: 19:00 - 02:00\n• Jam Tidur: 22:00 - 04:00")))

	# Taskbar Windows 10/11 di Bawah (Full Icon + System Tray!)
	var taskbar = PanelContainer.new()
	taskbar.anchor_left = 0.0
	taskbar.anchor_right = 1.0
	taskbar.anchor_top = 1.0
	taskbar.anchor_bottom = 1.0
	taskbar.offset_top = -46
	taskbar.offset_bottom = 0
	taskbar.add_theme_stylebox_override("panel", _box_style(Color(0.08, 0.09, 0.12, 0.97), Color(1, 1, 1, 0.10), 0, 1, 10, 5))
	desk_root.add_child(taskbar)

	var tb_h = HBoxContainer.new()
	tb_h.add_theme_constant_override("separation", 8)
	taskbar.add_child(tb_h)

	var btn_start = TextureButton.new()
	btn_start.texture_normal = load("res://assets/ui/pc/icon_win.png")
	btn_start.ignore_texture_size = true
	btn_start.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn_start.custom_minimum_size = Vector2(30, 30)
	btn_start.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_start.pressed.connect(func():
		if start_menu != null:
			start_menu.visible = !start_menu.visible
	)
	tb_h.add_child(btn_start)

	var search_bar = PanelContainer.new()
	search_bar.custom_minimum_size = Vector2(215, 32)
	search_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	search_bar.add_theme_stylebox_override("panel", _box_style(Color(0.96, 0.97, 0.99, 1.0), Color(0.78, 0.80, 0.85, 1.0), 4, 1, 10, 4))
	tb_h.add_child(search_bar)

	var lbl_search = Label.new()
	lbl_search.text = "🔍  Type here to search"
	lbl_search.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_search.add_theme_font_size_override("font_size", 12)
	lbl_search.add_theme_color_override("font_color", Color(0.32, 0.35, 0.42))
	search_bar.add_child(lbl_search)

	for item in [
		["res://assets/ui/pc/icon_explorer.png", "explorer"],
		["res://assets/ui/pc/icon_browser.png", "shop"],
		["res://assets/ui/pc/icon_obs.png", "obs"],
		["res://assets/ui/pc/icon_shop.png", "shop"],
		["res://assets/ui/pc/icon_tube.png", "channel"],
		["res://assets/ui/pc/icon_note.png", "note"],
		["res://assets/ui/pc/icon_spotify.png", "spotify"],
		["res://assets/ui/pc/icon_discord.png", "discord"],
		["res://assets/ui/pc/icon_settings.png", "settings"]
	]:
		var tb_icon = TextureButton.new()
		tb_icon.texture_normal = load(item[0])
		tb_icon.ignore_texture_size = true
		tb_icon.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb_icon.custom_minimum_size = Vector2(30, 30)
		tb_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var app_id: String = item[1]
		tb_icon.pressed.connect(func():
			if app_id == "spotify": _toggle_spotify()
			elif app_id == "explorer": _buka_info("File Explorer", "res://assets/ui/pc/icon_explorer.png", "Quick Access:\n• 📁 Desktop\n• 📁 Downloads (rudi.glb, Typing.fbx)\n• 📁 Videos / Rekaman Live (" + str(total_stream) + " video)")
			elif app_id == "discord": _buka_info("Discord • Pasukan RGB", "res://assets/ui/pc/icon_discord.png", "Server: Komunitas Rudi Live Official\nStatus: Online (🟢)\n\n#pengumuman: Jadwal Live setiap hari 19:00 - 02:00!")
			elif app_id == "settings": _buka_info("Windows Settings", "res://assets/ui/pc/icon_settings.png", "Resolusi: 1920 x 1080 (60 Hz)\nMode RGB Kamar: " + ("AKTIF (+25%)" if _is_rgb_aktif() else "NONAKTIF"))
			else: _buka_app(app_id)
		)
		tb_h.add_child(tb_icon)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tb_h.add_child(spacer)

	# System Tray Windows (Wi-Fi, Volume, Bahasa, Jam & Tanggal)
	var tray_lbl = Label.new()
	tray_lbl.text = "⌃   📶   🔊   IND"
	tray_lbl.add_theme_font_size_override("font_size", 12)
	tray_lbl.add_theme_color_override("font_color", Color(0.84, 0.87, 0.94))
	tb_h.add_child(tray_lbl)

	lbl_taskbar_clock = Label.new()
	lbl_taskbar_clock.text = "18:50  |  1 Jan 2027"
	lbl_taskbar_clock.add_theme_font_size_override("font_size", 12)
	lbl_taskbar_clock.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
	tb_h.add_child(lbl_taskbar_clock)

	var btn_power = Button.new()
	btn_power.text = " ⏻ Matikan PC [ESC] "
	_style_close_btn(btn_power)
	btn_power.pressed.connect(_tutup_menu)
	tb_h.add_child(btn_power)

	_buat_app_obs(desk_root)
	_buat_app_shop(desk_root)
	_buat_app_channel(desk_root)
	_buat_app_note(desk_root)
	_buat_app_info(desk_root)
	_buat_start_menu(desk_root)

func _buat_kerangka_jendela(parent: Control, judul_app: String, w: int, h: int, _accent: Color, path_ikon: String = "res://assets/ui/pc/icon_thispc.png") -> Array:
	var win = PanelContainer.new()
	win.anchor_left = 0.5
	win.anchor_right = 0.5
	win.anchor_top = 0.5
	win.anchor_bottom = 0.5
	win.offset_left = -w / 2.0
	win.offset_right = w / 2.0
	win.offset_top = -h / 2.0 - 20
	win.offset_bottom = h / 2.0 - 20
	win.visible = false
	var ws = _box_style(Color(0.11, 0.12, 0.15, 0.98), Color(0.28, 0.31, 0.38, 0.95), 8, 1, 0, 0)
	ws.shadow_color = Color(0, 0, 0, 0.65)
	ws.shadow_size = 20
	win.add_theme_stylebox_override("panel", ws)
	parent.add_child(win)

	var outer_v = VBoxContainer.new()
	outer_v.add_theme_constant_override("separation", 0)
	win.add_child(outer_v)

	# Titlebar Windows Asli (Ikon App + Judul + Minimize ─, Maximize □, Close ✕)
	var title_bg = PanelContainer.new()
	var ts = StyleBoxFlat.new()
	ts.bg_color = Color(0.14, 0.15, 0.19, 1.0)
	ts.corner_radius_top_left = 8
	ts.corner_radius_top_right = 8
	ts.content_margin_left = 10
	ts.content_margin_right = 6
	ts.content_margin_top = 6
	ts.content_margin_bottom = 6
	title_bg.add_theme_stylebox_override("panel", ts)
	outer_v.add_child(title_bg)

	var bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	title_bg.add_child(bar)

	var ico = TextureRect.new()
	ico.texture = load(path_ikon)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.custom_minimum_size = Vector2(18, 18)
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(ico)

	var lbl = Label.new()
	lbl.text = judul_app
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
	bar.add_child(lbl)

	# Tombol Minimize ─ & Maximize □ ala Windows
	for sym in ["─", "□"]:
		var wb = Button.new()
		wb.text = " " + sym + " "
		wb.add_theme_stylebox_override("normal", _box_style(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 4, 0, 6, 2))
		wb.add_theme_stylebox_override("hover", _box_style(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 4, 0, 6, 2))
		wb.add_theme_color_override("font_color", Color(0.85, 0.88, 0.94))
		wb.add_theme_font_size_override("font_size", 12)
		if sym == "─":
			wb.pressed.connect(_tutup_semua_app)
		bar.add_child(wb)

	var btn_close = Button.new()
	btn_close.text = " ✕ "
	btn_close.add_theme_stylebox_override("normal", _box_style(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 4, 0, 8, 2))
	btn_close.add_theme_stylebox_override("hover", _box_style(Color(0.88, 0.16, 0.22, 1.0), Color(0, 0, 0, 0), 4, 0, 8, 2))
	btn_close.add_theme_color_override("font_color", Color(0.95, 0.95, 0.98))
	btn_close.add_theme_font_size_override("font_size", 12)
	btn_close.pressed.connect(_tutup_semua_app)
	bar.add_child(btn_close)

	var line = ColorRect.new()
	line.custom_minimum_size = Vector2(0, 1)
	line.color = Color(1, 1, 1, 0.10)
	outer_v.add_child(line)

	var body_pad = MarginContainer.new()
	body_pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_pad.add_theme_constant_override("margin_left", 14)
	body_pad.add_theme_constant_override("margin_right", 14)
	body_pad.add_theme_constant_override("margin_top", 10)
	body_pad.add_theme_constant_override("margin_bottom", 12)
	outer_v.add_child(body_pad)

	var v = VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	body_pad.add_child(v)

	return [win, v, bar, lbl, ico]

func _buat_address_bar(parent: Control, url_teks: String):
	var bar = PanelContainer.new()
	bar.add_theme_stylebox_override("panel", _box_style(Color(0.16, 0.17, 0.21, 1.0), Color(1, 1, 1, 0.08), 6, 1, 10, 5))
	parent.add_child(bar)

	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	bar.add_child(h)

	var nav = Label.new()
	nav.text = "◀   ▶   ↻"
	nav.add_theme_font_size_override("font_size", 12)
	nav.add_theme_color_override("font_color", Color(0.65, 0.70, 0.78))
	h.add_child(nav)

	var url_box = PanelContainer.new()
	url_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	url_box.add_theme_stylebox_override("panel", _box_style(Color(0.09, 0.10, 0.13, 1.0), Color(1, 1, 1, 0.08), 12, 1, 12, 3))
	h.add_child(url_box)

	var lbl_u = Label.new()
	lbl_u.text = "🔒  " + url_teks
	lbl_u.add_theme_font_size_override("font_size", 12)
	lbl_u.add_theme_color_override("font_color", Color(0.82, 0.88, 0.96))
	url_box.add_child(lbl_u)

	var ext = Label.new()
	ext.text = "☆   ⋮"
	ext.add_theme_font_size_override("font_size", 13)
	ext.add_theme_color_override("font_color", Color(0.70, 0.74, 0.82))
	h.add_child(ext)

func _buat_app_obs(parent: Control):
	var res = _buat_kerangka_jendela(parent, "OBS Studio 30.2 - Profile: Rudi Live", 860, 480, Color(0.58, 0.35, 1.0, 0.85), "res://assets/ui/pc/icon_obs.png")
	win_obs = res[0]
	var root_v: VBoxContainer = res[1]
	var top_bar: HBoxContainer = res[2]

	# Menu bar ala OBS Studio Windows
	var obs_menu = Label.new()
	obs_menu.text = "File    Edit    View    Docks    Profile    Scene Collection    Tools    Help"
	obs_menu.add_theme_font_size_override("font_size", 11)
	obs_menu.add_theme_color_override("font_color", Color(0.66, 0.70, 0.78))
	root_v.add_child(obs_menu)

	# Tombol Akhiri Live (muncul setelah 5 menit live berjalan!)
	btn_stop_live = Button.new()
	btn_stop_live.text = " ⏹ Akhiri Live "
	btn_stop_live.visible = false
	_style_close_btn(btn_stop_live)
	btn_stop_live.pressed.connect(_selesaikan_live)
	top_bar.add_child(btn_stop_live)
	top_bar.move_child(btn_stop_live, 2)

	var body_h = HBoxContainer.new()
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 14)
	root_v.add_child(body_h)

	# Kiri: Stage Preview + Mini PIP Facecam + Tombol Konten / Pilihan Interaksi
	var left_v = VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.add_theme_constant_override("separation", 8)
	body_h.add_child(left_v)

	var stage_panel = PanelContainer.new()
	stage_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_panel.add_theme_stylebox_override("panel", _box_style(Color(0.08, 0.07, 0.16, 1.0), Color(0.45, 0.32, 0.95, 0.5), 10, 1, 0, 0))
	left_v.add_child(stage_panel)

	var stage_root = Control.new()
	stage_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_panel.add_child(stage_root)

	var info_stream = VBoxContainer.new()
	info_stream.position = Vector2(16, 46)
	info_stream.custom_minimum_size = Vector2(340, 155)
	info_stream.add_theme_constant_override("separation", 5)
	stage_root.add_child(info_stream)

	lbl_stream_title = Label.new()
	lbl_stream_title.text = "SIAP LIVE STREAM"
	lbl_stream_title.add_theme_font_size_override("font_size", 20)
	lbl_stream_title.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	info_stream.add_child(lbl_stream_title)

	lbl_stream_sub = Label.new()
	lbl_stream_sub.text = "Pilih topik konten di bawah (durasi 5 - 7 menit)."
	lbl_stream_sub.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_stream_sub.add_theme_font_size_override("font_size", 13)
	lbl_stream_sub.add_theme_color_override("font_color", Color(0.75, 0.80, 0.94))
	info_stream.add_child(lbl_stream_sub)

	lbl_rgb_bonus = Label.new()
	lbl_rgb_bonus.add_theme_font_size_override("font_size", 12)
	info_stream.add_child(lbl_rgb_bonus)

	# Badge LIVE + Timer 00:00 / 07:00
	var badge_panel = PanelContainer.new()
	badge_panel.position = Vector2(12, 12)
	badge_style = _box_style(Color(0.25, 0.27, 0.36, 0.95), Color(1, 1, 1, 0.15), 6, 1, 10, 3)
	badge_panel.add_theme_stylebox_override("panel", badge_style)
	stage_root.add_child(badge_panel)

	lbl_live_badge = Label.new()
	lbl_live_badge.text = "● OFFLINE"
	lbl_live_badge.add_theme_font_size_override("font_size", 11)
	lbl_live_badge.add_theme_color_override("font_color", Color(0.9, 0.92, 0.98))
	badge_panel.add_child(lbl_live_badge)

	# Mini Facecam PIP di pojok kanan bawah preview
	var cam_frame = PanelContainer.new()
	cam_frame.anchor_left = 1.0
	cam_frame.anchor_right = 1.0
	cam_frame.anchor_top = 1.0
	cam_frame.anchor_bottom = 1.0
	cam_frame.offset_left = -168
	cam_frame.offset_right = -10
	cam_frame.offset_top = -128
	cam_frame.offset_bottom = -10
	cam_frame.add_theme_stylebox_override("panel", _box_style(Color(0.03, 0.03, 0.06, 1.0), Color(0.95, 0.32, 0.68, 0.95), 8, 2, 2, 2))
	stage_root.add_child(cam_frame)

	var vp_container = SubViewportContainer.new()
	vp_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vp_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vp_container.stretch = true
	cam_frame.add_child(vp_container)

	facecam_vp = SubViewport.new()
	facecam_vp.size = Vector2i(200, 150)
	facecam_vp.own_world_3d = false
	facecam_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp_container.add_child(facecam_vp)

	cam_facecam = Camera3D.new()
	cam_facecam.fov = 42.0
	facecam_vp.add_child(cam_facecam)

	# Status + Timer Mundur Pertanyaan
	var status_row = HBoxContainer.new()
	left_v.add_child(status_row)

	lbl_status_obs = Label.new()
	lbl_status_obs.text = ""
	lbl_status_obs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_status_obs.add_theme_font_size_override("font_size", 12)
	lbl_status_obs.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	status_row.add_child(lbl_status_obs)

	lbl_timer_jawab = Label.new()
	lbl_timer_jawab.text = ""
	lbl_timer_jawab.add_theme_font_size_override("font_size", 13)
	lbl_timer_jawab.add_theme_color_override("font_color", Color(0.4, 0.92, 1.0))
	status_row.add_child(lbl_timer_jawab)

	bar_jawab = ProgressBar.new()
	bar_jawab.custom_minimum_size = Vector2(0, 8)
	bar_jawab.max_value = WAKTU_JAWAB_DETIK
	bar_jawab.value = WAKTU_JAWAB_DETIK
	bar_jawab.show_percentage = false
	bar_jawab.visible = false
	var jb_bg = StyleBoxFlat.new()
	jb_bg.bg_color = Color(1, 1, 1, 0.08)
	jb_bg.set_corner_radius_all(4)
	var jb_fill = StyleBoxFlat.new()
	jb_fill.bg_color = Color(0.32, 0.86, 1.0, 1.0)
	jb_fill.set_corner_radius_all(4)
	bar_jawab.add_theme_stylebox_override("background", jb_bg)
	bar_jawab.add_theme_stylebox_override("fill", jb_fill)
	left_v.add_child(bar_jawab)

	# Pilihan Topik Konten (Ekonomi realistis & BGM masing-masing!)
	konten_h = HBoxContainer.new()
	konten_h.add_theme_constant_override("separation", 8)
	left_v.add_child(konten_h)

	var konten_list = [
		["Game Horror", "horror", 30, 6000, 4, "res://assets/audio/bgm_horror.wav", "-30 Stamina\nAudio Horror", Color(0.98, 0.34, 0.45)],
		["Ngobrol Santai", "santai", 20, 3500, 3, "res://assets/audio/bgm_santai.wav", "-20 Stamina\nAudio Lo-Fi", Color(0.28, 0.84, 1.0)],
		["Cover Musik", "musik", 25, 4500, 5, "res://assets/audio/bgm_musik.wav", "-25 Stamina\nAudio Gitar", Color(0.74, 0.42, 1.0)]
	]
	for k in konten_list:
		var btn = Button.new()
		btn.text = k[0] + "\n" + k[6]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 68)
		_style_button(btn, k[7])
		var nama_k: String = k[0]
		var kat_k: String = k[1]
		var biaya_e: int = k[2]
		var base_rp: int = k[3]
		var base_sub: int = k[4]
		var bgm_path: String = k[5]
		btn.pressed.connect(func(): _mulai_live(nama_k, kat_k, biaya_e, base_rp, base_sub, bgm_path))
		konten_h.add_child(btn)

	# 3 Tombol Pilihan Respons Saat Pertanyaan Muncul
	box_pilihan = VBoxContainer.new()
	box_pilihan.add_theme_constant_override("separation", 6)
	box_pilihan.visible = false
	left_v.add_child(box_pilihan)

	btn_pilihan.clear()
	var warna_opsi = [Color(0.28, 0.90, 0.56), Color(0.98, 0.72, 0.24), Color(0.62, 0.68, 0.82)]
	for i in range(3):
		var bp = Button.new()
		bp.custom_minimum_size = Vector2(0, 34)
		_style_button(bp, warna_opsi[i])
		var idx_opsi = i
		bp.pressed.connect(func(): _pilih_aksi_live(idx_opsi))
		box_pilihan.add_child(bp)
		btn_pilihan.append(bp)

	# Kanan: Panel Live Chat ala Twitch
	var chat_panel = PanelContainer.new()
	chat_panel.custom_minimum_size = Vector2(250, 0)
	chat_panel.add_theme_stylebox_override("panel", _box_style(Color(0.04, 0.045, 0.08, 0.95), Color(1, 1, 1, 0.09), 10, 1, 10, 8))
	body_h.add_child(chat_panel)

	var chat_v = VBoxContainer.new()
	chat_v.add_theme_constant_override("separation", 8)
	chat_panel.add_child(chat_v)

	var chat_head = HBoxContainer.new()
	chat_v.add_child(chat_head)

	var lbl_ch = Label.new()
	lbl_ch.text = "LIVE CHAT"
	lbl_ch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_ch.add_theme_font_size_override("font_size", 12)
	lbl_ch.add_theme_color_override("font_color", Color(0.68, 0.74, 0.88))
	chat_head.add_child(lbl_ch)

	lbl_viewer = Label.new()
	lbl_viewer.text = "0 penonton"
	lbl_viewer.add_theme_font_size_override("font_size", 12)
	lbl_viewer.add_theme_color_override("font_color", Color(1.0, 0.45, 0.58))
	chat_head.add_child(lbl_viewer)

	chat_list = RichTextLabel.new()
	chat_list.bbcode_enabled = true
	chat_list.scroll_following = true
	chat_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_list.add_theme_font_size_override("normal_font_size", 12)
	chat_list.add_theme_font_size_override("bold_font_size", 12)
	chat_list.text = "[color=#7b849e]Chat penonton akan muncul di sini saat Live...[/color]\n"
	chat_v.add_child(chat_list)

	bar_live = ProgressBar.new()
	bar_live.custom_minimum_size = Vector2(0, 10)
	bar_live.max_value = MAX_LIVE_DETIK
	bar_live.value = 0
	bar_live.show_percentage = false
	var b_bg = StyleBoxFlat.new()
	b_bg.bg_color = Color(1, 1, 1, 0.08)
	b_bg.set_corner_radius_all(5)
	var b_fill = StyleBoxFlat.new()
	b_fill.bg_color = Color(0.95, 0.25, 0.52, 1.0)
	b_fill.set_corner_radius_all(5)
	bar_live.add_theme_stylebox_override("background", b_bg)
	bar_live.add_theme_stylebox_override("fill", b_fill)
	chat_v.add_child(bar_live)

func _buat_kartu_produk(parent: Control, path_ikon: String, nama: String, deskripsi: String, efek: String, accent: Color, jenis: String) -> Dictionary:
	var card = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cs = _box_style(Color(0.14, 0.15, 0.19, 1.0), Color(1, 1, 1, 0.10), 10, 1, 14, 14)
	cs.border_width_top = 3
	cs.border_color = accent
	card.add_theme_stylebox_override("panel", cs)
	parent.add_child(card)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)

	# Baris atas: Ikon Produk PNG + Pill Level
	var top = HBoxContainer.new()
	v.add_child(top)

	var ico = TextureRect.new()
	ico.texture = load(path_ikon)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.custom_minimum_size = Vector2(48, 48)
	top.add_child(ico)

	var sp = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	var lv_pill = PanelContainer.new()
	lv_pill.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	lv_pill.add_theme_stylebox_override("panel", _box_style(Color(1, 1, 1, 0.08), accent.darkened(0.2), 8, 1, 8, 3))
	top.add_child(lv_pill)

	var lbl_lv = Label.new()
	lbl_lv.text = "LV. 1"
	lbl_lv.add_theme_font_size_override("font_size", 11)
	lbl_lv.add_theme_color_override("font_color", accent.lightened(0.2))
	lv_pill.add_child(lbl_lv)

	# Judul & Deskripsi
	var l_nama = Label.new()
	l_nama.text = nama
	l_nama.add_theme_font_size_override("font_size", 15)
	l_nama.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	v.add_child(l_nama)

	var l_desc = Label.new()
	l_desc.text = deskripsi
	l_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	l_desc.custom_minimum_size = Vector2(0, 36)
	l_desc.add_theme_font_size_override("font_size", 11)
	l_desc.add_theme_color_override("font_color", Color(0.66, 0.72, 0.84))
	v.add_child(l_desc)

	var l_efek = Label.new()
	l_efek.text = efek
	l_efek.add_theme_font_size_override("font_size", 12)
	l_efek.add_theme_color_override("font_color", accent.lightened(0.15))
	v.add_child(l_efek)

	# Bar Level (maks 5)
	var bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 8)
	bar.max_value = 5
	bar.value = 1
	bar.show_percentage = false
	var bb = StyleBoxFlat.new()
	bb.bg_color = Color(1, 1, 1, 0.08)
	bb.set_corner_radius_all(4)
	var bf = StyleBoxFlat.new()
	bf.bg_color = accent
	bf.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bb)
	bar.add_theme_stylebox_override("fill", bf)
	v.add_child(bar)

	# Tombol Beli Upgrade modern
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(0, 38)
	var bn = _box_style(accent.darkened(0.35), accent, 8, 1, 10, 6)
	var bh = _box_style(accent.darkened(0.15), accent.lightened(0.2), 8, 1, 10, 6)
	btn.add_theme_stylebox_override("normal", bn)
	btn.add_theme_stylebox_override("hover", bh)
	btn.add_theme_stylebox_override("pressed", bh)
	btn.add_theme_color_override("font_color", Color(1, 1, 1))
	btn.add_theme_font_size_override("font_size", 12)
	btn.pressed.connect(func(): _beli_upgrade(jenis))
	v.add_child(btn)

	return {"lbl_lv": lbl_lv, "bar": bar, "btn": btn}

func _buat_app_shop(parent: Control):
	var res = _buat_kerangka_jendela(parent, "RudiShop — Browser", 780, 445, Color(0.22, 0.82, 1.0, 0.85), "res://assets/ui/pc/icon_browser.png")
	win_shop = res[0]
	var v: VBoxContainer = res[1]

	_buat_address_bar(v, "https://rudishop.id/gear-streaming-pro")

	# Banner Toko + Saldo saat ini
	var top_bar = HBoxContainer.new()
	v.add_child(top_bar)

	lbl_status_shop = Label.new()
	lbl_status_shop.text = "Upgrade peralatanmu biar kualitas live makin jernih & ramai!"
	lbl_status_shop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_status_shop.add_theme_font_size_override("font_size", 13)
	lbl_status_shop.add_theme_color_override("font_color", Color(0.80, 0.88, 0.98))
	top_bar.add_child(lbl_status_shop)

	var saldo_pill = PanelContainer.new()
	saldo_pill.add_theme_stylebox_override("panel", _box_style(Color(0.10, 0.24, 0.16, 0.95), Color(0.25, 0.92, 0.56, 0.85), 8, 1, 12, 4))
	top_bar.add_child(saldo_pill)

	lbl_shop_saldo = Label.new()
	lbl_shop_saldo.text = "Saldo: Rp 50.000"
	lbl_shop_saldo.add_theme_font_size_override("font_size", 13)
	lbl_shop_saldo.add_theme_color_override("font_color", Color(0.45, 1.0, 0.68))
	saldo_pill.add_child(lbl_shop_saldo)

	# 3 Kartu Produk Sejajar (E-Commerce Style dengan Ikon PNG!)
	var grid_p = HBoxContainer.new()
	grid_p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_p.add_theme_constant_override("separation", 14)
	v.add_child(grid_p)

	var c_mic = _buat_kartu_produk(grid_p, "res://assets/ui/pc/icon_mic.png", "Mic Condenser Pro", "Suara vokal jernih, anti noise & enak didengar penonton.", "★ Donasi +25% / Lv", Color(0.25, 0.92, 0.56), "mic")
	lbl_lv_mic = c_mic["lbl_lv"]
	bar_lv_mic = c_mic["bar"]
	btn_upg_mic = c_mic["btn"]

	var c_cam = _buat_kartu_produk(grid_p, "res://assets/ui/pc/icon_cam.png", "Webcam 4K HDR", "Facecam super tajam & pencahayaan RGB makin estetik.", "★ Subscribers +30% / Lv", Color(1.0, 0.35, 0.68), "cam")
	lbl_lv_cam = c_cam["lbl_lv"]
	bar_lv_cam = c_cam["bar"]
	btn_upg_cam = c_cam["btn"]

	var c_net = _buat_kartu_produk(grid_p, "res://assets/ui/pc/icon_net.png", "Internet Fiber Pro", "Bitrate stabil 60 FPS tanpa buffering & jangkauan luas.", "★ Penonton +10 / Lv", Color(0.28, 0.82, 1.0), "net")
	lbl_lv_net = c_net["lbl_lv"]
	bar_lv_net = c_net["bar"]
	btn_upg_net = c_net["btn"]

	_update_tombol_upgrade()

func _buat_kartu_stat(parent: Control, judul: String, accent: Color) -> Label:
	var card = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cs = _box_style(Color(0.09, 0.10, 0.16, 1.0), Color(1, 1, 1, 0.08), 10, 1, 14, 12)
	cs.border_width_left = 4
	cs.border_color = accent
	card.add_theme_stylebox_override("panel", cs)
	parent.add_child(card)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	card.add_child(v)

	var lt = Label.new()
	lt.text = judul
	lt.add_theme_font_size_override("font_size", 11)
	lt.add_theme_color_override("font_color", Color(0.65, 0.70, 0.82))
	v.add_child(lt)

	var lv = Label.new()
	lv.text = "0"
	lv.add_theme_font_size_override("font_size", 22)
	lv.add_theme_color_override("font_color", Color(1, 1, 1))
	v.add_child(lv)
	return lv

func _buat_app_channel(parent: Control):
	var res = _buat_kerangka_jendela(parent, "RudiTube Studio — Browser", 700, 505, Color(0.95, 0.26, 0.42, 0.85), "res://assets/ui/pc/icon_tube.png")
	win_channel = res[0]
	var v: VBoxContainer = res[1]

	_buat_address_bar(v, "https://studio.ruditube.id/channel/rudi-live")

	# Header Profil Channel + Badge Rank
	var prof = PanelContainer.new()
	prof.add_theme_stylebox_override("panel", _box_style(Color(0.11, 0.09, 0.18, 1.0), Color(0.95, 0.28, 0.45, 0.45), 12, 1, 16, 12))
	v.add_child(prof)

	var ph = HBoxContainer.new()
	ph.add_theme_constant_override("separation", 14)
	prof.add_child(ph)

	var av = PanelContainer.new()
	av.custom_minimum_size = Vector2(52, 52)
	av.add_theme_stylebox_override("panel", _box_style(Color(0.88, 0.18, 0.32, 1.0), Color(1, 0.65, 0.75, 0.8), 26, 2, 0, 0))
	ph.add_child(av)
	var lav = Label.new()
	lav.text = "R"
	lav.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lav.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lav.add_theme_font_size_override("font_size", 24)
	av.add_child(lav)

	var pv = VBoxContainer.new()
	pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph.add_child(pv)

	var pnama = Label.new()
	pnama.text = "RUDI LIVE OFFICIAL"
	pnama.add_theme_font_size_override("font_size", 18)
	pv.add_child(pnama)

	lbl_ch_rank = Label.new()
	lbl_ch_rank.text = "Rank: Pemula"
	lbl_ch_rank.add_theme_font_size_override("font_size", 13)
	lbl_ch_rank.add_theme_color_override("font_color", Color(1.0, 0.84, 0.35))
	pv.add_child(lbl_ch_rank)

	# 3 Kartu Statistik Utama
	var stats_h = HBoxContainer.new()
	stats_h.add_theme_constant_override("separation", 12)
	v.add_child(stats_h)

	lbl_ch_subs = _buat_kartu_stat(stats_h, "SUBSCRIBERS", Color(1.0, 0.30, 0.52))
	lbl_ch_live = _buat_kartu_stat(stats_h, "TOTAL SIARAN", Color(0.65, 0.38, 1.0))
	lbl_ch_uang = _buat_kartu_stat(stats_h, "TOTAL PENGHASILAN", Color(0.25, 0.92, 0.56))

	# Progress Menuju Rank Berikutnya
	lbl_ch_next = Label.new()
	lbl_ch_next.text = "Progress Rank Berikutnya: 0 / 30 Subs"
	lbl_ch_next.add_theme_font_size_override("font_size", 13)
	lbl_ch_next.add_theme_color_override("font_color", Color(0.78, 0.84, 0.96))
	v.add_child(lbl_ch_next)

	bar_ch_rank = ProgressBar.new()
	bar_ch_rank.custom_minimum_size = Vector2(0, 12)
	bar_ch_rank.max_value = 30
	bar_ch_rank.value = 0
	bar_ch_rank.show_percentage = false
	var rb_bg = StyleBoxFlat.new()
	rb_bg.bg_color = Color(1, 1, 1, 0.08)
	rb_bg.set_corner_radius_all(6)
	var rb_fl = StyleBoxFlat.new()
	rb_fl.bg_color = Color(0.95, 0.28, 0.52, 1.0)
	rb_fl.set_corner_radius_all(6)
	bar_ch_rank.add_theme_stylebox_override("background", rb_bg)
	bar_ch_rank.add_theme_stylebox_override("fill", rb_fl)
	v.add_child(bar_ch_rank)

	lbl_ch_gear = Label.new()
	lbl_ch_gear.text = "Gear Aktif: Mic Lv.1  •  Webcam Lv.1  •  Internet Lv.1"
	lbl_ch_gear.add_theme_font_size_override("font_size", 12)
	lbl_ch_gear.add_theme_color_override("font_color", Color(0.65, 0.72, 0.84))
	v.add_child(lbl_ch_gear)

	# Bagian Upload Vlog Luar Rumah (Review Bakso, Wawancara Pak RT, Vlog Komplek)
	var sep_v = ColorRect.new()
	sep_v.custom_minimum_size = Vector2(0, 1)
	sep_v.color = Color(1, 1, 1, 0.12)
	v.add_child(sep_v)

	var vh_head = HBoxContainer.new()
	v.add_child(vh_head)

	var l_vt = Label.new()
	l_vt.text = "📹 UPLOAD VLOG LUAR RUMAH"
	l_vt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_vt.add_theme_font_size_override("font_size", 13)
	l_vt.add_theme_color_override("font_color", Color(1.0, 0.65, 0.72))
	vh_head.add_child(l_vt)

	lbl_vlog_status = Label.new()
	lbl_vlog_status.text = "Rekam vlog di luar rumah lalu upload di sini!"
	lbl_vlog_status.add_theme_font_size_override("font_size", 11)
	lbl_vlog_status.add_theme_color_override("font_color", Color(0.55, 0.92, 0.72))
	vh_head.add_child(lbl_vlog_status)

	var sc_v = ScrollContainer.new()
	sc_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc_v.custom_minimum_size = Vector2(0, 125)
	sc_v.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc_v)

	box_vlog_pc = VBoxContainer.new()
	box_vlog_pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box_vlog_pc.add_theme_constant_override("separation", 6)
	sc_v.add_child(box_vlog_pc)

func _buat_app_note(parent: Control):
	var res = _buat_kerangka_jendela(parent, "catatan_streamer.txt — Notepad", 520, 340, Color(0.95, 0.75, 0.22, 0.85), "res://assets/ui/pc/icon_note.png")
	win_note = res[0]
	var v: VBoxContainer = res[1]

	# Menu bar Notepad Windows
	var m_bar = Label.new()
	m_bar.text = "File    Edit    Format    View    Help"
	m_bar.add_theme_font_size_override("font_size", 11)
	m_bar.add_theme_color_override("font_color", Color(0.68, 0.72, 0.80))
	v.add_child(m_bar)

	var editor_box = PanelContainer.new()
	editor_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor_box.add_theme_stylebox_override("panel", _box_style(Color(0.08, 0.09, 0.11, 1.0), Color(1, 1, 1, 0.08), 6, 1, 12, 10))
	v.add_child(editor_box)

	var txt = Label.new()
	txt.text = "ATURAN & TIPS STREAMER:\n\n" + \
		"1. Jadwal Live Stream: 19:00 malam - 02:00 pagi.\n" + \
		"2. Durasi Live minimal 5 menit (tombol Akhiri Live muncul di 05:00) dan maksimal 7 menit.\n" + \
		"3. Jawab pertanyaan penonton sebelum 12 detik habis — kalau telat, Hype turun!\n" + \
		"4. Matikan lampu kamar (Mode RGB) untuk Bonus +25% Donasi & Subs.\n" + \
		"5. Jam Tidur: 22:00 - 04:00 (bangun +7 jam, lewat 07:00 disebut kesiangan)."
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD
	txt.add_theme_font_size_override("font_size", 13)
	txt.add_theme_color_override("font_color", Color(0.92, 0.94, 0.96))
	editor_box.add_child(txt)

	var st_bar = Label.new()
	st_bar.text = "Ln 7, Col 1    |    100%    |    Windows (CRLF)    |    UTF-8"
	st_bar.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	st_bar.add_theme_font_size_override("font_size", 11)
	st_bar.add_theme_color_override("font_color", Color(0.58, 0.62, 0.70))
	v.add_child(st_bar)

func _buat_app_info(parent: Control):
	var res = _buat_kerangka_jendela(parent, "System Info", 500, 300, Color(0.4, 0.6, 0.9), "res://assets/ui/pc/icon_thispc.png")
	win_info = res[0]
	var v: VBoxContainer = res[1]
	lbl_info_title = res[3]
	icon_info_title = res[4]

	var box = PanelContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_stylebox_override("panel", _box_style(Color(0.08, 0.09, 0.12, 1.0), Color(1, 1, 1, 0.08), 8, 1, 14, 12))
	v.add_child(box)

	lbl_info_body = Label.new()
	lbl_info_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_info_body.add_theme_font_size_override("font_size", 13)
	lbl_info_body.add_theme_color_override("font_color", Color(0.90, 0.93, 0.98))
	box.add_child(lbl_info_body)

func _buat_start_menu(parent: Control):
	start_menu = PanelContainer.new()
	start_menu.anchor_left = 0.0
	start_menu.anchor_right = 0.0
	start_menu.anchor_top = 1.0
	start_menu.anchor_bottom = 1.0
	start_menu.offset_left = 8
	start_menu.offset_right = 310
	start_menu.offset_top = -360
	start_menu.offset_bottom = -52
	start_menu.visible = false
	var sm = _box_style(Color(0.11, 0.12, 0.16, 0.97), Color(1, 1, 1, 0.14), 10, 1, 14, 12)
	sm.shadow_color = Color(0, 0, 0, 0.65)
	sm.shadow_size = 16
	start_menu.add_theme_stylebox_override("panel", sm)
	parent.add_child(start_menu)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	start_menu.add_child(v)

	var head = Label.new()
	head.text = "Pinned Apps  •  Rudi PC"
	head.add_theme_font_size_override("font_size", 13)
	head.add_theme_color_override("font_color", Color(0.85, 0.90, 1.0))
	v.add_child(head)

	var g = GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)

	g.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_obs.png", "OBS Studio", func(): _buka_app("obs")))
	g.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_shop.png", "Toko Gear", func(): _buka_app("shop")))
	g.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_tube.png", "RudiTube", func(): _buka_app("channel")))
	g.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_note.png", "Catatan", func(): _buka_app("note")))
	g.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_spotify.png", "Spotify", func(): _toggle_spotify()))
	g.add_child(_buat_ikon_desktop("res://assets/ui/pc/icon_settings.png", "Settings", func(): _buka_info("Windows Settings", "res://assets/ui/pc/icon_settings.png", "Resolusi: 1920 x 1080 (60 Hz)\nMode RGB Kamar: " + ("AKTIF (+25%)" if _is_rgb_aktif() else "NONAKTIF"))))

	var btn_off = Button.new()
	btn_off.text = " ⏻  Shut Down PC [ESC] "
	btn_off.custom_minimum_size = Vector2(0, 34)
	_style_close_btn(btn_off)
	btn_off.pressed.connect(_tutup_menu)
	v.add_child(btn_off)

func _buka_info(judul: String, path_ikon: String, isi: String):
	if sedang_live:
		return
	_tutup_semua_app()
	lbl_info_title.text = judul
	icon_info_title.texture = load(path_ikon)
	lbl_info_body.text = isi
	win_info.visible = true

func _toggle_spotify():
	if sedang_live:
		return
	musik_spotify_nyala = !musik_spotify_nyala
	if musik_spotify_nyala:
		var st = load("res://assets/audio/bgm_santai.wav")
		if st != null:
			audio_bgm.stream = st
			audio_bgm.play()
		_buka_info("Spotify — Now Playing", "res://assets/ui/pc/icon_spotify.png", "🎵 Sedang Memutar:\nLo-Fi Beats to Stream & Chill To\n\nStatus: PLAYING (▶)\nKlik ikon Spotify lagi untuk pause musik.")
	else:
		audio_bgm.stop()
		_buka_info("Spotify — Paused", "res://assets/ui/pc/icon_spotify.png", "⏸ Musik dijeda.\n\nKlik ikon Spotify lagi untuk memutar musik santai.")

func _tutup_semua_app():
	if sedang_live:
		return
	win_obs.visible = false
	win_shop.visible = false
	win_channel.visible = false
	win_note.visible = false
	if win_info != null:
		win_info.visible = false
	if start_menu != null:
		start_menu.visible = false
	facecam_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _buka_app(app_id: String):
	if sedang_live:
		return
	_tutup_semua_app()
	if app_id == "obs":
		win_obs.visible = true
		_update_info_rgb()
		facecam_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		await get_tree().process_frame
		_arahkan_facecam_ke_wajah()
	elif app_id == "shop":
		win_shop.visible = true
		_update_tombol_upgrade()
	elif app_id == "channel":
		win_channel.visible = true
		_update_channel_info()
	elif app_id == "note":
		win_note.visible = true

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

func _update_channel_info():
	var subs = root.subscribers if (root != null and "subscribers" in root) else 0
	var rank = "Pemula"
	var next_name = "Creator Aktif"
	var next_target = 30
	if subs >= 1000:
		rank = "Superstar Creator"
		next_name = "MAX RANK"
		next_target = 1000
	elif subs >= 300:
		rank = "Pro Streamer"
		next_name = "Superstar Creator"
		next_target = 1000
	elif subs >= 100:
		rank = "Rising Star"
		next_name = "Pro Streamer"
		next_target = 300
	elif subs >= 30:
		rank = "Creator Aktif"
		next_name = "Rising Star"
		next_target = 100

	lbl_ch_rank.text = "Rank Streamer: " + rank
	lbl_ch_subs.text = str(subs)
	lbl_ch_live.text = str(total_stream) + "x"
	lbl_ch_uang.text = _fmt_rp(total_penghasilan)
	bar_ch_rank.max_value = next_target
	bar_ch_rank.value = min(subs, next_target)
	lbl_ch_next.text = "Menuju " + next_name + ":  " + str(subs) + " / " + str(next_target) + " Subs"
	lbl_ch_gear.text = "Gear Aktif:  Mic Lv." + str(lv_mic) + "  •  Webcam Lv." + str(lv_cam) + "  •  Internet Lv." + str(lv_net)
	_bangun_daftar_vlog_pc()

func _bangun_daftar_vlog_pc():
	if box_vlog_pc == null:
		return
	for c in box_vlog_pc.get_children():
		c.queue_free()
	var list_v: Array = root.daftar_vlog if (root != null and "daftar_vlog" in root) else []
	if list_v.size() == 0:
		var l_kosong = Label.new()
		l_kosong.text = "Belum ada rekaman vlog. Keluar rumah & klik '📹 Rekam Vlog' (Review Bakso / Wawancara Pak RT)!"
		l_kosong.autowrap_mode = TextServer.AUTOWRAP_WORD
		l_kosong.add_theme_font_size_override("font_size", 12)
		l_kosong.add_theme_color_override("font_color", Color(0.62, 0.68, 0.78))
		box_vlog_pc.add_child(l_kosong)
		return

	var mult_pc = 1.0 + (lv_cam - 1) * 0.15 + (lv_net - 1) * 0.10
	for i in range(list_v.size()):
		var dv = list_v[i]
		if typeof(dv) != TYPE_DICTIONARY:
			continue
		var card = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _box_style(Color(0.11, 0.13, 0.20, 1.0), Color(0.95, 0.30, 0.48, 0.45), 10, 1, 10, 8))
		box_vlog_pc.add_child(card)

		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		card.add_child(h)

		var tv = VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(tv)

		var l1 = Label.new()
		l1.text = "[" + str(dv.get("kategori", "Vlog")) + "] " + str(dv.get("judul", "Vlog Rudi"))
		l1.add_theme_font_size_override("font_size", 13)
		l1.add_theme_color_override("font_color", Color(1, 1, 1))
		tv.add_child(l1)

		var v_est = int(round(int(dv.get("est_views", 700)) * mult_pc))
		var s_est = int(round(int(dv.get("est_subs", 7)) * mult_pc))
		var u_est = int(round(int(dv.get("est_uang", 16000)) * mult_pc))
		var l2 = Label.new()
		l2.text = "Est. " + str(v_est) + " Views  •  +" + str(s_est) + " Subs  •  +" + _fmt_rp(u_est) + " AdSense"
		l2.add_theme_font_size_override("font_size", 11)
		l2.add_theme_color_override("font_color", Color(0.58, 0.92, 0.72))
		tv.add_child(l2)

		var idx_cap = i
		var b_up = Button.new()
		b_up.text = " 🚀 Upload "
		b_up.custom_minimum_size = Vector2(98, 32)
		b_up.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b_up.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b_up.add_theme_stylebox_override("normal", _box_style(Color(0.84, 0.18, 0.34, 1.0), Color(1.0, 0.45, 0.58, 0.8), 8, 1, 8, 4))
		b_up.add_theme_color_override("font_color", Color(1, 1, 1))
		b_up.pressed.connect(func(): _upload_vlog_index(idx_cap))
		h.add_child(b_up)

func _upload_vlog_index(idx: int):
	if sedang_upload_vlog or root == null or not ("daftar_vlog" in root):
		return
	if idx < 0 or idx >= root.daftar_vlog.size():
		return
	sedang_upload_vlog = true
	var dv: Dictionary = root.daftar_vlog[idx]
	var mult_pc = 1.0 + (lv_cam - 1) * 0.15 + (lv_net - 1) * 0.10
	var final_views = int(round(int(dv.get("est_views", 700)) * mult_pc))
	var final_subs = int(round(int(dv.get("est_subs", 7)) * mult_pc))
	var final_uang = int(round(int(dv.get("est_uang", 16000)) * mult_pc))

	if lbl_vlog_status != null:
		lbl_vlog_status.text = "⏳ Mengupload vlog ke RudiTube..."
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree():
		sedang_upload_vlog = false
		return

	if idx < root.daftar_vlog.size():
		root.daftar_vlog.remove_at(idx)
	if root.has_method("tambah_subs"):
		root.tambah_subs(final_subs)
	if root.has_method("tambah_uang"):
		root.tambah_uang(final_uang, "AdSense Vlog: " + str(dv.get("kategori", "Vlog")))
	total_penghasilan += final_uang
	if "total_vlog_upload" in root:
		root.total_vlog_upload += 1
	if root.has_method("simpan_game"):
		root.simpan_game()
	_putar_sfx("res://assets/audio/sfx_notif.wav")
	if lbl_vlog_status != null:
		lbl_vlog_status.text = "🎉 Terupload! " + str(final_views) + " Views • +" + str(final_subs) + " Subs • +" + _fmt_rp(final_uang)
	sedang_upload_vlog = false
	_update_channel_info()

func _is_rgb_aktif() -> bool:
	return saklar != null and "lampu_nyala" in saklar and not saklar.lampu_nyala

func _update_info_rgb():
	if _is_rgb_aktif():
		lbl_rgb_bonus.text = "✨ MODE RGB AKTIF  •  Bonus +25% Donasi & Subs!"
		lbl_rgb_bonus.add_theme_color_override("font_color", Color(0.32, 0.95, 1.0))
	else:
		lbl_rgb_bonus.text = "Tips: Matikan lampu kamar (mode RGB) untuk Bonus +25%!"
		lbl_rgb_bonus.add_theme_color_override("font_color", Color(0.62, 0.68, 0.78))

func _harga_upgrade(lv: int) -> int:
	return lv * 45000

func _update_tombol_upgrade():
	var saldo_now = root.uang if (root != null and "uang" in root) else 0
	if lbl_shop_saldo != null:
		lbl_shop_saldo.text = "Saldo: " + _fmt_rp(saldo_now)

	lbl_lv_mic.text = "LV. " + str(lv_mic) + " / 5"
	bar_lv_mic.value = min(lv_mic, 5)
	btn_upg_mic.text = "MAX LEVEL" if lv_mic >= 5 else ("UPGRADE  •  " + _fmt_rp(_harga_upgrade(lv_mic)))
	btn_upg_mic.disabled = lv_mic >= 5

	lbl_lv_cam.text = "LV. " + str(lv_cam) + " / 5"
	bar_lv_cam.value = min(lv_cam, 5)
	btn_upg_cam.text = "MAX LEVEL" if lv_cam >= 5 else ("UPGRADE  •  " + _fmt_rp(_harga_upgrade(lv_cam)))
	btn_upg_cam.disabled = lv_cam >= 5

	lbl_lv_net.text = "LV. " + str(lv_net) + " / 5"
	bar_lv_net.value = min(lv_net, 5)
	btn_upg_net.text = "MAX LEVEL" if lv_net >= 5 else ("UPGRADE  •  " + _fmt_rp(_harga_upgrade(lv_net)))
	btn_upg_net.disabled = lv_net >= 5

func _beli_upgrade(jenis: String):
	if root == null or not ("uang" in root):
		return
	var lv = lv_mic if jenis == "mic" else (lv_cam if jenis == "cam" else lv_net)
	var harga = _harga_upgrade(lv)
	if root.uang < harga:
		lbl_status_shop.text = "Saldo belum cukup! Butuh Rp " + str(harga)
		_putar_sfx("res://assets/audio/sfx_fail.wav")
		return
	root.tambah_uang(-harga)
	if jenis == "mic": lv_mic += 1
	elif jenis == "cam": lv_cam += 1
	else: lv_net += 1
	lbl_status_shop.text = "Upgrade berhasil! Gear makin mantap!"
	_putar_sfx("res://assets/audio/sfx_notif.wav")
	_update_tombol_upgrade()

func _format_waktu(detik: float) -> String:
	var total = int(max(0.0, detik))
	var m = total / 60
	var s = total % 60
	return "%02d:%02d" % [m, s]

func _ambil_pool_kategori(kat: String) -> Array:
	if kat == "horror":
		return DataPertanyaan.EVENT_HORROR.duplicate()
	elif kat == "musik":
		return DataPertanyaan.EVENT_MUSIK.duplicate()
	return DataPertanyaan.EVENT_SANTAI.duplicate()

func _mulai_live(judul_konten: String, kategori: String, biaya_energi: int, base_rp: int, base_sub: int, bgm_path: String):
	if sedang_live or root == null:
		return
	if root.has_method("boleh_stream") and not root.boleh_stream():
		lbl_status_obs.text = "Belum waktunya live! Jadwal Stream: 19:00 - 02:00"
		_putar_sfx("res://assets/audio/sfx_fail.wav")
		return
	if root.has_method("pakai_energi") and not root.pakai_energi(biaya_energi):
		lbl_status_obs.text = "Stamina habis! Matikan lampu & tidur di kasur dulu."
		_putar_sfx("res://assets/audio/sfx_fail.wav")
		return

	sedang_live = true
	musik_spotify_nyala = false
	live_judul = judul_konten
	live_kategori = kategori
	live_base_rp = base_rp
	live_base_sub = base_sub
	live_waktu_berjalan = 0.0
	live_hype = 45
	live_bonus_rp = 0
	live_bonus_sub = 0
	live_chat_cd = 2.0
	live_event_cd = 4.5
	sedang_tanya = false
	sisa_waktu_jawab = 0.0

	antrean_kategori = _ambil_pool_kategori(live_kategori)
	antrean_kategori.shuffle()
	antrean_umum = DataPertanyaan.EVENT_UMUM.duplicate()
	antrean_umum.shuffle()
	_isi_ulang_antrean_chat()
	antrean_balasan_aktif.clear()

	konten_h.visible = false
	box_pilihan.visible = false
	bar_jawab.visible = false
	btn_stop_live.visible = false
	lbl_timer_jawab.text = ""
	lbl_stream_title.text = live_judul.to_upper()
	lbl_stream_sub.text = "Siaran baru dimulai! Tunggu pertanyaan & reaksi penonton di chat..."
	lbl_status_obs.text = "Hype: 45%  |  Stop tersedia setelah 05:00"
	badge_style.bg_color = Color(0.92, 0.14, 0.25, 0.95)
	chat_list.text = ""
	bar_live.value = 0

	# Putar audio BGM sesuai jenis konten/game!
	var bgm_st = load(bgm_path)
	if bgm_st != null:
		audio_bgm.stream = bgm_st
		audio_bgm.play()

	for i in range(3):
		_tampilkan_satu_komen_ambient()

func _isi_ulang_antrean_chat():
	antrean_komen_biasa = []
	antrean_komen_biasa.append_array(DataChat.KOMEN_LUCU)
	antrean_komen_biasa.append_array(DataChat.KOMEN_SERIUS)
	antrean_komen_biasa.append_array(DataChat.KOMEN_HUJATAN)
	antrean_komen_biasa.shuffle()
	if antrean_thread_interaksi.is_empty():
		antrean_thread_interaksi = DataChat.INTERAKSI_BALASAN.duplicate()
		antrean_thread_interaksi.shuffle()

func _format_pesan_mention(teks: String) -> String:
	# Sorot @Username dengan warna biru muda biar mirip balasan live chat asli!
	var hasil = ""
	var kata_list = teks.split(" ")
	for i in range(kata_list.size()):
		var k = kata_list[i]
		if k.begins_with("@") and k.length() > 1:
			hasil += "[color=#5dade2][b]" + k + "[/b][/color]"
		else:
			hasil += k
		if i < kata_list.size() - 1:
			hasil += " "
	return hasil

func _tulis_chat(user: String, warna: String, pesan: String):
	chat_list.append_text("[color=" + warna + "][b]" + user + ":[/b][/color] " + _format_pesan_mention(pesan) + "\n")

func _tampilkan_satu_komen_ambient():
	# Jika sedang ada interaksi penonton saling balas, teruskan balasannya dulu!
	if not antrean_balasan_aktif.is_empty():
		var balasan = antrean_balasan_aktif.pop_front()
		_tulis_chat(balasan[0], balasan[1], balasan[2])
		return

	# 38% peluang memicu interaksi baru (penonton saling balas @Mention 2-4 pesan beruntun!)
	if randf() < 0.38:
		if antrean_thread_interaksi.is_empty():
			antrean_thread_interaksi = DataChat.INTERAKSI_BALASAN.duplicate()
			antrean_thread_interaksi.shuffle()
		var thread_baru: Array = antrean_thread_interaksi.pop_back()
		for msg in thread_baru:
			antrean_balasan_aktif.append(msg)
		if not antrean_balasan_aktif.is_empty():
			var pertama = antrean_balasan_aktif.pop_front()
			_tulis_chat(pertama[0], pertama[1], pertama[2])
		return

	# 62% komentar biasa (Lucu, Serius, atau Hujatan) yang diacak tanpa diulang cepat
	if antrean_komen_biasa.is_empty():
		_isi_ulang_antrean_chat()
	var c = antrean_komen_biasa.pop_back()
	_tulis_chat(c[0], c[1], c[2])

func _munculkan_pertanyaan():
	# 75% pertanyaan sesuai kategori stream (Horror / Santai / Musik), 25% pertanyaan random umum!
	var pakai_umum = (randf() < 0.25)
	if pakai_umum:
		if antrean_umum.is_empty():
			antrean_umum = DataPertanyaan.EVENT_UMUM.duplicate()
			antrean_umum.shuffle()
		event_sekarang = antrean_umum.pop_back()
	else:
		if antrean_kategori.is_empty():
			antrean_kategori = _ambil_pool_kategori(live_kategori)
			antrean_kategori.shuffle()
		event_sekarang = antrean_kategori.pop_back()

	sedang_tanya = true
	sisa_waktu_jawab = WAKTU_JAWAB_DETIK

	lbl_stream_title.text = "MOMEN LIVE  •  " + live_judul.to_upper()
	lbl_stream_sub.text = event_sekarang["tanya"]
	bar_jawab.visible = true
	bar_jawab.value = WAKTU_JAWAB_DETIK
	box_pilihan.visible = true

	var opsi_list = event_sekarang["opsi"]
	for i in range(3):
		btn_pilihan[i].disabled = false
		btn_pilihan[i].text = str(i + 1) + ". " + opsi_list[i][0]

func _pilih_aksi_live(idx_opsi: int):
	if not sedang_live or not sedang_tanya:
		return
	sedang_tanya = false
	box_pilihan.visible = false
	bar_jawab.visible = false
	lbl_timer_jawab.text = ""

	var chosen = event_sekarang["opsi"][idx_opsi]
	var delta_hype: int = chosen[1]
	var bonus_rp: int = chosen[2]
	var bonus_sub: int = chosen[3]

	live_hype = clamp(live_hype + delta_hype, 10, 140)
	live_bonus_rp += bonus_rp
	live_bonus_sub += bonus_sub

	if delta_hype >= 0:
		_putar_sfx("res://assets/audio/sfx_notif.wav")
	else:
		_putar_sfx("res://assets/audio/sfx_fail.wav")

	chat_list.append_text("[color=" + chosen[5] + "][b]" + chosen[4] + ":[/b][/color] " + chosen[6] + "\n")
	var info_h = ("Hype +" + str(delta_hype) + "%") if delta_hype >= 0 else ("Hype " + str(delta_hype) + "%")
	lbl_stream_title.text = live_judul.to_upper()
	lbl_stream_sub.text = "Menunggu momen penonton berikutnya..."
	lbl_status_obs.text = info_h + "  |  Total Hype: " + str(live_hype) + "%"
	live_event_cd = randf_range(9.0, 14.0)

func _gagal_jawab_afk():
	sedang_tanya = false
	box_pilihan.visible = false
	bar_jawab.visible = false
	lbl_timer_jawab.text = ""
	live_hype = clamp(live_hype - 15, 10, 140)
	_putar_sfx("res://assets/audio/sfx_fail.wav")

	var c = CHAT_AFK[randi() % CHAT_AFK.size()]
	chat_list.append_text("[color=" + c[1] + "][b]" + c[0] + ":[/b][/color] " + c[2] + "\n")
	lbl_stream_title.text = live_judul.to_upper()
	lbl_stream_sub.text = "Kamu telat menjawab! Penonton kecewa karena dicuekin..."
	lbl_status_obs.text = "AFK / Cuek! Hype -15%  |  Total Hype: " + str(live_hype) + "%"
	live_event_cd = randf_range(9.0, 14.0)

func _selesaikan_live():
	if not sedang_live:
		return
	sedang_live = false
	sedang_tanya = false
	audio_bgm.stop()
	musik_spotify_nyala = false
	box_pilihan.visible = false
	bar_jawab.visible = false
	btn_stop_live.visible = false
	lbl_timer_jawab.text = ""

	# Perhitungan Ekonomi Seimbang (tidak terlalu gampang!)
	var mult_rgb = 1.25 if _is_rgb_aktif() else 1.0
	var mult_mic = 1.0 + (lv_mic - 1) * 0.25
	var mult_cam = 1.0 + (lv_cam - 1) * 0.30
	var mult_hype = clamp(live_hype / 85.0, 0.35, 1.65)
	var mult_durasi = clamp(live_waktu_berjalan / MIN_LIVE_DETIK, 0.5, 1.4)

	var dapat_uang = int((live_base_rp + live_bonus_rp) * mult_mic * mult_rgb * mult_hype * mult_durasi)
	var dapat_subs = max(1, int((live_base_sub + live_bonus_sub) * mult_cam * mult_rgb * mult_hype))
	total_stream += 1
	total_penghasilan += dapat_uang

	var rating = "VIRAL!" if live_hype >= 105 else ("RAMAI" if live_hype >= 70 else ("BIASA" if live_hype >= 40 else "SEPI"))
	_putar_sfx("res://assets/audio/sfx_notif.wav")
	chat_list.append_text("\n[color=#f4d03f][b]★ STREAM SELESAI (" + rating + ")[/b]\nDurasi: " + _format_waktu(live_waktu_berjalan) + "\n+Rp %d & +%d Subs[/color]\n" % [dapat_uang, dapat_subs])

	if root != null and root.has_method("tambah_uang"):
		root.tambah_uang(dapat_uang)
	if root != null and root.has_method("tambah_subs"):
		root.tambah_subs(dapat_subs)

	konten_h.visible = true
	lbl_live_badge.text = "● OFFLINE"
	badge_style.bg_color = Color(0.25, 0.27, 0.36, 0.95)
	lbl_stream_title.text = "SIAP LIVE STREAM"
	lbl_stream_sub.text = "Pilih topik konten di bawah (durasi 5 - 7 menit)."
	lbl_viewer.text = "0 penonton"
	bar_live.value = 0
	lbl_status_obs.text = "Selesai (" + rating + "): +Rp %d  |  +%d Subs" % [dapat_uang, dapat_subs]

func _muat_anim_typing(anim: AnimationPlayer):
	if anim == null or anim.has_animation_library("Typing"):
		return
	var lib = load("res://assets/animations/Typing.fbx")
	if lib is AnimationLibrary:
		anim.add_animation_library("Typing", lib)

func _cari_anim_duduk(anim: AnimationPlayer) -> String:
	_muat_anim_typing(anim)
	for nama in anim.get_animation_list():
		var low = nama.to_lower()
		if "typing" in low or "ketik" in low or "sit" in low or "duduk" in low:
			return nama
	return ""

func _arahkan_facecam_ke_wajah():
	if player == null or cam_facecam == null:
		return
	var rudi = player.get_node_or_null("rudi")
	var arah_depan = (to_global(Vector3(0.12, 0.0, -0.20)) - to_global(Vector3(0.12, 0.0, 0.72))).normalized()
	if rudi != null:
		arah_depan = rudi.global_transform.basis.z.normalized().rotated(Vector3.UP, deg_to_rad(-18.0))
	var target_wajah = to_global(Vector3(0.12, 1.42, 0.72))

	var s = player.find_child("GeneralSkeleton", true, false) as Skeleton3D
	if s != null:
		var head_idx = s.find_bone("Head")
		if head_idx != -1:
			target_wajah = s.to_global(s.get_bone_global_pose(head_idx).origin) + Vector3(0, 0.02, 0)

	cam_facecam.fov = 42.0
	cam_facecam.global_position = target_wajah + arah_depan * 1.25 + Vector3(0, 0.04, 0)
	cam_facecam.look_at(target_wajah - Vector3(0, 0.06, 0), Vector3.UP)

func _duduk_di_kursi():
	if player == null:
		return
	posisi_sebelum_duduk = player.global_position
	var col = player.get_node_or_null("CollisionShape3D")
	var rudi = player.get_node_or_null("rudi")
	var anim = player.get_node_or_null("rudi/AnimationPlayer") as AnimationPlayer
	if col != null:
		col.disabled = true

	var offset_y = -rudi.position.y if rudi != null else 1.0
	var pos_kursi = to_global(Vector3(0.12, -0.02, 0.72)) + Vector3(0, offset_y, 0)
	var arah_monitor = (to_global(Vector3(0.12, 0.0, -0.20)) - to_global(Vector3(0.12, 0.0, 0.72))).normalized()
	var sudut_monitor = atan2(arah_monitor.x, arah_monitor.z)

	player.global_position = pos_kursi
	if rudi != null:
		rudi.rotation = Vector3(0, sudut_monitor, 0)

	pakai_pose_manual = false
	if anim != null:
		var nama_duduk = _cari_anim_duduk(anim)
		if nama_duduk != "":
			var clip = anim.get_animation(nama_duduk)
			if clip != null:
				clip.loop_mode = Animation.LOOP_LINEAR
			anim.play(nama_duduk, 0.2)
		else:
			if anim.has_animation("IdleV4_2(maya_head)"):
				anim.play("IdleV4_2(maya_head)")
			anim.pause()
			_terapkan_pose_duduk_tulang(true)
			pakai_pose_manual = true

	if root != null and "hari" in root:
		lbl_taskbar_clock.text = "10:00 AM  |  Hari " + str(root.hari)

	# Transisi kamera mulus meluncur masuk ke depan monitor PC!
	var pos_target = to_global(Vector3(0.05, 1.05, -0.22))
	var pos_depan = to_global(Vector3(0.05, 1.12, 0.55))
	var tf_tujuan = Transform3D(Basis(), pos_depan).looking_at(pos_target, Vector3.UP)
	var pos_awal = to_global(Vector3(2.2, 2.3, 3.2))
	cam_monitor.global_transform = Transform3D(Basis(), pos_awal).looking_at(pos_target, Vector3.UP)
	cam_monitor.current = true

	ui_desktop.modulate.a = 0.0
	ui_desktop.visible = true
	var tw = create_tween().set_parallel(true)
	tw.tween_property(cam_monitor, "global_position", tf_tujuan.origin, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cam_monitor, "global_basis", tf_tujuan.basis, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(ui_desktop, "modulate:a", 1.0, 0.28).set_delay(0.26)
	await tw.finished
	sedang_transisi = false

func _terapkan_pose_duduk_tulang(duduk: bool):
	if player == null:
		return
	skel = player.find_child("GeneralSkeleton", true, false) as Skeleton3D
	if skel == null:
		return
	if duduk:
		idx_l_thigh = skel.find_bone("LeftUpperLeg")
		idx_r_thigh = skel.find_bone("RightUpperLeg")
		idx_l_shin = skel.find_bone("LeftLowerLeg")
		idx_r_shin = skel.find_bone("RightLowerLeg")
		if idx_l_thigh != -1: base_l_thigh = skel.get_bone_pose_rotation(idx_l_thigh)
		if idx_r_thigh != -1: base_r_thigh = skel.get_bone_pose_rotation(idx_r_thigh)
		if idx_l_shin != -1: base_l_shin = skel.get_bone_pose_rotation(idx_l_shin)
		if idx_r_shin != -1: base_r_shin = skel.get_bone_pose_rotation(idx_r_shin)

		var paha = Quaternion.from_euler(Vector3(deg_to_rad(82.0), 0, 0))
		var lutut = Quaternion.from_euler(Vector3(deg_to_rad(82.0), 0, 0))
		if idx_l_thigh != -1: skel.set_bone_pose_rotation(idx_l_thigh, base_l_thigh * paha)
		if idx_r_thigh != -1: skel.set_bone_pose_rotation(idx_r_thigh, base_r_thigh * paha)
		if idx_l_shin != -1: skel.set_bone_pose_rotation(idx_l_shin, base_l_shin * lutut)
		if idx_r_shin != -1: skel.set_bone_pose_rotation(idx_r_shin, base_r_shin * lutut)
	else:
		if idx_l_thigh != -1: skel.set_bone_pose_rotation(idx_l_thigh, base_l_thigh)
		if idx_r_thigh != -1: skel.set_bone_pose_rotation(idx_r_thigh, base_r_thigh)
		if idx_l_shin != -1: skel.set_bone_pose_rotation(idx_l_shin, base_l_shin)
		if idx_r_shin != -1: skel.set_bone_pose_rotation(idx_r_shin, base_r_shin)

func _bangun_dari_kursi():
	if player == null:
		return
	audio_bgm.stop()
	musik_spotify_nyala = false
	facecam_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if cam_utama != null:
		cam_utama.current = true
	var col = player.get_node_or_null("CollisionShape3D")
	var anim = player.get_node_or_null("rudi/AnimationPlayer") as AnimationPlayer
	if pakai_pose_manual:
		_terapkan_pose_duduk_tulang(false)
		pakai_pose_manual = false
	player.global_position = posisi_sebelum_duduk
	if anim != null and anim.has_animation("IdleV4_2(maya_head)"):
		anim.play("IdleV4_2(maya_head)", 0.2)
	if col != null:
		col.disabled = false

func paksa_tutup():
	if sedang_live:
		_selesaikan_live()
	_tutup_semua_app()
	menu_terbuka = false
	ui_desktop.visible = false
	_bangun_dari_kursi()

func _tutup_menu():
	if sedang_live or sedang_transisi or not menu_terbuka:
		return
	sedang_transisi = true
	_tutup_semua_app()

	# Transisi kamera mulus mundur kembali dari monitor ke kamera utama!
	if cam_monitor != null and cam_utama != null and cam_monitor.current:
		var pos_target = to_global(Vector3(0.05, 1.05, -0.22))
		var pos_balik = to_global(Vector3(2.2, 2.3, 3.2))
		var tf_balik = Transform3D(Basis(), pos_balik).looking_at(pos_target, Vector3.UP)
		var tw = create_tween().set_parallel(true)
		tw.tween_property(ui_desktop, "modulate:a", 0.0, 0.18)
		tw.tween_property(cam_monitor, "global_position", tf_balik.origin, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(cam_monitor, "global_basis", tf_balik.basis, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await tw.finished

	menu_terbuka = false
	ui_desktop.visible = false
	_bangun_dari_kursi()
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false
	sedang_transisi = false

func _process(delta):
	if player == null:
		return

	# Update jam & tanggal di Taskbar Windows secara real-time!
	if menu_terbuka and root != null and root.has_method("get_teks_jam") and root.has_method("get_teks_tanggal"):
		lbl_taskbar_clock.text = root.get_teks_jam() + "  |  " + root.get_teks_tanggal()

	# Update real-time timer saat Live Stream berlangsung (5-7 menit OOC)
	if sedang_live:
		# Cek batas jam 02:00 pagi!
		if root != null and root.has_method("boleh_stream") and not root.boleh_stream():
			chat_list.append_text("[color=#f5b041][b][INFO] Sudah jam 02:00 pagi! Live selesai otomatis.[/b][/color]\n")
			_selesaikan_live()
			return
		live_waktu_berjalan += delta
		bar_live.value = live_waktu_berjalan
		lbl_live_badge.text = "● LIVE  " + _format_waktu(live_waktu_berjalan) + " / 07:00"

		var mult_rgb = 1.25 if _is_rgb_aktif() else 1.0
		var base_v = 8 + int((root.subscribers if (root != null and "subscribers" in root) else 0) * 0.15) + (lv_net - 1) * 10
		var v_now = int((base_v + live_hype * 0.45) * mult_rgb)
		lbl_viewer.text = str(max(3, v_now)) + " penonton"

		# Munculkan tombol Stop setelah 5 menit (300 detik)
		if live_waktu_berjalan >= MIN_LIVE_DETIK and not btn_stop_live.visible:
			btn_stop_live.visible = true
			chat_list.append_text("[color=#58d68d][b][INFO] Sudah 5 menit! Kamu sekarang bisa klik 'Akhiri Live' kapan saja.[/b][/color]\n")

		# Otomatis selesai di menit ke-7 (420 detik)
		if live_waktu_berjalan >= MAX_LIVE_DETIK:
			_selesaikan_live()
			return

		# Chat penonton aktif mengalir (lebih cepat saat ada yang saling balas @Mention!)
		live_chat_cd -= delta
		if live_chat_cd <= 0.0:
			_tampilkan_satu_komen_ambient()
			if not antrean_balasan_aktif.is_empty():
				live_chat_cd = randf_range(1.3, 2.3)
			else:
				live_chat_cd = randf_range(2.0, 3.6)

		# Timer mundur saat ada pertanyaan (12 detik) atau tunggu pertanyaan berikutnya
		if sedang_tanya:
			sisa_waktu_jawab -= delta
			bar_jawab.value = max(0.0, sisa_waktu_jawab)
			lbl_timer_jawab.text = "Jawab: " + str(int(ceil(max(0.0, sisa_waktu_jawab)))) + "d"
			if sisa_waktu_jawab <= 4.0:
				lbl_timer_jawab.add_theme_color_override("font_color", Color(1.0, 0.30, 0.35))
			else:
				lbl_timer_jawab.add_theme_color_override("font_color", Color(0.4, 0.92, 1.0))
			if sisa_waktu_jawab <= 0.0:
				_gagal_jawab_afk()
		else:
			live_event_cd -= delta
			if live_event_cd <= 0.0:
				_munculkan_pertanyaan()

	if menu_terbuka:
		ui_prompt.visible = false
		return

	var pos_p = Vector2(player.global_position.x, player.global_position.z)
	var pos_pc = Vector2(global_position.x, global_position.z)
	ui_prompt.visible = pos_p.distance_to(pos_pc) <= jarak_interaksi

func _buka_pc_interaksi():
	if player == null or sedang_live or menu_terbuka or sedang_transisi:
		return
	var pos_p = Vector2(player.global_position.x, player.global_position.z)
	var pos_pc = Vector2(global_position.x, global_position.z)
	if pos_p.distance_to(pos_pc) <= jarak_interaksi:
		menu_terbuka = true
		sedang_transisi = true
		ui_prompt.visible = false
		_tutup_semua_app()
		if "sedang_tidur" in player:
			player.sedang_tidur = true
		_duduk_di_kursi()

func _unhandled_input(event):
	if player == null or sedang_live:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if menu_terbuka:
				_tutup_menu()
				return
			_buka_pc_interaksi()
		elif event.keycode == KEY_ESCAPE and menu_terbuka:
			_tutup_menu()
