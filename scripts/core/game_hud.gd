extends Node3D

var hari = 1
var tanggal = 1
var bulan = 1     # 1 = Januari .. 12 = Desember
var tahun = 2027
var hari_ke_minggu = 5 # 0=Minggu .. 5=Jumat (1 Jan 2027 = Jumat)

# Sistem Jam: 24 jam = 24 menit OOC (1 detik nyata = 1 menit di game!)
# Mulai di 18:50 biar langsung bisa coba jadwal live jam 19:00
var waktu_menit: float = 18.0 * 60.0 + 50.0
var waktu_jalan: bool = true
var sudah_auto_tidur_hari_ini: bool = false

const NAMA_HARI = ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"]
const NAMA_BULAN = ["", "Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"]
const NAMA_BULAN_SINGKAT = ["", "Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]
const HARI_PER_BULAN = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

const HpRudiScript = preload("res://scripts/systems/hp_rudi.gd")
const TasRudiScript = preload("res://scripts/systems/tas_rudi.gd")
const SofaGamingScript = preload("res://scripts/interactables/sofa_gaming.gd")
const AreaLuarScript = preload("res://scripts/systems/area_luar.gd")
const AdminPanelScript = preload("res://scripts/systems/admin_panel.gd")
const SplashIntroScript = preload("res://scripts/core/splash_intro.gd")
const MainMenuScript = preload("res://scripts/core/main_menu.gd")
const SAVE_PATH = "user://save_rudi.json"

var slot_aktif: int = 1
var kecepatan_waktu: float = 1.0
var uang = 50000
var subscribers = 0
var energi = 100
var max_energi = 100
var lapar: float = 90.0 # 100 = Kenyang, 0 = Kelaparan
var haus: float = 90.0  # 100 = Segar, 0 = Kehausan
var mood: float = 85.0  # 100 = Bahagia, 0 = Bad Mood
var _kebutuhan_ui_cd: float = 0.0
var riwayat_transaksi: Array = []
var keakraban_npc: Dictionary = {
	"mas_ipit": 0, "rt_joko": 0, "bambang": 0, "dinda": 0, "nisa": 0, "haji_rahman": 0, "dedi": 0
}
var daftar_vlog: Array = []
var total_vlog_upload: int = 0
var hp_rudi: Node
var tas_rudi: Node
var main_menu: Node
var bgm_lofi: AudioStreamPlayer
var bgm_lofi_aktif: bool = true
var _auto_save_cd: float = 15.0
var spawn_awal_pos: Vector3 = Vector3.ZERO
var last_safe_pos: Vector3 = Vector3.ZERO
var last_safe_rot_y: float = 0.0
var _ada_pos_aman: bool = false
var last_di_luar: bool = false
var last_out_pos: Vector3 = Vector3(37.35, 1.12, -0.80)
var last_out_rot_y: float = 0.0

var hud_layer: CanvasLayer
var lbl_hari: Label
var lbl_jam: Label
var lbl_uang: Label
var lbl_subs: Label
var bar_energi: ProgressBar
var lbl_energi_val: Label
var fill_energi: StyleBoxFlat
var bar_lapar: ProgressBar
var fill_lapar: StyleBoxFlat
var bar_haus: ProgressBar
var fill_haus: StyleBoxFlat
var bar_mood: ProgressBar
var fill_mood: StyleBoxFlat
var lbl_mood_ico: Label
var card_uang: PanelContainer
var card_subs: PanelContainer

# Sistem Matahari & Siklus Siang-Malam (Pagi -> Siang -> Sore -> Terbenam -> Malam)
var sun_light: DirectionalLight3D
var window_light: OmniLight3D
var sun_beam: SpotLight3D
var world_env: WorldEnvironment
var lampu_kamar: DirectionalLight3D
var saklar_ref: Node

const KEYFRAME_LANGIT = [
	# [jam, sun_color, sun_energy, ambient_color, bg_color, win_color, win_energy]
	[0.0,  Color(1.00, 0.85, 0.66), 0.46, Color(0.56, 0.52, 0.64), Color(0.08, 0.09, 0.16), Color(0.24, 0.34, 0.58), 0.35],
	[5.5,  Color(1.00, 0.54, 0.32), 0.38, Color(0.55, 0.36, 0.44), Color(0.18, 0.14, 0.26), Color(1.00, 0.58, 0.34), 1.05],
	[7.0,  Color(1.00, 0.84, 0.56), 0.85, Color(1.00, 0.91, 0.78), Color(0.36, 0.52, 0.68), Color(1.00, 0.85, 0.58), 1.55],
	[12.0, Color(1.00, 0.98, 0.93), 1.15, Color(0.96, 0.98, 1.00), Color(0.42, 0.64, 0.84), Color(0.84, 0.94, 1.00), 1.75],
	[16.0, Color(1.00, 0.78, 0.48), 0.95, Color(1.00, 0.87, 0.72), Color(0.44, 0.50, 0.66), Color(1.00, 0.76, 0.44), 1.60],
	[17.75,Color(1.00, 0.42, 0.24), 0.72, Color(0.76, 0.40, 0.42), Color(0.34, 0.20, 0.30), Color(1.00, 0.42, 0.22), 1.85],
	[18.75,Color(0.74, 0.30, 0.48), 0.28, Color(0.30, 0.22, 0.38), Color(0.14, 0.10, 0.22), Color(0.82, 0.34, 0.50), 0.95],
	[19.5, Color(1.00, 0.85, 0.66), 0.46, Color(0.56, 0.52, 0.64), Color(0.08, 0.09, 0.16), Color(0.24, 0.34, 0.58), 0.35],
	[24.0, Color(1.00, 0.85, 0.66), 0.46, Color(0.56, 0.52, 0.64), Color(0.08, 0.09, 0.16), Color(0.24, 0.34, 0.58), 0.35]
]

func _ready():
	_buat_hud()
	_setup_matahari()
	_terapkan_tekstur_lantai()
	_setup_bgm_lofi()
	hp_rudi = HpRudiScript.new()
	hp_rudi.name = "HpRudi"
	add_child(hp_rudi)
	tas_rudi = TasRudiScript.new()
	tas_rudi.name = "TasRudi"
	add_child(tas_rudi)
	var sofa_g = SofaGamingScript.new()
	sofa_g.name = "SofaGaming"
	add_child(sofa_g)
	var area_luar = AreaLuarScript.new()
	area_luar.name = "AreaLuar"
	add_child(area_luar)
	var admin_panel = AdminPanelScript.new()
	admin_panel.name = "AdminPanel"
	add_child(admin_panel)
	main_menu = MainMenuScript.new()
	main_menu.name = "MainMenu"
	add_child(main_menu)
	var splash = SplashIntroScript.new()
	splash.name = "SplashIntro"
	add_child(splash)
	var p_init = get_node_or_null("Player") as Node3D
	if p_init != null:
		spawn_awal_pos = p_init.global_position
		last_safe_pos = spawn_awal_pos
		_ada_pos_aman = true
	call_deferred("_muat_game_awal")

func _terapkan_tekstur_lantai():
	var lantai = get_node_or_null("Lantai")
	var tex = load("res://assets/int_rumah/lantai_kayu_oak.png") as Texture2D
	if lantai != null and tex != null and "material" in lantai:
		var mat = StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.albedo_color = Color(1.0, 1.0, 1.0)
		mat.roughness = 0.82
		mat.metallic = 0.0
		mat.uv1_scale = Vector3(4.0, 4.0, 4.0)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		lantai.material = mat

func _setup_bgm_lofi():
	bgm_lofi = AudioStreamPlayer.new()
	bgm_lofi.name = "BgmLofi"
	bgm_lofi.volume_db = -11.5
	var st = load("res://assets/audio/bgm_lofi_chill.wav")
	if st != null:
		if st is AudioStreamWAV:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_begin = 0
			st.loop_end = int(st.get_length() * st.mix_rate)
		bgm_lofi.stream = st
	bgm_lofi.finished.connect(func():
		if bgm_lofi_aktif and bgm_lofi != null and bgm_lofi.stream != null:
			bgm_lofi.play()
	)
	add_child(bgm_lofi)
	if bgm_lofi_aktif and bgm_lofi.stream != null:
		bgm_lofi.play()

func _muat_game_awal():
	muat_game()
	_update_tampilan()
	_update_siklus_matahari()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		simpan_game()

func _setup_matahari():
	world_env = get_node_or_null("WorldEnvironment") as WorldEnvironment
	lampu_kamar = get_node_or_null("DirectionalLight3D2") as DirectionalLight3D
	saklar_ref = get_node_or_null("saklar_lampu")

	# Pastikan WorldEnvironment memakai Background Color & Tonemapping Filmic agar tampilan hangat & halus!
	if world_env != null and world_env.environment != null:
		world_env.environment.background_mode = Environment.BG_COLOR
		world_env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		world_env.environment.tonemap_exposure = 1.05

	# Buat Matahari 3D (DirectionalLight3D) yang bergerak dari terbit sampai terbenam
	sun_light = DirectionalLight3D.new()
	sun_light.name = "Matahari3D"
	sun_light.shadow_enabled = false
	sun_light.shadow_bias = 0.06
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun_light.directional_shadow_max_distance = 35.0
	add_child(sun_light)

	# Cahaya matahari yang masuk lewat jendela kamar (jendela_tirai)
	var jendela = get_node_or_null("jendela_tirai")
	if jendela != null:
		window_light = OmniLight3D.new()
		window_light.name = "CahayaJendela"
		window_light.omni_range = 5.5
		window_light.position = Vector3(0.0, 0.0, 0.65)
		jendela.add_child(window_light)

		# Sorotan sinar matahari menembus jendela ke lantai kamar!
		sun_beam = SpotLight3D.new()
		sun_beam.name = "SorotanMatahari"
		sun_beam.spot_range = 8.5
		sun_beam.spot_angle = 44.0
		sun_beam.spot_attenuation = 0.85
		sun_beam.shadow_enabled = false
		sun_beam.position = Vector3(0.0, 0.15, 0.35)
		sun_beam.rotation_degrees = Vector3(-34.0, 180.0, 0.0)
		jendela.add_child(sun_beam)

func _ikon_waktu() -> String:
	var j = waktu_menit / 60.0
	if j >= 5.5 and j < 9.0:
		return "🌅 "
	elif j >= 9.0 and j < 16.0:
		return "☀️ "
	elif j >= 16.0 and j < 19.0:
		return "🌇 "
	return "🌙 "

func _update_siklus_matahari():
	if sun_light == null:
		return
	var jam_f = fmod(waktu_menit / 60.0, 24.0)

	# Cari 2 keyframe langit yang mengapit jam sekarang lalu interpolasi mulus!
	var k0 = KEYFRAME_LANGIT[0]
	var k1 = KEYFRAME_LANGIT[1]
	for i in range(KEYFRAME_LANGIT.size() - 1):
		if jam_f >= KEYFRAME_LANGIT[i][0] and jam_f <= KEYFRAME_LANGIT[i + 1][0]:
			k0 = KEYFRAME_LANGIT[i]
			k1 = KEYFRAME_LANGIT[i + 1]
			break

	var span = max(0.001, float(k1[0] - k0[0]))
	var t = clamp((jam_f - float(k0[0])) / span, 0.0, 1.0)
	var s_col: Color = k0[1].lerp(k1[1], t)
	var s_en: float = lerp(float(k0[2]), float(k1[2]), t)
	var a_col: Color = k0[3].lerp(k1[3], t)
	var bg_col: Color = k0[4].lerp(k1[4], t)
	var w_col: Color = k0[5].lerp(k1[5], t)
	var w_en: float = lerp(float(k0[6]), float(k1[6]), t)

	# Sudut gerakan matahari: 05:30 (terbit timur) -> 12:15 (tinggi) -> 19:00 (terbenam barat)
	if jam_f >= 5.5 and jam_f <= 19.0:
		var prog = clamp((jam_f - 5.5) / 13.5, 0.0, 1.0)
		var elev = lerp(-14.0, -68.0, sin(prog * PI))
		var azim = lerp(-68.0, 108.0, prog)
		sun_light.rotation_degrees = Vector3(elev, azim, 0.0)
	else:
		sun_light.rotation_degrees = Vector3(-58.0, 32.0, 0.0)

	var lampu_nyala = true
	if saklar_ref != null and "lampu_nyala" in saklar_ref:
		lampu_nyala = saklar_ref.lampu_nyala
	var al_ref = get_node_or_null("AreaLuar")
	var sedang_di_luar = (al_ref != null and "di_luar_rumah" in al_ref and al_ref.di_luar_rumah)

	# Pakai maksimal 1 DirectionalLight3D aktif agar GPU mobile tidak me-render 2 pass!
	sun_light.light_color = s_col
	sun_light.light_energy = s_en

	if sedang_di_luar:
		sun_light.visible = true
		if lampu_kamar != null:
			lampu_kamar.visible = false
	else:
		if lampu_kamar != null and lampu_nyala:
			sun_light.visible = false
			lampu_kamar.visible = true
			lampu_kamar.light_color = Color(1.0, 0.98, 0.95).lerp(s_col, clamp(s_en * 0.45, 0.0, 0.5))
			lampu_kamar.light_energy = lerp(0.85, 1.05, clamp(s_en / 1.15, 0.0, 1.0))
		else:
			if lampu_kamar != null:
				lampu_kamar.visible = false
				lampu_kamar.light_energy = 0.0
			sun_light.visible = (s_en > 0.15)

	if window_light != null:
		window_light.light_color = w_col
		window_light.light_energy = w_en
		window_light.visible = (not sedang_di_luar) and (w_en > 0.1)

	if sun_beam != null:
		sun_beam.light_color = s_col
		var is_siang = (jam_f >= 5.5 and jam_f <= 19.0)
		sun_beam.visible = (not sedang_di_luar) and is_siang
		sun_beam.light_energy = (w_en * 2.2) if is_siang else 0.0
		if is_siang:
			var prog_b = clamp((jam_f - 5.5) / 13.5, 0.0, 1.0)
			var beam_pitch = lerp(-22.0, -52.0, sin(prog_b * PI))
			var beam_yaw = lerp(155.0, 205.0, prog_b)
			sun_beam.rotation_degrees = Vector3(beam_pitch, beam_yaw, 0.0)

	if world_env != null and world_env.environment != null:
		world_env.environment.background_color = bg_col
		world_env.environment.ambient_light_color = a_col
		if sedang_di_luar:
			# Di luar rumah: ambient tinggi & merata (gaya Warung Life) agar terang rata tanpa sisi gelap kasar!
			world_env.environment.ambient_light_energy = lerp(0.72, 0.82, clamp(s_en / 1.15, 0.0, 1.0))
		elif lampu_nyala:
			world_env.environment.ambient_light_energy = lerp(0.22, 0.36, clamp(s_en / 1.15, 0.0, 1.0))
		else:
			world_env.environment.ambient_light_energy = lerp(0.05, 0.14, clamp(s_en / 1.15, 0.0, 1.0))

func _buat_glass_style(bg_col: Color = Color(1.0, 0.992, 0.949, 1.0)) -> StyleBoxFlat:
	# Gaya Komik Pop-Art: kertas krem/warna cerah + garis tinta hitam 3px + bayangan komik 4x4 tegas!
	var s = StyleBoxFlat.new()
	s.bg_color = bg_col
	s.border_color = Color(0.08, 0.08, 0.10, 1.0)
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	s.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	s.shadow_size = 1
	s.shadow_offset = Vector2(4, 4)
	s.content_margin_left = 14
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func _buat_hud():
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 5
	add_child(hud_layer)

	# ==========================================================
	# 1. POJOK KIRI ATAS: Kartu Profil Streamer + Hari + Energi
	# ==========================================================
	var card_kiri = PanelContainer.new()
	card_kiri.position = Vector2(20, 18)
	card_kiri.add_theme_stylebox_override("panel", _buat_glass_style())
	hud_layer.add_child(card_kiri)

	var hbox_kiri = HBoxContainer.new()
	hbox_kiri.add_theme_constant_override("separation", 14)
	card_kiri.add_child(hbox_kiri)

	# Avatar Badge Komik "R" merah coral + garis tinta hitam
	var avatar_box = PanelContainer.new()
	avatar_box.custom_minimum_size = Vector2(48, 48)
	avatar_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var av_style = StyleBoxFlat.new()
	av_style.bg_color = Color(1.0, 0.35, 0.37, 1.0)
	av_style.border_color = Color(0.08, 0.08, 0.10, 1.0)
	av_style.set_border_width_all(3)
	av_style.set_corner_radius_all(12)
	av_style.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	av_style.shadow_size = 1
	av_style.shadow_offset = Vector2(3, 3)
	avatar_box.add_theme_stylebox_override("panel", av_style)
	hbox_kiri.add_child(avatar_box)

	var lbl_av = Label.new()
	lbl_av.text = "R"
	lbl_av.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_av.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_av.add_theme_font_size_override("font_size", 24)
	lbl_av.add_theme_color_override("font_color", Color(1, 1, 1))
	lbl_av.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.10))
	lbl_av.add_theme_constant_override("outline_size", 4)
	avatar_box.add_child(lbl_av)

	# Info kanan avatar (Nama + Hari + Energy Bar)
	var vbox_info = VBoxContainer.new()
	vbox_info.add_theme_constant_override("separation", 5)
	hbox_kiri.add_child(vbox_info)

	var top_row = HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	vbox_info.add_child(top_row)

	var lbl_nama = Label.new()
	lbl_nama.text = "RUDI LIVE"
	lbl_nama.add_theme_font_size_override("font_size", 15)
	lbl_nama.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	top_row.add_child(lbl_nama)

	# Pill Hari (Kuning Komik + tinta hitam)
	var day_pill = PanelContainer.new()
	var day_style = StyleBoxFlat.new()
	day_style.bg_color = Color(1.0, 0.85, 0.24, 1.0)
	day_style.border_color = Color(0.08, 0.08, 0.10, 1.0)
	day_style.set_border_width_all(2)
	day_style.set_corner_radius_all(6)
	day_style.content_margin_left = 8
	day_style.content_margin_right = 8
	day_style.content_margin_top = 1
	day_style.content_margin_bottom = 1
	day_pill.add_theme_stylebox_override("panel", day_style)
	top_row.add_child(day_pill)

	lbl_hari = Label.new()
	lbl_hari.add_theme_font_size_override("font_size", 12)
	lbl_hari.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	day_pill.add_child(lbl_hari)

	# Pill Jam Digital di HUD (Biru Cyan Komik + tinta hitam)
	var clock_pill = PanelContainer.new()
	var clock_style = StyleBoxFlat.new()
	clock_style.bg_color = Color(0.22, 0.74, 0.97, 1.0)
	clock_style.border_color = Color(0.08, 0.08, 0.10, 1.0)
	clock_style.set_border_width_all(2)
	clock_style.set_corner_radius_all(6)
	clock_style.content_margin_left = 8
	clock_style.content_margin_right = 8
	clock_style.content_margin_top = 1
	clock_style.content_margin_bottom = 1
	clock_pill.add_theme_stylebox_override("panel", clock_style)
	top_row.add_child(clock_pill)

	lbl_jam = Label.new()
	lbl_jam.add_theme_font_size_override("font_size", 12)
	lbl_jam.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	clock_pill.add_child(lbl_jam)

	# Baris Energi
	var energi_row = HBoxContainer.new()
	energi_row.add_theme_constant_override("separation", 8)
	vbox_info.add_child(energi_row)

	var lbl_e_tag = Label.new()
	lbl_e_tag.text = "STAMINA"
	lbl_e_tag.add_theme_font_size_override("font_size", 11)
	lbl_e_tag.add_theme_color_override("font_color", Color(0.12, 0.12, 0.16))
	energi_row.add_child(lbl_e_tag)

	bar_energi = ProgressBar.new()
	bar_energi.custom_minimum_size = Vector2(130, 12)
	bar_energi.max_value = max_energi
	bar_energi.value = energi
	bar_energi.show_percentage = false
	bar_energi.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var bg_bar = StyleBoxFlat.new()
	bg_bar.bg_color = Color(0.90, 0.91, 0.93, 1.0)
	bg_bar.border_color = Color(0.08, 0.08, 0.10, 1.0)
	bg_bar.set_border_width_all(2)
	bg_bar.set_corner_radius_all(6)
	bar_energi.add_theme_stylebox_override("background", bg_bar)

	fill_energi = StyleBoxFlat.new()
	fill_energi.bg_color = Color(0.13, 0.77, 0.37, 1.0)
	fill_energi.border_color = Color(0.08, 0.08, 0.10, 1.0)
	fill_energi.set_border_width_all(2)
	fill_energi.set_corner_radius_all(6)
	bar_energi.add_theme_stylebox_override("fill", fill_energi)
	energi_row.add_child(bar_energi)

	lbl_energi_val = Label.new()
	lbl_energi_val.add_theme_font_size_override("font_size", 12)
	lbl_energi_val.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	energi_row.add_child(lbl_energi_val)

	# Baris Kebutuhan Hidup: Lapar (🍖), Haus (💧), Mood (😊)
	var needs_row = HBoxContainer.new()
	needs_row.add_theme_constant_override("separation", 8)
	vbox_info.add_child(needs_row)

	var _buat_mini_bar = func(ico: String, col: Color) -> Array:
		var hb = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 4)
		needs_row.add_child(hb)
		var li = Label.new()
		li.text = ico
		li.add_theme_font_size_override("font_size", 11)
		hb.add_child(li)
		var pb = ProgressBar.new()
		pb.custom_minimum_size = Vector2(46, 10)
		pb.max_value = 100.0
		pb.value = 90.0
		pb.show_percentage = false
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var bg_n = StyleBoxFlat.new()
		bg_n.bg_color = Color(0.90, 0.91, 0.93, 1.0)
		bg_n.border_color = Color(0.08, 0.08, 0.10, 1.0)
		bg_n.set_border_width_all(2)
		bg_n.set_corner_radius_all(5)
		pb.add_theme_stylebox_override("background", bg_n)
		var fl = StyleBoxFlat.new()
		fl.bg_color = col
		fl.border_color = Color(0.08, 0.08, 0.10, 1.0)
		fl.set_border_width_all(1)
		fl.set_corner_radius_all(5)
		pb.add_theme_stylebox_override("fill", fl)
		hb.add_child(pb)
		return [pb, fl, li]

	var r_lap = _buat_mini_bar.call("🍖", Color(0.98, 0.57, 0.24, 1.0))
	bar_lapar = r_lap[0]; fill_lapar = r_lap[1]
	var r_hau = _buat_mini_bar.call("💧", Color(0.22, 0.74, 0.97, 1.0))
	bar_haus = r_hau[0]; fill_haus = r_hau[1]
	var r_moo = _buat_mini_bar.call("😊", Color(0.96, 0.45, 0.71, 1.0))
	bar_mood = r_moo[0]; fill_mood = r_moo[1]; lbl_mood_ico = r_moo[2]

	# Tombol Menu Pause (☰) Kuning Komik + garis tinta hitam
	var btn_menu = Button.new()
	btn_menu.text = " ☰ "
	btn_menu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_menu.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var ms = StyleBoxFlat.new()
	ms.bg_color = Color(1.0, 0.85, 0.24, 1.0)
	ms.border_color = Color(0.08, 0.08, 0.10, 1.0)
	ms.set_border_width_all(2)
	ms.set_corner_radius_all(8)
	ms.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	ms.shadow_size = 1
	ms.shadow_offset = Vector2(3, 3)
	ms.content_margin_left = 8
	ms.content_margin_right = 8
	ms.content_margin_top = 4
	ms.content_margin_bottom = 4
	btn_menu.add_theme_stylebox_override("normal", ms)
	btn_menu.add_theme_stylebox_override("hover", ms)
	btn_menu.add_theme_stylebox_override("pressed", ms)
	btn_menu.add_theme_font_size_override("font_size", 16)
	btn_menu.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	btn_menu.add_theme_color_override("font_hover_color", Color(0.08, 0.08, 0.10))
	btn_menu.add_theme_color_override("font_pressed_color", Color(0.08, 0.08, 0.10))
	btn_menu.pressed.connect(func():
		if main_menu != null and main_menu.has_method("buka_menu"):
			main_menu.buka_menu(true)
	)
	hbox_kiri.add_child(btn_menu)

	# ==========================================================
	# 2. POJOK KANAN ATAS: 2 Kartu Statistik (Saldo & Subscribers)
	# ==========================================================
	var hbox_kanan = HBoxContainer.new()
	hbox_kanan.anchor_left = 1.0
	hbox_kanan.anchor_right = 1.0
	hbox_kanan.anchor_top = 0.0
	hbox_kanan.anchor_bottom = 0.0
	hbox_kanan.offset_left = -350
	hbox_kanan.offset_right = -20
	hbox_kanan.offset_top = 18
	hbox_kanan.offset_bottom = 86
	hbox_kanan.alignment = BoxContainer.ALIGNMENT_END
	hbox_kanan.add_theme_constant_override("separation", 12)
	hud_layer.add_child(hbox_kanan)

	# Kartu Saldo (Komik Hijau Lime #D9F99D + tinta hitam)
	card_uang = PanelContainer.new()
	card_uang.custom_minimum_size = Vector2(150, 0)
	card_uang.add_theme_stylebox_override("panel", _buat_glass_style(Color(0.85, 0.98, 0.62, 1.0)))
	hbox_kanan.add_child(card_uang)

	var v_uang = VBoxContainer.new()
	v_uang.add_theme_constant_override("separation", 1)
	card_uang.add_child(v_uang)

	var t_uang = Label.new()
	t_uang.text = "💰 SALDO"
	t_uang.add_theme_font_size_override("font_size", 10)
	t_uang.add_theme_color_override("font_color", Color(0.14, 0.24, 0.12))
	v_uang.add_child(t_uang)

	lbl_uang = Label.new()
	lbl_uang.add_theme_font_size_override("font_size", 19)
	lbl_uang.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	v_uang.add_child(lbl_uang)

	# Kartu Subscribers (Komik Pink Pastel #FBCFE8 + tinta hitam)
	card_subs = PanelContainer.new()
	card_subs.custom_minimum_size = Vector2(140, 0)
	card_subs.add_theme_stylebox_override("panel", _buat_glass_style(Color(0.98, 0.81, 0.91, 1.0)))
	hbox_kanan.add_child(card_subs)

	var v_subs = VBoxContainer.new()
	v_subs.add_theme_constant_override("separation", 1)
	card_subs.add_child(v_subs)

	var t_subs = Label.new()
	t_subs.text = "❤️ SUBSCRIBERS"
	t_subs.add_theme_font_size_override("font_size", 10)
	t_subs.add_theme_color_override("font_color", Color(0.45, 0.12, 0.24))
	v_subs.add_child(t_subs)

	lbl_subs = Label.new()
	lbl_subs.add_theme_font_size_override("font_size", 19)
	lbl_subs.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	v_subs.add_child(lbl_subs)

func _format_angka(n: int) -> String:
	var s = str(abs(n))
	var hasil = ""
	var count = 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			hasil = "." + hasil
		hasil = s[i] + hasil
		count += 1
	return ("-" + hasil) if n < 0 else hasil

func _process(delta):
	# Atur volume backsound Lo-Fi (otomatis pelan halus saat sedang live streaming di PC!)
	if bgm_lofi != null and bgm_lofi_aktif:
		var pc_n = get_node_or_null("pc_setup")
		var lagi_live = (pc_n != null and "sedang_live" in pc_n and pc_n.sedang_live)
		var target_db = -26.0 if lagi_live else -11.5
		bgm_lofi.volume_db = lerpf(bgm_lofi.volume_db, target_db, 4.0 * delta)

	if not waktu_jalan:
		return
	var menit_sebelum = waktu_menit
	var d_menit = delta * kecepatan_waktu
	waktu_menit += d_menit # 1 detik nyata = 1 menit game (24 jam = 24 menit!)

	# Penurunan alami Lapar, Haus & Mood sangat santai (update UI tiap 0.5 dtk agar hemat CPU/GPU!)
	lapar = clamp(lapar - d_menit * 0.035, 0.0, 100.0)
	haus = clamp(haus - d_menit * 0.050, 0.0, 100.0)
	if lapar < 20.0 or haus < 20.0:
		mood = clamp(mood - delta * 0.06, 0.0, 100.0)
	elif lapar >= 60.0 and haus >= 60.0:
		mood = clamp(mood + delta * 0.05, 0.0, 100.0)
	_kebutuhan_ui_cd -= delta
	if _kebutuhan_ui_cd <= 0.0:
		_kebutuhan_ui_cd = 0.5
		_update_bar_kebutuhan()

	# Ganti tanggal otomatis saat lewat tengah malam 00:00
	if waktu_menit >= 1440.0:
		waktu_menit -= 1440.0
		_maju_satu_hari_tanggal()
		sudah_auto_tidur_hari_ini = false

	# Reset flag auto tidur saat sudah pagi/siang
	if waktu_menit >= 300.0:
		sudah_auto_tidur_hari_ini = false

	# Cek batas maksimal begadang jam 04:00 pagi (240 menit) -> Auto Tidur di Tempat!
	if not sudah_auto_tidur_hari_ini and menit_sebelum < 240.0 and waktu_menit >= 240.0:
		sudah_auto_tidur_hari_ini = true
		_picu_auto_tidur()

	if lbl_jam != null:
		lbl_jam.text = _ikon_waktu() + get_teks_jam()
	_update_siklus_matahari()

	# Catat posisi berdiri terakhir Rudi (baik di dalam kamar maupun di luar rumah!)
	var p_now = get_node_or_null("Player") as Node3D
	var al_node = get_node_or_null("AreaLuar")
	var sedang_di_luar = (al_node != null and "di_luar_rumah" in al_node and al_node.di_luar_rumah)
	if p_now != null and ("sedang_tidur" in p_now) and not p_now.sedang_tidur:
		var r_now = p_now.get_node_or_null("rudi") as Node3D
		if sedang_di_luar:
			last_out_pos = p_now.global_position
			if r_now != null:
				last_out_rot_y = r_now.rotation.y
			last_di_luar = true
		else:
			last_safe_pos = p_now.global_position
			if r_now != null:
				last_safe_rot_y = r_now.rotation.y
			_ada_pos_aman = true
			last_di_luar = false

	# Auto-save berkala tiap 15 detik agar jam & progres selalu aman
	_auto_save_cd -= delta
	if _auto_save_cd <= 0.0:
		_auto_save_cd = 15.0
		simpan_game()

func _picu_auto_tidur():
	var kasur_node = get_node_or_null("kasur_modern")
	if kasur_node == null:
		kasur_node = get_node_or_null("kasur")
	if kasur_node != null and kasur_node.has_method("auto_tidur_di_tempat"):
		kasur_node.auto_tidur_di_tempat()

func get_jam() -> int:
	return int(waktu_menit / 60.0) % 24

func get_teks_jam() -> String:
	var total = int(waktu_menit) % 1440
	var j = total / 60
	var m = total % 60
	return "%02d:%02d" % [j, m]

func boleh_stream() -> bool:
	var j = get_jam()
	return j >= 19 or j < 2 # 19:00 (7 malam) s/d 02:00 (2 pagi)

func boleh_tidur() -> bool:
	var j = get_jam()
	return j >= 22 or j < 4 # 22:00 (10 malam) s/d 04:00 (4 pagi)

func get_teks_tanggal() -> String:
	return NAMA_HARI[hari_ke_minggu] + ", " + str(tanggal) + " " + NAMA_BULAN_SINGKAT[bulan] + " " + str(tahun)

func _update_tampilan():
	if lbl_hari == null:
		return
	lbl_hari.text = get_teks_tanggal()
	if lbl_jam != null:
		lbl_jam.text = _ikon_waktu() + get_teks_jam()
	_update_siklus_matahari()
	lbl_uang.text = "Rp " + _format_angka(uang)
	lbl_subs.text = _format_angka(subscribers)
	bar_energi.value = energi
	lbl_energi_val.text = str(energi) + "%"

	if energi > 50:
		fill_energi.bg_color = Color(0.22, 0.90, 0.60, 1.0)
	elif energi > 25:
		fill_energi.bg_color = Color(0.98, 0.76, 0.24, 1.0)
	else:
		fill_energi.bg_color = Color(0.96, 0.30, 0.36, 1.0)
	_update_bar_kebutuhan()

func _update_bar_kebutuhan():
	if bar_lapar != null:
		bar_lapar.value = lapar
		bar_lapar.tooltip_text = "Kenyang: " + str(int(round(lapar))) + "%"
		if fill_lapar != null:
			fill_lapar.bg_color = Color(0.96, 0.28, 0.32, 1.0) if lapar < 25.0 else Color(1.0, 0.62, 0.22, 1.0)
	if bar_haus != null:
		bar_haus.value = haus
		bar_haus.tooltip_text = "Segar: " + str(int(round(haus))) + "%"
		if fill_haus != null:
			fill_haus.bg_color = Color(0.96, 0.28, 0.32, 1.0) if haus < 25.0 else Color(0.24, 0.78, 1.0, 1.0)
	if bar_mood != null:
		bar_mood.value = mood
		bar_mood.tooltip_text = "Mood: " + str(int(round(mood))) + "%"
		if fill_mood != null:
			fill_mood.bg_color = Color(0.96, 0.28, 0.32, 1.0) if mood < 25.0 else (Color(0.95, 0.42, 0.78, 1.0) if mood < 70.0 else Color(0.32, 0.92, 0.60, 1.0))
		if lbl_mood_ico != null:
			lbl_mood_ico.text = "😄" if mood >= 70.0 else ("🙂" if mood >= 40.0 else ("😐" if mood >= 20.0 else "😣"))

func tambah_lapar(jumlah: float):
	lapar = clamp(lapar + jumlah, 0.0, 100.0)
	_update_bar_kebutuhan()

func tambah_haus(jumlah: float):
	haus = clamp(haus + jumlah, 0.0, 100.0)
	if abs(jumlah) >= 1.0:
		_update_bar_kebutuhan()

func tambah_mood(jumlah: float):
	mood = clamp(mood + jumlah, 0.0, 100.0)
	_update_bar_kebutuhan()

func _munculkan_popup(teks: String, warna: Color, target_card: Control):
	if target_card == null:
		return
	var pop = Label.new()
	pop.text = teks
	pop.add_theme_font_size_override("font_size", 16)
	pop.add_theme_color_override("font_color", warna)
	pop.position = target_card.global_position + Vector2(12, target_card.size.y + 6)
	hud_layer.add_child(pop)
	var tw = create_tween().set_parallel(true)
	tw.tween_property(pop, "position:y", pop.position.y + 24, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(pop, "modulate:a", 0.0, 1.1)
	tw.finished.connect(pop.queue_free)

# --- Fungsi yang dipanggil script lain (PC, Kasur, Toko, HP) ---
func tambah_uang(jumlah: int, keterangan: String = ""):
	uang += jumlah
	var prefix = "+Rp " if jumlah >= 0 else "-Rp "
	var nom = prefix + _format_angka(abs(jumlah))
	var ket = keterangan if keterangan != "" else ("Pendapatan Stream" if jumlah >= 0 else "Belanja Gear")
	riwayat_transaksi.append({"ket": ket, "nominal": nom, "jam": get_teks_jam()})
	if riwayat_transaksi.size() > 25:
		riwayat_transaksi = riwayat_transaksi.slice(riwayat_transaksi.size() - 25)
	_update_tampilan()
	var warna = Color(0.35, 1.0, 0.62) if jumlah >= 0 else Color(1.0, 0.4, 0.4)
	_munculkan_popup(nom, warna, card_uang)
	simpan_game()

func tambah_energi(jumlah: int):
	energi = clamp(energi + jumlah, 0, max_energi)
	_update_tampilan()
	simpan_game()

func tambah_subs(jumlah: int):
	subscribers += jumlah
	_update_tampilan()
	_munculkan_popup("+" + _format_angka(jumlah) + " Subs", Color(1.0, 0.45, 0.72), card_subs)
	simpan_game()

func pakai_energi(jumlah: int) -> bool:
	if energi < jumlah:
		return false
	energi = max(0, energi - jumlah)
	_update_tampilan()
	simpan_game()
	return true

func isi_penuh_energi():
	energi = max_energi
	_update_tampilan()

func _maju_satu_hari_tanggal():
	hari += 1
	hari_ke_minggu = (hari_ke_minggu + 1) % 7
	tanggal += 1
	var max_tgl = HARI_PER_BULAN[bulan]
	if bulan == 2 and (tahun % 4 == 0):
		max_tgl = 29
	if tanggal > max_tgl:
		tanggal = 1
		bulan += 1
		if bulan > 12:
			bulan = 1
			tahun += 1
	_update_tampilan()

func proses_tidur_dan_bangun() -> Dictionary:
	# Bulatkan jam tidur ke jam terdekat lalu tambah 7 jam!
	var jam_bulat = int(round(waktu_menit / 60.0)) % 24
	var tidur_sebelum_tengah_malam = (waktu_menit >= 20.0 * 60.0)
	if tidur_sebelum_tengah_malam:
		_maju_satu_hari_tanggal()
	var jam_bangun = (jam_bulat + 7) % 24
	waktu_menit = float(jam_bangun) * 60.0
	sudah_auto_tidur_hari_ini = true
	energi = max_energi
	_update_tampilan()
	simpan_game()
	return {
		"jam_bangun": jam_bangun,
		"teks_bangun": "%02d:00" % jam_bangun,
		"kesiangan": jam_bangun > 7
	}

func lanjut_hari():
	proses_tidur_dan_bangun()

# ==========================================================
# SISTEM AUTO SAVE & LOAD (user://save_rudi.json)
# ==========================================================
func _get_slot_path(slot: int) -> String:
	return "user://save_rudi_slot" + str(slot) + ".json"

func baca_ringkasan_slot(slot: int) -> Dictionary:
	var p = _get_slot_path(slot)
	if not FileAccess.file_exists(p) and slot == 1 and FileAccess.file_exists(SAVE_PATH):
		p = SAVE_PATH
	if not FileAccess.file_exists(p):
		return {"ada": false, "teks": "Kosong", "detail": "Slot masih kosong"}
	var f = FileAccess.open(p, FileAccess.READ)
	if f == null:
		return {"ada": false, "teks": "Kosong", "detail": "Slot masih kosong"}
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY:
		return {"ada": false, "teks": "Kosong", "detail": "Slot masih kosong"}
	var h_i = int(d.get("hari", 1))
	var u_i = int(d.get("uang", 50000))
	var s_i = int(d.get("subscribers", 0))
	var wm = int(float(d.get("waktu_menit", 1130.0))) % 1440
	var jam_s = "%02d:%02d" % [wm / 60, wm % 60]
	return {
		"ada": true,
		"teks": "Hari " + str(h_i) + " • Rp " + _format_angka(u_i) + " • " + str(s_i) + " Subs",
		"detail": "Hari " + str(h_i) + "  •  Jam " + jam_s + "  •  Saldo: Rp " + _format_angka(u_i) + "  •  Subs: " + str(s_i)
	}

func muat_slot(slot: int):
	slot_aktif = slot
	muat_game()
	_update_tampilan()
	_update_siklus_matahari()

func hapus_slot(slot: int):
	var p = _get_slot_path(slot)
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)
	if slot == 1 and FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func mulai_permainan_baru():
	hapus_slot(slot_aktif)
	uang = 50000
	subscribers = 0
	energi = max_energi
	hari = 1
	tanggal = 1
	bulan = 1
	tahun = 2027
	hari_ke_minggu = 5
	waktu_menit = 18.0 * 60.0 + 50.0
	riwayat_transaksi = []
	var pc = get_node_or_null("pc_setup")
	if pc != null and "lv_mic" in pc:
		pc.lv_mic = 1; pc.lv_cam = 1; pc.lv_net = 1
		pc.total_stream = 0; pc.total_penghasilan = 0
		if pc.has_method("_update_tombol_upgrade"): pc._update_tombol_upgrade()
	var al_res = get_node_or_null("AreaLuar")
	if al_res != null and al_res.has_method("paksa_tutup"):
		al_res.paksa_tutup()
	last_di_luar = false
	var p_reset = get_node_or_null("Player") as Node3D
	if p_reset != null and _ada_pos_aman:
		p_reset.global_position = spawn_awal_pos
		last_safe_pos = spawn_awal_pos
		last_safe_rot_y = 0.0
		var r_res = p_reset.get_node_or_null("rudi") as Node3D
		if r_res != null:
			r_res.rotation.y = 0.0
	_update_tampilan()
	_update_siklus_matahari()
	simpan_game()

func get_poin_keakraban(npc_id: String) -> int:
	return clamp(int(keakraban_npc.get(npc_id, 0)), 0, 100)

func get_level_keakraban(npc_id: String) -> int:
	var p = get_poin_keakraban(npc_id)
	if p >= 70:
		return 3 # Bestie
	elif p >= 30:
		return 2 # Akrab
	return 1 # Kenalan

func get_label_keakraban(npc_id: String) -> String:
	var p = get_poin_keakraban(npc_id)
	var lv = get_level_keakraban(npc_id)
	if lv == 3:
		return "❤️ Bestie (" + str(p) + "/100)"
	elif lv == 2:
		return "💛 Akrab (" + str(p) + "/100)"
	return "🤍 Kenalan (" + str(p) + "/100)"

func tambah_keakraban(npc_id: String, jumlah: int) -> bool:
	var lv_lama = get_level_keakraban(npc_id)
	var p_baru = clamp(get_poin_keakraban(npc_id) + jumlah, 0, 100)
	keakraban_npc[npc_id] = p_baru
	var lv_baru = get_level_keakraban(npc_id)
	simpan_game()
	return lv_baru > lv_lama

func tambah_vlog(data_vlog: Dictionary):
	daftar_vlog.append(data_vlog)
	simpan_game()

func simpan_game():
	var pc = get_node_or_null("pc_setup")
	var lemari = get_node_or_null("lemari_led")
	var saklar = get_node_or_null("saklar_lampu")

	var data = {
		"uang": uang,
		"subscribers": subscribers,
		"energi": energi,
		"lapar": lapar,
		"haus": haus,
		"mood": mood,
		"hari": hari,
		"tanggal": tanggal,
		"bulan": bulan,
		"tahun": tahun,
		"hari_ke_minggu": hari_ke_minggu,
		"waktu_menit": waktu_menit,
		"riwayat_transaksi": riwayat_transaksi,
		"lv_mic": pc.lv_mic if (pc != null and "lv_mic" in pc) else 1,
		"lv_cam": pc.lv_cam if (pc != null and "lv_cam" in pc) else 1,
		"lv_net": pc.lv_net if (pc != null and "lv_net" in pc) else 1,
		"total_stream": pc.total_stream if (pc != null and "total_stream" in pc) else 0,
		"total_penghasilan": pc.total_penghasilan if (pc != null and "total_penghasilan" in pc) else 0,
		"skin_aktif": lemari.skin_aktif if (lemari != null and "skin_aktif" in lemari) else "res://assets/characters/rudi.glb",
		"pakai_kacamata": lemari.pakai_kacamata if (lemari != null and "pakai_kacamata" in lemari) else true,
		"lampu_nyala": saklar.lampu_nyala if (saklar != null and "lampu_nyala" in saklar) else true,
		"wallpaper_idx": hp_rudi.wallpaper_idx if (hp_rudi != null and "wallpaper_idx" in hp_rudi) else 0,
		"hari_terakhir_reset": hp_rudi.hari_terakhir_reset if (hp_rudi != null and "hari_terakhir_reset" in hp_rudi) else 1,
		"sisa_tiktak": hp_rudi.sisa_tiktak if (hp_rudi != null and "sisa_tiktak" in hp_rudi) else 2,
		"sisa_instaklik": hp_rudi.sisa_instaklik if (hp_rudi != null and "sisa_instaklik" in hp_rudi) else 2,
		"sudah_klaim_sponsor": hp_rudi.sudah_klaim_sponsor if (hp_rudi != null and "sudah_klaim_sponsor" in hp_rudi) else false,
		"isi_tas": tas_rudi.isi_tas if (tas_rudi != null and "isi_tas" in tas_rudi) else {},
		"keakraban_npc": keakraban_npc,
		"daftar_vlog": daftar_vlog,
		"total_vlog_upload": total_vlog_upload,
		"has_pos": _ada_pos_aman,
		"pos_x": last_safe_pos.x,
		"pos_y": last_safe_pos.y,
		"pos_z": last_safe_pos.z,
		"rot_y": last_safe_rot_y,
		"di_luar_rumah": last_di_luar,
		"out_x": last_out_pos.x,
		"out_y": last_out_pos.y,
		"out_z": last_out_pos.z,
		"out_rot_y": last_out_rot_y
	}

	var f = FileAccess.open(_get_slot_path(slot_aktif), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()

func muat_game():
	var p = _get_slot_path(slot_aktif)
	if not FileAccess.file_exists(p) and slot_aktif == 1 and FileAccess.file_exists(SAVE_PATH):
		p = SAVE_PATH
	if not FileAccess.file_exists(p):
		return
	var f = FileAccess.open(p, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	uang = int(parsed.get("uang", uang))
	subscribers = int(parsed.get("subscribers", subscribers))
	energi = clamp(int(parsed.get("energi", energi)), 0, max_energi)
	lapar = clamp(float(parsed.get("lapar", 90.0)), 0.0, 100.0)
	haus = clamp(float(parsed.get("haus", 90.0)), 0.0, 100.0)
	mood = clamp(float(parsed.get("mood", 85.0)), 0.0, 100.0)
	hari = int(parsed.get("hari", hari))
	tanggal = int(parsed.get("tanggal", tanggal))
	bulan = int(parsed.get("bulan", bulan))
	tahun = int(parsed.get("tahun", tahun))
	hari_ke_minggu = int(parsed.get("hari_ke_minggu", hari_ke_minggu))
	waktu_menit = float(parsed.get("waktu_menit", waktu_menit))
	if parsed.has("riwayat_transaksi") and typeof(parsed["riwayat_transaksi"]) == TYPE_ARRAY:
		riwayat_transaksi = parsed["riwayat_transaksi"]
	if parsed.has("keakraban_npc") and typeof(parsed["keakraban_npc"]) == TYPE_DICTIONARY:
		var kn: Dictionary = parsed["keakraban_npc"]
		for k_id in ["mas_ipit", "rt_joko", "bambang", "dinda", "nisa", "haji_rahman", "dedi"]:
			keakraban_npc[k_id] = int(kn.get(k_id, 0))
	if parsed.has("daftar_vlog") and typeof(parsed["daftar_vlog"]) == TYPE_ARRAY:
		daftar_vlog = parsed["daftar_vlog"]
	total_vlog_upload = int(parsed.get("total_vlog_upload", 0))

	var pc = get_node_or_null("pc_setup")
	if pc != null and "lv_mic" in pc:
		pc.lv_mic = int(parsed.get("lv_mic", 1))
		pc.lv_cam = int(parsed.get("lv_cam", 1))
		pc.lv_net = int(parsed.get("lv_net", 1))
		pc.total_stream = int(parsed.get("total_stream", 0))
		pc.total_penghasilan = int(parsed.get("total_penghasilan", 0))
		if pc.has_method("_update_tombol_upgrade"):
			pc._update_tombol_upgrade()

	var lemari = get_node_or_null("lemari_led")
	if lemari != null:
		var kcm = bool(parsed.get("pakai_kacamata", true))
		if "pakai_kacamata" in lemari:
			lemari.pakai_kacamata = kcm
		var sk = str(parsed.get("skin_aktif", "res://assets/characters/rudi.glb"))
		if sk != "" and lemari.has_method("_ganti_skin") and sk != lemari.skin_aktif:
			lemari._ganti_skin(sk)
		elif lemari.has_method("_terapkan_kacamata"):
			lemari._terapkan_kacamata()

	var saklar = get_node_or_null("saklar_lampu")
	if saklar != null and "lampu_nyala" in saklar:
		var ingin_nyala = bool(parsed.get("lampu_nyala", true))
		if saklar.lampu_nyala != ingin_nyala and saklar.has_method("toggle_lampu"):
			saklar.toggle_lampu()

	if hp_rudi != null and "wallpaper_idx" in hp_rudi:
		hp_rudi.wallpaper_idx = int(parsed.get("wallpaper_idx", 0)) % hp_rudi.WALLPAPERS.size()
		if hp_rudi.wp_rect != null:
			hp_rudi.wp_rect.texture = load(hp_rudi.WALLPAPERS[hp_rudi.wallpaper_idx][1])
		hp_rudi.hari_terakhir_reset = int(parsed.get("hari_terakhir_reset", hari))
		hp_rudi.sisa_tiktak = int(parsed.get("sisa_tiktak", 2))
		hp_rudi.sisa_instaklik = int(parsed.get("sisa_instaklik", 2))
		hp_rudi.sudah_klaim_sponsor = bool(parsed.get("sudah_klaim_sponsor", false))

	if tas_rudi != null and parsed.has("isi_tas") and typeof(parsed["isi_tas"]) == TYPE_DICTIONARY:
		tas_rudi.isi_tas = parsed["isi_tas"].duplicate()
		if tas_rudi.has_method("_update_badge"):
			tas_rudi._update_badge()

	var al_load = get_node_or_null("AreaLuar")
	last_di_luar = bool(parsed.get("di_luar_rumah", false))
	if bool(parsed.get("has_pos", false)):
		last_safe_pos = Vector3(float(parsed.get("pos_x", spawn_awal_pos.x)), float(parsed.get("pos_y", spawn_awal_pos.y)), float(parsed.get("pos_z", spawn_awal_pos.z)))
		last_safe_rot_y = float(parsed.get("rot_y", 0.0))

	if last_di_luar and al_load != null and al_load.has_method("masuk_mode_luar_instan"):
		last_out_pos = Vector3(float(parsed.get("out_x", 37.35)), float(parsed.get("out_y", 1.12)), float(parsed.get("out_z", -0.80)))
		last_out_rot_y = float(parsed.get("out_rot_y", 0.0))
		al_load.masuk_mode_luar_instan(last_out_pos, last_out_rot_y, last_safe_pos)
	else:
		if al_load != null and al_load.has_method("paksa_tutup"):
			al_load.paksa_tutup()
		if bool(parsed.get("has_pos", false)):
			var p_load = get_node_or_null("Player") as Node3D
			if p_load != null:
				p_load.global_position = last_safe_pos
				var r_load = p_load.get_node_or_null("rudi") as Node3D
				if r_load != null:
					r_load.rotation.y = last_safe_rot_y

func reset_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	get_tree().reload_current_scene()
