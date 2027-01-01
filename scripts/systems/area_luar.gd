extends Node3D

# ==========================================================
# AREA LUAR RUMAH - Jalanan Komplek, Warkop Mbak Yanti & RudiTech Store
# Terhubung otomatis dengan keset_pintu di kamar Rudi!
# ==========================================================

const OFFSET_LUAR = Vector3(48.0, 0.0, 0.0)
const JARAK_PINTU = 1.0
const JARAK_TOKO = 2.4

var di_luar_rumah = false
var sedang_transisi = false
var menu_toko_terbuka = false
var _waktu_sebelum_toko: bool = true
var pos_dalam_terakhir: Vector3

var root_node: Node
var player: CharacterBody3D
var keset_dalam: Node3D
var cam_utama: Camera3D
var cam_luar: Camera3D
var komplek_luar: Node3D
var _status_lampu_jalan: int = -1
var _lampu_terdekat_aktif: Light3D = null

# Titik Interaksi di Luar Rumah
var pos_pintu_luar: Vector3
var pos_warkop: Vector3
var pos_techshop: Vector3
var pos_bakso: Vector3
var ada_bakso: bool = false
var mas_ipit: Node3D
var anim_ipit: AnimationPlayer
var pos_ipit_nyender: Vector3 = Vector3(8.45, 0.12, -0.45)
var sedang_masak_bakso: bool = false
var rudi_dekat_ipit: bool = false
var bubble_ipit: PanelContainer
var lbl_bubble_ipit: Label
var bar_masak_ipit: ProgressBar

# NPC Pak RT Joko (Patroli komplek, menyapa di jarak 1.5m, interaksi dialog & beri makanan!)
var rt_joko: Node3D
var anim_joko: AnimationPlayer
var joko_anim_idle: String = ""
var joko_anim_aktif: String = ""
var joko_patrol_arah: int = 1 # 1 = ke kanan (+X), -1 = ke kiri (-X)
var joko_state: String = "patroli" # "patroli", "hilang", "beli_bakso"
var joko_timer_muncul: float = 0.0
var joko_mau_bakso: bool = false
var joko_jumlah_beli_bakso: int = 0
var joko_maks_beli_bakso: int = 2
var joko_berhenti: bool = false
var joko_mode_ngobrol: bool = false
var ipit_mode_ngobrol: bool = false
var rudi_dekat_joko: bool = false
var bubble_joko: PanelContainer
var lbl_bubble_joko: Label
var bubble_rudi: PanelContainer
var lbl_bubble_rudi: Label
var box_pilihan_rudi: VBoxContainer
var sedang_ngobrol_joko: bool = false
var sedang_rekam_vlog: bool = false
var minigame_vlog_aktif: bool = false
var mg_jenis: String = ""
var mg_ronde: int = 1
var mg_skor: int = 0
var mg_benar: int = 0
var mg_timer: float = 12.0
var mg_kunci_input: bool = false
var mg_daftar_soal: Array = []
var mg_kata_target: Array = []
var mg_kata_pilihan: Array = []
var mg_kata_terpakai: Array = []
var vlog_hari_sudah: Dictionary = {} # {"mas_ipit": hari, "rt_joko": hari}

var panel_rec_vlog: PanelContainer
var lbl_rec_vlog: Label
var lbl_mg_stat: Label
var bar_mg_waktu: ProgressBar
var lbl_mg_jawaban: Label
var grid_mg_kata: HFlowContainer
var lbl_mg_feedback: Label
var btn_mg_hapus: Button
var panel_toast: PanelContainer
var lbl_toast: Label
var mode_makanan_rudi: bool = false

const SOAL_VLOG_BAKSO = [
	["Halo", "guys", "kita", "review", "bakso"],
	["Kuah", "kaldu", "sapi", "gurih", "banget"],
	["Bakso", "urat", "Mas", "Ipit", "juara"],
	["Pentolnya", "kenyal", "dan", "dagingnya", "berasa"],
	["Sambal", "pedasnya", "bikin", "keringat", "mengucur"],
	["Mie", "ayam", "bakso", "porsinya", "jumbo"],
	["Es", "teh", "manis", "segar", "sekali"],
	["Gerobak", "Mas", "Ipit", "selalu", "ramai"],
	["Harga", "murah", "rasa", "bintang", "lima"],
	["Jangan", "lupa", "mampir", "beli", "bakso"],
	["Bisa", "makan", "sini", "atau", "dibungkus"],
	["Wajib", "coba", "kalau", "lewat", "komplek"]
]

const SOAL_VLOG_RT = [
	["Halo", "guys", "ini", "Pak", "RT"],
	["Komplek", "kita", "selalu", "aman", "nyaman"],
	["Pak", "Joko", "rajin", "keliling", "komplek"],
	["Lampu", "teras", "menyala", "setiap", "malam"],
	["Warga", "RT", "empat", "sangat", "ramah"],
	["Terima", "kasih", "dukungannya", "Pak", "RT"],
	["Jangan", "lupa", "jaga", "kebersihan", "lingkungan"],
	["Ronda", "malam", "bikin", "warga", "tenang"],
	["Pak", "RT", "suka", "bakso", "urat"],
	["Semoga", "channel", "Rudi", "makin", "ramai"],
	["Salam", "hangat", "dari", "warga", "komplek"],
	["Sampai", "jumpa", "di", "vlog", "berikutnya"]
]
var _idx_dialog_joko: Dictionary = {
	"dekat": -1, "sapa": -1, "makan": -1, "tanya": -1,
	"r_sapa": -1, "r_tanya": -1, "r_makan": -1,
	"i_ngobrol": -1, "i_tanya": -1, "i_kasih": -1, "i_bingung": -1,
	"ri_ngobrol": -1, "ri_tanya": -1, "ri_kasih": -1
}

const PRODUK_IPIT = ["bakso_biasa", "bakso_urat", "mie_ayam_bakso", "es_teh_ipit"]

const DIALOG_RUDI_IPIT_NGOBROL = [
	"Mas Ipit, rame nggak jualan hari ini?",
	"Sore Mas Ipit! Aromanya wangi banget dari tadi!",
	"Mas Ipit nggak capek berdiri depan gerobak terus?",
	"Mantap nih Mas Ipit, kuah baksonya bikin laper terus!",
	"Halo Mas Ipit! Semangat terus jualannya ya!"
]

const DIALOG_IPIT_NGOBROL = [
	"Alhamdulillah lumayan rame mas! Tadi Pak RT aja sempat mampir nyari bakso urat.",
	"Hehe wajib wangi dong mas, kaldu tulang sapi asli nih! Makanya mas Rudi mampir terus.",
	"Nggak capek kok mas, kan sambil nyender santai depan gerobak, hawa komplek juga adem!",
	"Siap mas Rudi! Kalau lagi live terus laper, tinggal keluar kamar beli bungkus aja!",
	"Makasih mas Rudi! Sukses juga ya streaming-nya, kadang saya ikut nonton pas lagi sepi!"
]

const DIALOG_RUDI_IPIT_TANYA = [
	"Mas Ipit, rahasia kuah baksonya kok gurih banget sih?",
	"Mas, biasanya paling laris menu yang mana di sini?",
	"Mas Ipit jualan di komplek ini sampai jam berapa?",
	"Mas, boleh nggak kalau beli bakso dibungkus buat stok di kamar?",
	"Mas Ipit udah lama jualan bakso di komplek ini?"
]

const DIALOG_IPIT_TANYA = [
	"Rahasianya direbus pelan pakai tulang sumsum sama bawang putih goreng mas, dijamin nendang!",
	"Paling laris Bakso Urat Jumbo sama Mie Ayam Bakso Komplit mas, bikin kenyang sampai malam!",
	"Saya mangkal terus di sini mas, asal lampu teras nyala saya siap layanin mas Rudi!",
	"Boleh banget mas! Tinggal pilih 'Dibungkus', langsung masuk ke Tas Backpack bisa dimakan kapan aja!",
	"Udah 3 tahunan mas! Warga sini ramah-ramah, apalagi Pak RT Joko sering keliling komplek."
]

const DIALOG_IPIT_KASIH_SENANG = [
	"Wah mantap banget mas Rudi ngasih %s! Bosen juga tiap hari makan bakso sendiri, makasih ya! (+2 Subs!)",
	"Wih rezeki nih dapet %s dari Mas Rudi! Ntar pelanggan bakso saya suruh subscribe channel mas deh! (+2 Subs!)",
	"Makasih banyak %s-nya mas! Pas banget lagi pengen ngemil selain bakso, hehe! (+2 Subs!)",
	"Asik dapet %s gratis dari streamer komplek! Makasih mas Rudi, lancar terus live-nya! (+2 Subs!)"
]

const DIALOG_IPIT_KASIH_BINGUNG = [
	"Lho?! %s ini kan buatan saya sendiri mas?! Kok dikasih balik ke saya sih? 😅",
	"Hah?! Ini kan %s dari gerobak saya sendiri mas Rudi... kenapa dibalikin? 🤔",
	"Waduh bingung saya mas, %s ini kan saya yang racik barusan! Buat mas Rudi aja deh! 😂",
	"Bentar-bentar... ini kan %s jualan saya sendiri?! Mas Rudi nge-prank buat konten ya? 😅"
]

var mobil_lewat: Node3D
var lampu_jalan_list: Array[Light3D] = []
var bohlam_jalan_list: Array[MeshInstance3D] = []

const DIALOG_IPIT = [
	"Bakso mas! Kuah kaldu sapi anget nih~ 🍜",
	"Monggo mas Rudi, mampir bakso uratnya!",
	"Laper habis live ya mas? Sini ngebakso dulu!",
	"Bakso Solo Mas Ipit, pedes mantap mas!"
]

const DIALOG_RUDI_SAPA = [
	"Halo Pak RT! Sehat selalu ya Pak!",
	"Permisi Pak RT, lagi keliling komplek ya?",
	"Halo Pak Joko! Gimana kabarnya hari ini, Pak?",
	"Sore Pak RT! Lagi santai ya habis ronda?",
	"Wah Pak RT rapi banget hari ini, sehat terus Pak!",
	"Halo Pak RT! Semangat terus ngurus RT 04 ya Pak!"
]

const DIALOG_RUDI_TANYA = [
	"Pak RT, suasana komplek hari ini aman kan?",
	"Pak, ada info menarik di komplek nggak hari ini?",
	"Pak RT, minta tips dong biar channel live makin rame!",
	"Pak Joko, kalau cari makan enak deket sini di mana ya?",
	"Pak RT, minggu ini ada jadwal ronda atau kerja bakti nggak?",
	"Pak, kira-kira warga komplek suka nonton live streaming nggak ya?"
]

const DIALOG_RUDI_MAKANAN = [
	"Pak RT, ini ada %s buat Bapak!",
	"Pak Joko, cobain %s ini dong, masih enak banget!",
	"Buat Pak RT nih, ada %s biar makin semangat keliling!",
	"Pak RT, terima ya ini %s dari saya!",
	"Mampir bawa %s buat Pak RT tercinta nih!",
	"Pak Joko, istirahat dulu sambil nikmatin %s ini ya!"
]

const DIALOG_JOKO_DEKAT = [
	"Eh Mas Rudi! Mau ke mana nih, kok rapi banget?",
	"Halo Mas Rudi! Baru keluar kamar ya, lagi istirahat live?",
	"Wah, streamer kebanggaan RT 04 lewat nih!",
	"Sore Mas Rudi! Gimana kabarnya hari ini?",
	"Eh Nak Rudi, mampir sebentar yuk ngobrol sama Pak RT!",
	"Halo Rudi! Jangan lupa jaga kesehatan, jangan begadang terus ya!"
]

const DIALOG_JOKO_SAPA = [
	"Alhamdulillah sehat, Mas Rudi! Kemarin anak saya ikut nonton live kamu lho, katanya seru!",
	"Wah makasih sudah nyapa, Rud! Warga komplek senang punya anak muda kreatif kayak kamu.",
	"Halo juga Mas Rudi! Kalau butuh bantuan apa-apa di komplek, langsung bilang Pak RT aja ya.",
	"Siap Mas Rudi! Semangat terus nge-kontennya, semoga makin banyak subscriber-nya!",
	"Eh iya Rudi, tadi ibu-ibu komplek nanyain kapan kamu live lagi katanya mau ikutan komen!",
	"Sehat selalu ya Mas Rudi! Kalau capek di kamar, sering-sering jalan sore keluar kayak gini."
]

const DIALOG_JOKO_MAKANAN = [
	"Wah, repot-repot banget ngasih %s! Makasih banyak ya Mas Rudi, nanti channel kamu Bapak share di grup WA RT!",
	"Waduh mantap nih %s! Pas banget Bapak lagi laper habis keliling komplek. Makasih banyak ya Rud!",
	"Alhamdulillah rezeki Pak RT dapat %s dari Mas Rudi! Doa Bapak semoga live kamu makin rame terus!",
	"MasyaAllah baik banget kamu, Rud! %s ini favorit Bapak banget. Nanti Bapak suruh warga subscribe channel kamu!",
	"Wah terima kasih banyak %s-nya, Mas Rudi! Sukses terus jadi streamer ya, warga RT 04 dukung penuh!",
	"Aduh jadi nggak enak nih dikasih %s segala! Enak banget pasti, makasih ya Mas Rudi!"
]

const DIALOG_JOKO_TANYA = [
	"Komplek kita aman terus kok, Rud. Tiap malam lampu teras warga nyala semua jam 17:30 biar terang.",
	"Kalau cari makan murah dan enak, bakso Mas Ipit di pojok itu juara! Bisa dibungkus buat stok di kamar juga.",
	"Tips dari Bapak: kalau mau subscriber cepat naik, rajin live sesuai jadwal kalender dan jangan lupa jaga stamina!",
	"Soal ronda minggu ini giliran blok depan, Rud. Kamu fokus aja dulu kembangin channel streaming-mu!",
	"WiFi komplek kadang rame pas malam, makanya kalau ada uang lebih upgrade internet di PC kamu biar penonton makin banyak.",
	"Kabar warga sehat semua, Rud! Cuma Pak Slamet kemarin kaget dengar kamu teriak-teriak pas lagi main game, haha!"
]

# UI Prompt, Transisi & Menu Toko Luar
var ui_layer: CanvasLayer
var ui_prompt: PanelContainer
var lbl_prompt: Label
var fade_rect: ColorRect
var lbl_fade: Label
var win_toko: PanelContainer
var lbl_toko_title: Label
var lbl_toko_saldo: Label
var lbl_toko_status: Label
var box_toko_item: VBoxContainer
var aksi_prompt_aktif: String = ""
var sfx: AudioStreamPlayer

const MENU_BAKSO = [
	["Bakso Biasa Kuah Gurih", 12000, 32, "Pentol halus + mie + tahu (+32 Stamina)", "bakso_biasa", "res://assets/ui/menu_bakso/bakso_biasa.jpg"],
	["Bakso Urat Jumbo", 18000, 50, "Urat mantap sambal pedas (+50 Stamina)", "bakso_urat", "res://assets/ui/menu_bakso/bakso_urat.jpg"],
	["Mie Ayam Bakso Komplit", 20000, 60, "Porsi kenyang siap live (+60 Stamina)", "mie_ayam_bakso", "res://assets/ui/menu_bakso/mie_ayam_bakso.jpg"],
	["Es Teh Manis Segar", 5000, 15, "Segar diminum sore-sore (+15 Stamina)", "es_teh_ipit", "res://assets/ui/menu_bakso/es_teh_manis.jpg"]
]

const MENU_WARKOP = [
	["Kopi Tubruk Hangat", 8000, 20, "Lebih hemat dari GoMakan! (+20 Stamina)", "kopi_susu"],
	["Mie Rebus + Telor", 11000, 28, "Masakan hangat Mbak Yanti (+28 Stamina)", "mie_instan"],
	["Nasi Goreng Spesial", 17000, 42, "Porsi jumbo bikin kenyang (+42 Stamina)", "nasi_goreng"],
	["Energy Drink RGB", 22000, 58, "Diskon beli langsung di warung! (+58 Stamina)", "energy_rgb"]
]

func _ready():
	root_node = get_parent()
	if root_node != null:
		player = root_node.get_node_or_null("Player") as CharacterBody3D
		keset_dalam = root_node.get_node_or_null("keset_pintu") as Node3D
		cam_utama = root_node.get_node_or_null("Camera3D") as Camera3D

	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -5.0
	add_child(sfx)

	_buat_kamera_luar()
	_buat_ui()
	_set_visibilitas_area(false)

func _pastikan_dunia_luar():
	if komplek_luar == null:
		_bangun_dunia_luar()

func prewarm_komplek():
	_pastikan_dunia_luar()
	if komplek_luar == null or cam_luar == null:
		return
	var was_luar = di_luar_rumah
	var cam_prev = get_viewport().get_camera_3d()
	komplek_luar.visible = true
	cam_luar.global_position = OFFSET_LUAR + Vector3(7.2, 10.2, 11.4)
	cam_luar.current = true
	await get_tree().process_frame
	await get_tree().process_frame
	if not was_luar:
		_set_visibilitas_area(false)
		if cam_prev != null and is_instance_valid(cam_prev):
			cam_prev.current = true
		elif cam_utama != null:
			cam_utama.current = true

func _sfx(path: String):
	var st = load(path)
	if st != null:
		sfx.stream = st
		sfx.play()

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

func _buat_kotak(parent_n: Node3D, pos: Vector3, sz: Vector3, col: Color, rough: float = 0.85, emi: Color = Color(0, 0, 0), emi_en: float = 0.0, kolisi: bool = false) -> CSGBox3D:
	var b = CSGBox3D.new()
	b.size = sz
	b.position = pos
	b.use_collision = kolisi
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if emi_en > 0.0:
		m.emission_enabled = true
		m.emission = emi
		m.emission_energy_multiplier = emi_en
	b.material = m
	parent_n.add_child(b)
	return b

func _buat_label_papan(parent_n: Node3D, pos: Vector3, teks: String, col: Color, fsize: int = 44):
	var l = Label3D.new()
	l.text = teks
	l.position = pos
	l.font_size = fsize
	l.outline_size = 8
	l.modulate = col
	parent_n.add_child(l)

func _bangun_dunia_luar():
	# Muat scene editable scenes/area_luar.tscn agar kamu bisa langsung edit di 3D Editor Godot!
	var world: Node3D
	var sc = load("res://scenes/area_luar.tscn") as PackedScene
	if sc != null:
		world = sc.instantiate() as Node3D
	else:
		world = Node3D.new()
	world.name = "KomplekLuar"
	world.position = OFFSET_LUAR
	add_child(world)
	komplek_luar = world

	# Ambil titik interaksi otomatis dari node di scenes/area_luar.tscn (bisa kamu geser bebas di editor!)
	var n_pintu = world.get_node_or_null("TitikPintuMasuk") as Node3D
	var n_warkop = world.get_node_or_null("TitikWarkop") as Node3D
	var n_tech = world.get_node_or_null("TitikTechShop") as Node3D
	var n_bakso = world.get_node_or_null("TitikBakso") as Node3D
	pos_pintu_luar = OFFSET_LUAR + (n_pintu.position if n_pintu != null else Vector3(-11.35, 0.12, -1.25))
	pos_warkop = OFFSET_LUAR + (n_warkop.position if n_warkop != null else Vector3(0.4, 0.12, -1.25))
	pos_techshop = OFFSET_LUAR + (n_tech.position if n_tech != null else Vector3(12.6, 0.12, -1.25))
	if n_bakso != null:
		pos_bakso = OFFSET_LUAR + n_bakso.position
		ada_bakso = true

	# Pasang animasi Mas Ipit: dukung Sprite3D 2.5D, animasi bawaan GLB, atau fallback FBX!
	var n_ipit = world.get_node_or_null("MasIpit")
	if n_ipit != null:
		mas_ipit = n_ipit as Node3D
		pos_ipit_nyender = mas_ipit.position
		_optimasi_mesh_karakter(mas_ipit)
		_pasang_blob_shadow(mas_ipit, 0.85)
		if not mas_ipit.has_method("play_sprite_anim"):
			var ap = n_ipit.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if ap == null:
				ap = AnimationPlayer.new()
				n_ipit.add_child(ap)
			anim_ipit = ap
			if anim_ipit.has_animation("Idle") and anim_ipit.has_animation("Walk"):
				for anm in ["Idle", "Walk", "Offer", "Wave", "Count"]:
					if anim_ipit.has_animation(anm):
						anim_ipit.get_animation(anm).loop_mode = Animation.LOOP_LINEAR
				# Tetap muat animasi nyender (sender.fbx) untuk pose standby Mas Ipit!
				_muat_anim_ipit("sender", "res://assets/animations/sender.fbx")
			else:
				_muat_anim_ipit("sender", "res://assets/animations/sender.fbx")
				_muat_anim_ipit("walk", "res://assets/animations/Walking.fbx")
				_muat_anim_ipit("masak", "res://assets/animations/Texting.fbx")
		_main_anim_ipit("sender", true)

	# Pasang animasi patroli pada Pak RT Joko (dukung Sprite3D 2.5D, animasi bawaan GLB, atau FBX!)
	var n_joko = world.get_node_or_null("RtJoko")
	if n_joko != null:
		rt_joko = n_joko as Node3D
		joko_maks_beli_bakso = randi_range(1, 2)
		_optimasi_mesh_karakter(rt_joko)
		_pasang_blob_shadow(rt_joko, 0.85)
		if not rt_joko.has_method("play_sprite_anim"):
			_terapkan_baju_rt_joko(rt_joko)
			var ap_j = n_joko.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if ap_j == null:
				ap_j = AnimationPlayer.new()
				n_joko.add_child(ap_j)
			anim_joko = ap_j
			if anim_joko.has_animation("Idle") and anim_joko.has_animation("Walk"):
				joko_anim_idle = "Idle"
				anim_joko.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
				anim_joko.get_animation("Walk").loop_mode = Animation.LOOP_LINEAR
			else:
				var idle_list = anim_joko.get_animation_list()
				if idle_list.size() > 0:
					joko_anim_idle = idle_list[0]
					var a_idle = anim_joko.get_animation(joko_anim_idle)
					if a_idle != null:
						a_idle.loop_mode = Animation.LOOP_LINEAR
				var lib_w = load("res://assets/animations/Walking.fbx")
				if lib_w is AnimationLibrary:
					if anim_joko.has_animation_library("walk"):
						anim_joko.remove_animation_library("walk")
					anim_joko.add_animation_library("walk", lib_w)
					var w_nm = _cari_anim_utama(lib_w)
					if w_nm != "":
						var a_w = lib_w.get_animation(w_nm)
						if a_w != null:
							a_w.loop_mode = Animation.LOOP_LINEAR
		_main_anim_joko("walk")
	mobil_lewat = world.get_node_or_null("MobilPutih") as Node3D

	# Cari semua lampu rumah (LampuRumah*) di scenes/area_luar.tscn biar otomatis menyala hangat saat malam!
	lampu_jalan_list.clear()
	bohlam_jalan_list.clear()
	for child in world.get_children():
		if child is Light3D and child.name.begins_with("LampuRumah"):
			child.light_energy = 0.0
			child.visible = false
			if child is OmniLight3D:
				child.omni_range = 10.5
			lampu_jalan_list.append(child)

func _optimasi_mesh_karakter(karakter: Node3D):
	# Hapus mesh tak terlihat/mikro (gigi 7k tris, lidah, bulu mata, haircap, jam, alat mungil) agar hemat draw call & skinning!
	const HAPUS_MESH = {
		"Teeth": true, "Tongue": true, "Lashes": true, "HairCap": true, "Under": true,
		"WatchBand": true, "WatchCase": true, "WatchFace": true,
		"Wrench0": true, "Driver0": true, "Tape0": true, "Tape1": true,
		"Pliers0": true, "Chisel0": true, "Prop_Money0": true, "Prop_Money1": true,
		"ApronTie": true, "ApronBow": true, "CuffLeft": true, "CuffRight": true
	}
	var semua = karakter.find_children("*", "MeshInstance3D", true, false)
	for m in semua:
		if HAPUS_MESH.has(m.name):
			m.queue_free()
		else:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _pasang_blob_shadow(parent_n: Node3D, ukuran: float = 0.85):
	if parent_n == null or parent_n.get_node_or_null("BlobShadow") != null:
		return
	var tex = load("res://assets/ui/blob_shadow.png") as Texture2D
	if tex == null:
		return
	var mat = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = tex
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(ukuran, ukuran)
	var mi = MeshInstance3D.new()
	mi.name = "BlobShadow"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0.0, 0.02, 0.0)
	parent_n.add_child(mi)

func _buat_kamera_luar():
	cam_luar = Camera3D.new()
	cam_luar.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam_luar.size = 11.5
	cam_luar.rotation_degrees = Vector3(-34.0, 32.0, 0.0)
	add_child(cam_luar)

func _st(bg: Color, border: Color, rad: int = 12, bw: int = 2, ph: int = 16, pv: int = 8) -> StyleBoxFlat:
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

func _buat_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 16
	add_child(ui_layer)

	# 1. Prompt Interaksi Bawah Tengah (bisa di-tap / klik!)
	ui_prompt = PanelContainer.new()
	ui_prompt.anchor_left = 0.5
	ui_prompt.anchor_right = 0.5
	ui_prompt.anchor_top = 1.0
	ui_prompt.anchor_bottom = 1.0
	ui_prompt.offset_left = -170
	ui_prompt.offset_right = 170
	ui_prompt.offset_top = -80
	ui_prompt.offset_bottom = -32
	ui_prompt.visible = false
	ui_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui_prompt.add_theme_stylebox_override("panel", _st(Color(0.08, 0.09, 0.14, 0.90), Color(1.0, 0.80, 0.28, 0.90)))
	ui_prompt.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_jalankan_aksi_aktif()
	)
	ui_layer.add_child(ui_prompt)

	lbl_prompt = Label.new()
	lbl_prompt.text = "[E] Keluar Rumah"
	lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_prompt.add_theme_font_size_override("font_size", 16)
	lbl_prompt.add_theme_color_override("font_color", Color(1, 1, 1))
	ui_prompt.add_child(lbl_prompt)

	# 2. Jendela Menu Warkop / RudiTech Store
	win_toko = PanelContainer.new()
	win_toko.anchor_left = 0.5
	win_toko.anchor_right = 0.5
	win_toko.anchor_top = 0.5
	win_toko.anchor_bottom = 0.5
	win_toko.offset_left = -260
	win_toko.offset_right = 260
	win_toko.offset_top = -225
	win_toko.offset_bottom = 225
	win_toko.visible = false
	var ws = _st(Color(0.07, 0.08, 0.13, 0.96), Color(0.32, 0.90, 0.62, 0.85), 16, 2, 18, 14)
	ws.shadow_color = Color(0, 0, 0, 0.65)
	ws.shadow_size = 24
	win_toko.add_theme_stylebox_override("panel", ws)
	ui_layer.add_child(win_toko)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	win_toko.add_child(v)

	var head = HBoxContainer.new()
	v.add_child(head)

	lbl_toko_title = Label.new()
	lbl_toko_title.text = "WARKOP MBAK YANTI"
	lbl_toko_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_toko_title.add_theme_font_size_override("font_size", 17)
	head.add_child(lbl_toko_title)

	lbl_toko_saldo = Label.new()
	lbl_toko_saldo.text = "Rp 50.000"
	lbl_toko_saldo.add_theme_font_size_override("font_size", 13)
	lbl_toko_saldo.add_theme_color_override("font_color", Color(0.45, 1.0, 0.68))
	head.add_child(lbl_toko_saldo)

	var btn_c = Button.new()
	btn_c.text = " ✕ "
	btn_c.add_theme_stylebox_override("normal", _st(Color(0.24, 0.12, 0.16, 0.9), Color(1, 0.35, 0.45, 0.5), 8, 1, 10, 4))
	btn_c.pressed.connect(_tutup_toko)
	head.add_child(btn_c)

	lbl_toko_status = Label.new()
	lbl_toko_status.text = ""
	lbl_toko_status.add_theme_font_size_override("font_size", 12)
	lbl_toko_status.add_theme_color_override("font_color", Color(0.75, 0.85, 0.98))
	v.add_child(lbl_toko_status)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(1, 1, 1, 0.12)
	v.add_child(sep)

	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	box_toko_item = VBoxContainer.new()
	box_toko_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box_toko_item.add_theme_constant_override("separation", 8)
	sc.add_child(box_toko_item)

	# 3. Speech Bubble & Loading Bar di atas kepala Mas Ipit
	bubble_ipit = PanelContainer.new()
	bubble_ipit.visible = false
	bubble_ipit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs = _st(Color(1.0, 0.98, 0.93, 0.96), Color(0.95, 0.58, 0.16, 0.95), 14, 2, 12, 7)
	bs.shadow_color = Color(0, 0, 0, 0.35)
	bs.shadow_size = 10
	bubble_ipit.add_theme_stylebox_override("panel", bs)
	ui_layer.add_child(bubble_ipit)

	var bv = VBoxContainer.new()
	bv.add_theme_constant_override("separation", 5)
	bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_ipit.add_child(bv)

	lbl_bubble_ipit = Label.new()
	lbl_bubble_ipit.text = "Bakso mas! Kuah kaldu sapi anget nih~ 🍜"
	lbl_bubble_ipit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_bubble_ipit.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_bubble_ipit.custom_minimum_size = Vector2(215, 0)
	lbl_bubble_ipit.add_theme_font_size_override("font_size", 13)
	lbl_bubble_ipit.add_theme_color_override("font_color", Color(0.16, 0.12, 0.08))
	lbl_bubble_ipit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bv.add_child(lbl_bubble_ipit)

	bar_masak_ipit = ProgressBar.new()
	bar_masak_ipit.visible = false
	bar_masak_ipit.min_value = 0.0
	bar_masak_ipit.max_value = 100.0
	bar_masak_ipit.value = 0.0
	bar_masak_ipit.show_percentage = false
	bar_masak_ipit.custom_minimum_size = Vector2(165, 11)
	bar_masak_ipit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_bar = StyleBoxFlat.new()
	bg_bar.bg_color = Color(0.20, 0.16, 0.12, 0.28)
	bg_bar.set_corner_radius_all(5)
	var fill_bar = StyleBoxFlat.new()
	fill_bar.bg_color = Color(0.98, 0.56, 0.12, 1.0)
	fill_bar.set_corner_radius_all(5)
	bar_masak_ipit.add_theme_stylebox_override("background", bg_bar)
	bar_masak_ipit.add_theme_stylebox_override("fill", fill_bar)
	bv.add_child(bar_masak_ipit)

	# 3b. Speech Bubble di atas kepala Pak RT Joko
	bubble_joko = PanelContainer.new()
	bubble_joko.visible = false
	bubble_joko.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bj = _st(Color(0.95, 0.97, 1.0, 0.96), Color(0.28, 0.56, 0.92, 0.95), 14, 2, 12, 7)
	bj.shadow_color = Color(0, 0, 0, 0.35)
	bj.shadow_size = 10
	bubble_joko.add_theme_stylebox_override("panel", bj)
	ui_layer.add_child(bubble_joko)

	lbl_bubble_joko = Label.new()
	lbl_bubble_joko.text = "Pak RT Joko: Halo Mas Rudi!"
	lbl_bubble_joko.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_bubble_joko.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_bubble_joko.custom_minimum_size = Vector2(210, 0)
	lbl_bubble_joko.add_theme_font_size_override("font_size", 13)
	lbl_bubble_joko.add_theme_color_override("font_color", Color(0.10, 0.14, 0.22))
	lbl_bubble_joko.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_joko.add_child(lbl_bubble_joko)

	# 3c. Bubble Pilihan & Ucapan melayang di atas kepala Rudi (bisa langsung di-tap / klik!)
	bubble_rudi = PanelContainer.new()
	bubble_rudi.visible = false
	var br = _st(Color(0.08, 0.11, 0.18, 0.94), Color(0.32, 0.90, 0.62, 0.92), 14, 2, 10, 8)
	br.shadow_color = Color(0, 0, 0, 0.45)
	br.shadow_size = 12
	bubble_rudi.add_theme_stylebox_override("panel", br)
	ui_layer.add_child(bubble_rudi)

	var rv = VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	bubble_rudi.add_child(rv)

	lbl_bubble_rudi = Label.new()
	lbl_bubble_rudi.visible = false
	lbl_bubble_rudi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_bubble_rudi.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_bubble_rudi.custom_minimum_size = Vector2(190, 0)
	lbl_bubble_rudi.add_theme_font_size_override("font_size", 13)
	lbl_bubble_rudi.add_theme_color_override("font_color", Color(0.95, 1.0, 0.97))
	lbl_bubble_rudi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rv.add_child(lbl_bubble_rudi)

	box_pilihan_rudi = VBoxContainer.new()
	box_pilihan_rudi.add_theme_constant_override("separation", 5)
	rv.add_child(box_pilihan_rudi)

	# 3d. Panel Minigame Susun Kalimat Vlog (10 Kalimat Acak!)
	panel_rec_vlog = PanelContainer.new()
	panel_rec_vlog.visible = false
	panel_rec_vlog.anchor_left = 0.5
	panel_rec_vlog.anchor_right = 0.5
	panel_rec_vlog.anchor_top = 0.5
	panel_rec_vlog.anchor_bottom = 0.5
	panel_rec_vlog.offset_left = -245
	panel_rec_vlog.offset_right = 245
	panel_rec_vlog.offset_top = -175
	panel_rec_vlog.offset_bottom = 175
	var mgs = _st(Color(0.08, 0.07, 0.13, 0.97), Color(1.0, 0.30, 0.44, 0.95), 16, 2, 18, 14)
	mgs.shadow_color = Color(0, 0, 0, 0.72)
	mgs.shadow_size = 24
	panel_rec_vlog.add_theme_stylebox_override("panel", mgs)
	ui_layer.add_child(panel_rec_vlog)

	var v_rec = VBoxContainer.new()
	v_rec.add_theme_constant_override("separation", 9)
	panel_rec_vlog.add_child(v_rec)

	lbl_rec_vlog = Label.new()
	lbl_rec_vlog.text = "🔴 REC VLOG  •  SUSUN KALIMAT (10 RONDE)"
	lbl_rec_vlog.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_rec_vlog.add_theme_font_size_override("font_size", 15)
	lbl_rec_vlog.add_theme_color_override("font_color", Color(1.0, 0.45, 0.55))
	v_rec.add_child(lbl_rec_vlog)

	lbl_mg_stat = Label.new()
	lbl_mg_stat.text = "Kalimat 1/10   •   Benar: 0   •   Kualitas: 0%"
	lbl_mg_stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_mg_stat.add_theme_font_size_override("font_size", 13)
	lbl_mg_stat.add_theme_color_override("font_color", Color(0.90, 0.94, 1.0))
	v_rec.add_child(lbl_mg_stat)

	bar_mg_waktu = ProgressBar.new()
	bar_mg_waktu.min_value = 0.0
	bar_mg_waktu.max_value = 12.0
	bar_mg_waktu.value = 12.0
	bar_mg_waktu.show_percentage = false
	bar_mg_waktu.custom_minimum_size = Vector2(0, 9)
	var tbg = StyleBoxFlat.new()
	tbg.bg_color = Color(1, 1, 1, 0.12)
	tbg.set_corner_radius_all(4)
	var tfl = StyleBoxFlat.new()
	tfl.bg_color = Color(0.30, 0.88, 0.62, 1.0)
	tfl.set_corner_radius_all(4)
	bar_mg_waktu.add_theme_stylebox_override("background", tbg)
	bar_mg_waktu.add_theme_stylebox_override("fill", tfl)
	v_rec.add_child(bar_mg_waktu)

	# Kotak Kalimat yang Sedang Disusun
	var ans_box = PanelContainer.new()
	ans_box.custom_minimum_size = Vector2(0, 52)
	ans_box.add_theme_stylebox_override("panel", _st(Color(0.12, 0.14, 0.22, 1.0), Color(0.35, 0.75, 1.0, 0.55), 10, 2, 12, 8))
	v_rec.add_child(ans_box)

	lbl_mg_jawaban = Label.new()
	lbl_mg_jawaban.text = "Klik kata di bawah untuk menyusun kalimat..."
	lbl_mg_jawaban.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_mg_jawaban.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_mg_jawaban.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_mg_jawaban.add_theme_font_size_override("font_size", 15)
	lbl_mg_jawaban.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82))
	ans_box.add_child(lbl_mg_jawaban)

	# Kumpulan Tombol Kata Acak
	grid_mg_kata = HFlowContainer.new()
	grid_mg_kata.alignment = FlowContainer.ALIGNMENT_CENTER
	grid_mg_kata.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_mg_kata.add_theme_constant_override("h_separation", 8)
	grid_mg_kata.add_theme_constant_override("v_separation", 8)
	v_rec.add_child(grid_mg_kata)

	lbl_mg_feedback = Label.new()
	lbl_mg_feedback.text = "Susun kata-kata acak menjadi kalimat vlog yang benar!"
	lbl_mg_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_mg_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_mg_feedback.add_theme_font_size_override("font_size", 12)
	lbl_mg_feedback.add_theme_color_override("font_color", Color(0.76, 0.84, 0.96))
	v_rec.add_child(lbl_mg_feedback)

	var h_act = HBoxContainer.new()
	h_act.alignment = BoxContainer.ALIGNMENT_CENTER
	h_act.add_theme_constant_override("separation", 10)
	v_rec.add_child(h_act)

	btn_mg_hapus = Button.new()
	btn_mg_hapus.text = " ⌫ Hapus Kata "
	btn_mg_hapus.custom_minimum_size = Vector2(140, 34)
	btn_mg_hapus.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_mg_hapus.add_theme_font_size_override("font_size", 13)
	btn_mg_hapus.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_mg_hapus.add_theme_stylebox_override("normal", _st(Color(0.32, 0.24, 0.28, 1.0), Color(0.85, 0.45, 0.52, 0.8), 8, 1, 10, 4))
	btn_mg_hapus.pressed.connect(_hapus_kata_minigame)
	h_act.add_child(btn_mg_hapus)

	var btn_mg_batal = Button.new()
	btn_mg_batal.text = " ✕ Batal Rekam "
	btn_mg_batal.custom_minimum_size = Vector2(130, 34)
	btn_mg_batal.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_mg_batal.add_theme_font_size_override("font_size", 13)
	btn_mg_batal.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_mg_batal.add_theme_stylebox_override("normal", _st(Color(0.22, 0.16, 0.20, 1.0), Color(0.65, 0.35, 0.42, 0.7), 8, 1, 10, 4))
	btn_mg_batal.pressed.connect(func(): _selesaikan_minigame_vlog(false))
	h_act.add_child(btn_mg_batal)

	# 3e. Toast Notifikasi Atas (Naik Keakraban / Vlog Tersimpan!)
	panel_toast = PanelContainer.new()
	panel_toast.visible = false
	panel_toast.anchor_left = 0.5
	panel_toast.anchor_right = 0.5
	panel_toast.anchor_top = 0.14
	panel_toast.anchor_bottom = 0.14
	panel_toast.offset_left = -220
	panel_toast.offset_right = 220
	panel_toast.offset_top = -22
	panel_toast.offset_bottom = 22
	panel_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_toast.add_theme_stylebox_override("panel", _st(Color(0.08, 0.14, 0.18, 0.95), Color(0.32, 0.92, 0.65, 0.95), 12, 2, 14, 8))
	ui_layer.add_child(panel_toast)

	lbl_toast = Label.new()
	lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_toast.add_theme_font_size_override("font_size", 13)
	lbl_toast.add_theme_color_override("font_color", Color(0.94, 1.0, 0.96))
	panel_toast.add_child(lbl_toast)

	# 4. Layar Fade Hitam Transisi Keluar / Masuk Rumah
	fade_rect = ColorRect.new()
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(fade_rect)

	lbl_fade = Label.new()
	lbl_fade.set_anchors_preset(Control.PRESET_CENTER)
	lbl_fade.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lbl_fade.grow_vertical = Control.GROW_DIRECTION_BOTH
	lbl_fade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_fade.add_theme_font_size_override("font_size", 26)
	lbl_fade.add_theme_color_override("font_color", Color(1, 1, 1, 0))
	fade_rect.add_child(lbl_fade)

func _jalankan_aksi_aktif():
	if sedang_transisi or menu_toko_terbuka or aksi_prompt_aktif == "":
		return
	if aksi_prompt_aktif == "keluar":
		_pindah_ke_luar()
	elif aksi_prompt_aktif == "masuk":
		_pindah_ke_dalam()
	elif aksi_prompt_aktif == "warkop":
		_buka_warkop()
	elif aksi_prompt_aktif == "techshop":
		_buka_techshop()
	elif aksi_prompt_aktif == "bakso":
		_buka_interaksi_ipit()
	elif aksi_prompt_aktif == "rt_joko":
		_buka_rt_joko()

func _pindah_ke_luar():
	if player == null or di_luar_rumah or sedang_transisi:
		return
	sedang_transisi = true
	ui_prompt.visible = false
	pos_dalam_terakhir = player.global_position
	if "sedang_tidur" in player:
		player.sedang_tidur = true

	lbl_fade.text = "Keluar ke Komplek Rudi..."
	var tw = create_tween().set_parallel(true)
	tw.tween_property(fade_rect, "color:a", 1.0, 0.35)
	tw.tween_property(lbl_fade, "theme_override_colors/font_color:a", 1.0, 0.25)
	await tw.finished

	_pastikan_dunia_luar()
	di_luar_rumah = true
	_set_visibilitas_area(true)
	var rudi = player.get_node_or_null("rudi") as Node3D
	var off_y = -rudi.position.y if rudi != null else 0.95
	player.global_position = pos_pintu_luar + Vector3(0.0, off_y + 0.05, 0.45)
	if rudi != null:
		rudi.rotation.y = 0.0
	if "pakai_batas_kustom" in player:
		player.pakai_batas_kustom = true
		player.batas_kustom = Rect2(OFFSET_LUAR.x - 15.5, OFFSET_LUAR.z - 1.55, 31.0, 11.35)

	cam_luar.global_position = player.global_position + Vector3(7.2, 10.2, 11.4)
	cam_luar.current = true

	var tw2 = create_tween().set_parallel(true)
	tw2.tween_property(lbl_fade, "theme_override_colors/font_color:a", 0.0, 0.25)
	tw2.tween_property(fade_rect, "color:a", 0.0, 0.40)
	await tw2.finished

	if "sedang_tidur" in player:
		player.sedang_tidur = false
	sedang_transisi = false
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()

func _pindah_ke_dalam():
	if player == null or not di_luar_rumah or sedang_transisi:
		return
	sedang_transisi = true
	ui_prompt.visible = false
	if "sedang_tidur" in player:
		player.sedang_tidur = true

	lbl_fade.text = "Masuk ke Kamar Rudi..."
	var tw = create_tween().set_parallel(true)
	tw.tween_property(fade_rect, "color:a", 1.0, 0.35)
	tw.tween_property(lbl_fade, "theme_override_colors/font_color:a", 1.0, 0.25)
	await tw.finished

	di_luar_rumah = false
	_set_visibilitas_area(false)
	if "pakai_batas_kustom" in player:
		player.pakai_batas_kustom = false
	player.global_position = pos_dalam_terakhir
	if cam_utama != null:
		cam_utama.current = true

	var tw2 = create_tween().set_parallel(true)
	tw2.tween_property(lbl_fade, "theme_override_colors/font_color:a", 0.0, 0.25)
	tw2.tween_property(fade_rect, "color:a", 0.0, 0.40)
	await tw2.finished

	if "sedang_tidur" in player:
		player.sedang_tidur = false
	sedang_transisi = false
	if root_node != null and root_node.has_method("simpan_game"):
		root_node.simpan_game()

func masuk_mode_luar_instan(pos_target: Vector3, rot_y: float, pos_dalam_kembali: Vector3):
	if player == null:
		return
	_pastikan_dunia_luar()
	_tutup_toko()
	pos_dalam_terakhir = pos_dalam_kembali
	di_luar_rumah = true
	_set_visibilitas_area(true)
	player.global_position = pos_target
	var rudi = player.get_node_or_null("rudi") as Node3D
	if rudi != null:
		rudi.rotation.y = rot_y
	if "pakai_batas_kustom" in player:
		player.pakai_batas_kustom = true
		player.batas_kustom = Rect2(OFFSET_LUAR.x - 15.5, OFFSET_LUAR.z - 1.55, 31.0, 11.35)
	if cam_luar != null:
		cam_luar.global_position = Vector3(clamp(pos_target.x, OFFSET_LUAR.x - 11.0, OFFSET_LUAR.x + 11.0), 0.0, clamp(pos_target.z, OFFSET_LUAR.z - 0.5, OFFSET_LUAR.z + 6.5)) + Vector3(7.2, 10.2, 11.4)
		cam_luar.current = true

func paksa_tutup():
	_tutup_toko()
	if di_luar_rumah and player != null:
		di_luar_rumah = false
		_set_visibilitas_area(false)
		if "pakai_batas_kustom" in player:
			player.pakai_batas_kustom = false
		player.global_position = pos_dalam_terakhir
		if cam_utama != null:
			cam_utama.current = true
	else:
		_set_visibilitas_area(false)

func _set_visibilitas_area(keluar: bool):
	if komplek_luar != null:
		komplek_luar.visible = keluar
		komplek_luar.process_mode = Node.PROCESS_MODE_INHERIT if keluar else Node.PROCESS_MODE_DISABLED
	if root_node != null:
		for child in root_node.get_children():
			if child is Node3D and child != self and child != player and child != cam_utama and child.name != "Matahari3D":
				child.visible = not keluar
		if root_node.has_method("_update_siklus_matahari"):
			root_node._update_siklus_matahari()
	_status_lampu_jalan = -1
	_lampu_terdekat_aktif = null

func _jeda_waktu_menu():
	if root_node != null and "waktu_jalan" in root_node:
		_waktu_sebelum_toko = root_node.waktu_jalan
		root_node.waktu_jalan = false

func _tutup_toko():
	if not menu_toko_terbuka:
		return
	menu_toko_terbuka = false
	win_toko.visible = false
	if root_node != null and "waktu_jalan" in root_node:
		root_node.waktu_jalan = _waktu_sebelum_toko
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false

func _tambah_baris_toko(nama: String, desc: String, tombol: String, warna: Color, aksi: Callable, ikon_path: String = ""):
	var card = PanelContainer.new()
	var cs = _st(Color(0.11, 0.13, 0.20, 1.0), Color(1, 1, 1, 0.10), 10, 1, 12, 10)
	cs.border_width_left = 4
	cs.border_color = warna
	card.add_theme_stylebox_override("panel", cs)
	box_toko_item.add_child(card)

	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	card.add_child(h)

	if ikon_path != "":
		var tex = load(ikon_path) as Texture2D
		if tex != null:
			var frame = PanelContainer.new()
			frame.custom_minimum_size = Vector2(54, 54)
			frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
			frame.add_theme_stylebox_override("panel", _st(Color(0.08, 0.08, 0.12, 1.0), warna, 10, 2, 0, 0))
			h.add_child(frame)

			var tr = TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr.custom_minimum_size = Vector2(54, 54)
			frame.add_child(tr)

	var tv = VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(tv)

	var l1 = Label.new()
	l1.text = nama
	l1.add_theme_font_size_override("font_size", 14)
	tv.add_child(l1)

	var l2 = Label.new()
	l2.text = desc
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD
	l2.add_theme_font_size_override("font_size", 11)
	l2.add_theme_color_override("font_color", Color(0.72, 0.78, 0.88))
	tv.add_child(l2)

	var b = Button.new()
	b.text = " " + tombol + " "
	b.custom_minimum_size = Vector2(115, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_stylebox_override("normal", _st(warna.darkened(0.35), warna, 8, 1, 8, 4))
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.pressed.connect(aksi)
	h.add_child(b)

func _muat_anim_ipit(nama_lib: String, path_fbx: String):
	if anim_ipit == null:
		return
	var lib = load(path_fbx)
	if lib is AnimationLibrary:
		if anim_ipit.has_animation_library(nama_lib):
			anim_ipit.remove_animation_library(nama_lib)
		anim_ipit.add_animation_library(nama_lib, lib)
		var aname = _cari_anim_utama(lib)
		if aname != "":
			var a_res = lib.get_animation(aname)
			if a_res != null:
				a_res.loop_mode = Animation.LOOP_LINEAR

func _cari_anim_utama(lib: AnimationLibrary) -> String:
	if lib.has_animation("mixamo_com"):
		return "mixamo_com"
	for a in lib.get_animation_list():
		if a != "Take 001" and a != "RESET":
			return a
	var ls = lib.get_animation_list()
	return ls[0] if ls.size() > 0 else ""

func _main_anim_ipit(nama_lib: String, instan: bool = false):
	if mas_ipit != null and mas_ipit.has_method("play_sprite_anim"):
		mas_ipit.play_sprite_anim(nama_lib, instan)
		return
	if anim_ipit == null:
		return
	var full_name := ""
	# Prioritaskan animasi nyender (sender.fbx), lalu animasi bawaan GLB (Walk, Offer, Idle)
	if nama_lib == "sender" and anim_ipit.has_animation_library("sender"):
		var lib_s = anim_ipit.get_animation_library("sender")
		var aname_s = _cari_anim_utama(lib_s)
		if aname_s != "":
			full_name = "sender/" + aname_s
	elif nama_lib == "sender" and anim_ipit.has_animation("Idle"):
		full_name = "Idle"
	elif nama_lib == "walk" and anim_ipit.has_animation("Walk"):
		full_name = "Walk"
	elif nama_lib == "masak" and anim_ipit.has_animation("Offer"):
		full_name = "Offer"
	elif anim_ipit.has_animation_library(nama_lib):
		var lib = anim_ipit.get_animation_library(nama_lib)
		var aname = _cari_anim_utama(lib)
		if aname != "":
			full_name = nama_lib + "/" + aname
	if full_name == "":
		return
	if instan:
		anim_ipit.play(full_name)
		anim_ipit.advance(0.0)
	else:
		anim_ipit.play(full_name, 0.18)

func _jalan_ipit_ke(target_lokal: Vector3, kecepatan: float = 1.65):
	if mas_ipit == null or not is_inside_tree():
		return
	var jarak = mas_ipit.position.distance_to(target_lokal)
	if jarak < 0.03:
		return
	var dir = target_lokal - mas_ipit.position
	var target_rot = atan2(dir.x, dir.z)
	var durasi = clamp(jarak / kecepatan, 0.15, 3.0)
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(mas_ipit, "position", target_lokal, durasi).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(a: float):
		if mas_ipit != null:
			mas_ipit.rotation.y = lerp_angle(mas_ipit.rotation.y, target_rot, a)
	, 0.0, 1.0, min(0.22, durasi))
	await tw.finished

func _putar_ipit_ke(target_rot_y: float, durasi: float = 0.25):
	if mas_ipit == null or not is_inside_tree():
		return
	var start_rot = mas_ipit.rotation.y
	var tw = create_tween()
	tw.tween_method(func(t: float):
		if mas_ipit != null:
			mas_ipit.rotation.y = lerp_angle(start_rot, target_rot_y, t)
	, 0.0, 1.0, durasi)
	await tw.finished

func _proses_masak_bakso(nm: String, stam: int, dibungkus: bool = false, id_item: String = ""):
	if sedang_masak_bakso:
		return
	sedang_masak_bakso = true
	_tutup_toko()

	if bubble_ipit != null:
		bubble_ipit.visible = true
		lbl_bubble_ipit.text = "Siap mas! Dibungkus ya, bentar tak racikin~" if dibungkus else "Siap mas! Makan sini ya, bentar tak racikin~"
		bar_masak_ipit.visible = false

	# 1. Mas Ipit jalan ke belakang gerobak (lewat samping kiri biar nggak nembus gerobak)
	_main_anim_ipit("walk")
	var y_base = pos_ipit_nyender.y
	var spd_npc: float = player.kecepatan if (player != null and "kecepatan" in player) else 2.5
	await _jalan_ipit_ke(Vector3(7.15, y_base, -0.45), spd_npc)
	await _jalan_ipit_ke(Vector3(7.15, y_base, -1.82), spd_npc)
	await _jalan_ipit_ke(Vector3(8.65, y_base, -1.82), spd_npc)
	await _putar_ipit_ke(0.0, 0.22)

	# 2. Animasi meracik bakso pakai animasi main HP (Texting.fbx) + loading bar di atas kepala!
	_main_anim_ipit("masak")
	if bubble_ipit != null:
		bubble_ipit.visible = true
		bar_masak_ipit.visible = true
		bar_masak_ipit.value = 0.0
		lbl_bubble_ipit.text = ("🛍️ Bungkus " if dibungkus else "🍜 Racik ") + nm + "..."

	var label_aksi = "🛍️ Bungkus bakso" if dibungkus else "🍜 Bikin bakso"
	var tw_load = create_tween()
	tw_load.tween_method(func(p: float):
		if bar_masak_ipit != null:
			bar_masak_ipit.value = p
		if lbl_bubble_ipit != null:
			var dots = ".".repeat((int(p / 12.0) % 3) + 1)
			lbl_bubble_ipit.text = label_aksi + dots + " " + str(int(p)) + "%"
	, 0.0, 100.0, 3.0)
	await tw_load.finished

	# 3. Selesai masak -> serahkan bakso (masuk Tas jika dibungkus, atau langsung +Stamina jika makan di tempat!)
	if bar_masak_ipit != null:
		bar_masak_ipit.visible = false
	_naikkan_keakraban_npc("mas_ipit", 6)
	if dibungkus:
		var tas = root_node.get_node_or_null("TasRudi") if root_node != null else null
		if tas != null and tas.has_method("tambah_item") and id_item != "":
			tas.tambah_item(id_item, 1)
		_sfx("res://assets/audio/sfx_notif.wav")
		if bubble_ipit != null:
			lbl_bubble_ipit.text = "Ini mas bungkusannya! Masuk ke Tas ya~ 🛍️"
	else:
		if root_node != null and root_node.has_method("tambah_energi"):
			root_node.tambah_energi(stam)
		_sfx("res://assets/audio/sfx_notif.wav")
		if bubble_ipit != null:
			lbl_bubble_ipit.text = "Ini mas " + nm + "-nya! (+" + str(stam) + " Stamina) 🍜"

	await get_tree().create_timer(1.5).timeout

	# 4. Mas Ipit jalan balik ke depan gerobak & nyender santai lagi!
	_main_anim_ipit("walk")
	await _jalan_ipit_ke(Vector3(7.15, y_base, -1.82), spd_npc)
	await _jalan_ipit_ke(Vector3(7.15, y_base, -0.45), spd_npc)
	await _jalan_ipit_ke(pos_ipit_nyender, spd_npc)
	await _putar_ipit_ke(0.0, 0.25)
	_main_anim_ipit("sender")
	sedang_masak_bakso = false
	rudi_dekat_ipit = false

func _pilih_cara_beli_bakso(nm: String, hrg: int, stam: int, id_item: String, ikon_path: String = ""):
	lbl_toko_title.text = "🍜 " + nm.to_upper()
	lbl_toko_saldo.text = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
	lbl_toko_status.text = "Harga " + _fmt_rp(hrg) + " — Mau makan di tempat atau dibungkus bawa pulang?"
	for c in box_toko_item.get_children():
		c.queue_free()

	_tambah_baris_toko(
		"🍽️ Makan di Tempat",
		"Langsung disantap di depan gerobak Mas Ipit (+" + str(stam) + " Stamina setelah jadi)",
		"Makan Sini",
		Color(1.0, 0.62, 0.22),
		func():
			if sedang_masak_bakso or root_node == null or root_node.uang < hrg:
				return
			root_node.tambah_uang(-hrg, "Bakso (Makan di Tempat): " + nm)
			_proses_masak_bakso(nm, stam, false, id_item)
	, ikon_path)
	_tambah_baris_toko(
		"🛍️ Dibungkus (Masuk Tas)",
		"Dibungkus Mas Ipit & disimpan ke Tas Backpack. Bisa dimakan kapan saja!",
		"Bungkus",
		Color(0.28, 0.86, 0.56),
		func():
			if sedang_masak_bakso or root_node == null or root_node.uang < hrg:
				return
			root_node.tambah_uang(-hrg, "Bakso (Bungkus): " + nm)
			_proses_masak_bakso(nm, stam, true, id_item)
	, ikon_path)
	_tambah_baris_toko(
		"← Kembali ke Daftar Menu",
		"Pilih menu bakso atau minuman lain",
		"Kembali",
		Color(0.45, 0.52, 0.68),
		func():
			_buka_bakso()
	)

func _diskon_bakso_persen() -> int:
	if root_node != null and root_node.has_method("get_level_keakraban"):
		var lv = root_node.get_level_keakraban("mas_ipit")
		if lv >= 3:
			return 20
		elif lv == 2:
			return 10
	return 0

func _harga_bakso_akhir(hrg_dasar: int) -> int:
	var disc = _diskon_bakso_persen()
	return int(round(hrg_dasar * (100 - disc) / 100.0))

func _tampil_toast(pesan: String, durasi: float = 3.2):
	if panel_toast == null or lbl_toast == null:
		return
	lbl_toast.text = pesan
	panel_toast.visible = true
	await get_tree().create_timer(durasi).timeout
	if is_inside_tree() and panel_toast != null and lbl_toast.text == pesan:
		panel_toast.visible = false

func _naikkan_keakraban_npc(npc_id: String, poin: int):
	if root_node == null or not root_node.has_method("tambah_keakraban"):
		return
	var naik_lv = root_node.tambah_keakraban(npc_id, poin)
	if naik_lv:
		var nama_npc = "Mas Ipit" if npc_id == "mas_ipit" else "Pak RT Joko"
		var lbl_lv = root_node.get_label_keakraban(npc_id)
		var bonus = ""
		if npc_id == "mas_ipit":
			bonus = " • Diskon Bakso " + str(_diskon_bakso_persen()) + "%!"
		else:
			var lv_rt = root_node.get_level_keakraban("rt_joko")
			bonus = " • Bonus Promo Warga RT (+Subs naik)!" if lv_rt >= 2 else ""
		_tampil_toast("🎉 Keakraban " + nama_npc + " naik jadi " + lbl_lv + bonus, 4.0)

func _mulai_rekam_vlog(jenis_req: String = "review_bakso"):
	if sedang_rekam_vlog or minigame_vlog_aktif or sedang_transisi or menu_toko_terbuka or not di_luar_rumah:
		return
	if jenis_req != "review_bakso" and jenis_req != "wawancara_rt":
		return
	var npc_id = "mas_ipit" if jenis_req == "review_bakso" else "rt_joko"
	var hari_skrg = root_node.hari if (root_node != null and "hari" in root_node) else 1
	if int(vlog_hari_sudah.get(npc_id, -1)) == hari_skrg:
		_sfx("res://assets/audio/sfx_fail.wav")
		var nm_n = "Mas Ipit" if npc_id == "mas_ipit" else "Pak RT Joko"
		_tampil_toast("📹 Hari ini kamu sudah rekam vlog bareng " + nm_n + "! Coba lagi besok ya.", 3.0)
		return
	if root_node != null and "energi" in root_node and root_node.energi < 15:
		_sfx("res://assets/audio/sfx_fail.wav")
		_tampil_toast("⚡ Stamina kurang! Butuh minimal 15 Stamina buat rekam vlog.", 2.8)
		return

	sedang_rekam_vlog = true
	minigame_vlog_aktif = true
	mg_jenis = jenis_req
	mg_ronde = 1
	mg_benar = 0
	mg_skor = 0
	mg_kunci_input = false
	_akhiri_interaksi_ipit()
	_akhiri_ngobrol_joko()
	_jeda_waktu_menu()
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true
	if root_node != null and root_node.has_method("tambah_energi"):
		root_node.tambah_energi(-15)

	# Acak 10 kalimat dari bank soal (12 kalimat -> di-shuffle setiap main!)
	var pool: Array = (SOAL_VLOG_BAKSO.duplicate(true) if jenis_req == "review_bakso" else SOAL_VLOG_RT.duplicate(true))
	pool.shuffle()
	mg_daftar_soal = pool.slice(0, min(10, pool.size()))

	if lbl_rec_vlog != null:
		lbl_rec_vlog.text = "🔴 REC • SUSUN KALIMAT REVIEW BAKSO" if jenis_req == "review_bakso" else "🔴 REC • SUSUN KALIMAT WAWANCARA RT"
	if panel_rec_vlog != null:
		panel_rec_vlog.visible = true
	_siapkan_ronde_vlog()

func _siapkan_ronde_vlog():
	mg_kunci_input = false
	mg_timer = 12.0
	if bar_mg_waktu != null:
		bar_mg_waktu.max_value = 12.0
		bar_mg_waktu.value = 12.0
	mg_kata_target = mg_daftar_soal[mg_ronde - 1].duplicate()
	mg_kata_pilihan = []
	mg_kata_terpakai = []

	# Acak urutan kata sampai benar-benar berbeda dari urutan aslinya!
	var acak: Array = mg_kata_target.duplicate()
	for _try in range(8):
		acak.shuffle()
		if acak != mg_kata_target:
			break

	if grid_mg_kata != null:
		for c in grid_mg_kata.get_children():
			c.queue_free()
		for i in range(acak.size()):
			var kata: String = str(acak[i])
			var idx_cap = i
			var b = Button.new()
			b.text = " " + kata + " "
			b.custom_minimum_size = Vector2(76, 36)
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			b.add_theme_font_size_override("font_size", 14)
			b.add_theme_color_override("font_color", Color(1, 1, 1))
			b.add_theme_stylebox_override("normal", _st(Color(0.18, 0.26, 0.42, 1.0), Color(0.42, 0.72, 1.0, 0.85), 10, 2, 12, 6))
			b.add_theme_stylebox_override("hover", _st(Color(0.25, 0.38, 0.62, 1.0), Color(0.62, 0.85, 1.0, 1.0), 10, 2, 12, 6))
			b.add_theme_stylebox_override("disabled", _st(Color(0.12, 0.13, 0.18, 0.45), Color(0.35, 0.38, 0.45, 0.3), 10, 1, 12, 6))
			b.pressed.connect(func(): _pilih_kata_minigame(idx_cap, kata, b))
			grid_mg_kata.add_child(b)

	_update_tampilan_minigame("Susun kata acak di bawah menjadi kalimat yang rapi!")

func _update_tampilan_minigame(fb: String):
	if lbl_mg_stat != null:
		lbl_mg_stat.text = "Kalimat " + str(mg_ronde) + "/10   •   Benar: " + str(mg_benar) + "   •   Kualitas: " + str(mg_skor) + "%"
	if lbl_mg_jawaban != null:
		if mg_kata_pilihan.size() == 0:
			lbl_mg_jawaban.text = "Klik kata di bawah untuk menyusun kalimat..."
			lbl_mg_jawaban.add_theme_color_override("font_color", Color(0.60, 0.66, 0.76))
		else:
			lbl_mg_jawaban.text = " ".join(mg_kata_pilihan)
			lbl_mg_jawaban.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82))
	if lbl_mg_feedback != null:
		lbl_mg_feedback.text = fb

func _pilih_kata_minigame(idx: int, kata: String, btn: Button):
	if not minigame_vlog_aktif or mg_kunci_input or btn.disabled:
		return
	btn.disabled = true
	mg_kata_pilihan.append(kata)
	mg_kata_terpakai.append(btn)
	_update_tampilan_minigame("Lanjutkan menyusun kalimat...")
	if mg_kata_pilihan.size() >= mg_kata_target.size():
		_cek_kalimat_minigame(false)

func _hapus_kata_minigame():
	if not minigame_vlog_aktif or mg_kunci_input or mg_kata_pilihan.size() == 0:
		return
	mg_kata_pilihan.pop_back()
	var btn_prev = mg_kata_terpakai.pop_back()
	if btn_prev != null and is_instance_valid(btn_prev):
		btn_prev.disabled = false
	_update_tampilan_minigame("Kata terakhir dihapus. Pilih kata yang tepat!")

func _cek_kalimat_minigame(waktu_habis: bool):
	if not minigame_vlog_aktif or mg_kunci_input:
		return
	mg_kunci_input = true
	var teks_user = " ".join(mg_kata_pilihan)
	var teks_benar = " ".join(mg_kata_target)
	if not waktu_habis and teks_user == teks_benar:
		mg_benar += 1
		mg_skor = mg_benar * 10
		_sfx("res://assets/audio/sfx_notif.wav")
		_update_tampilan_minigame("✅ BENAR! \"" + teks_benar + "\" (+10% Kualitas)")
	else:
		_sfx("res://assets/audio/sfx_fail.wav")
		var prefix = "⏰ WAKTU HABIS! " if waktu_habis else "❌ KURANG TEPAT! "
		_update_tampilan_minigame(prefix + "Benarnya: \"" + teks_benar + "\"")

	await get_tree().create_timer(1.05).timeout
	if not is_inside_tree() or not minigame_vlog_aktif:
		return

	if mg_ronde >= mg_daftar_soal.size():
		_selesaikan_minigame_vlog(mg_skor >= 40)
		return
	mg_ronde += 1
	_siapkan_ronde_vlog()

func _selesaikan_minigame_vlog(berhasil: bool):
	minigame_vlog_aktif = false
	sedang_rekam_vlog = false
	mg_kunci_input = false
	if panel_rec_vlog != null:
		panel_rec_vlog.visible = false
	if root_node != null and "waktu_jalan" in root_node:
		root_node.waktu_jalan = _waktu_sebelum_toko
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = false

	var npc_id = "mas_ipit" if mg_jenis == "review_bakso" else "rt_joko"
	var hari_skrg = root_node.hari if (root_node != null and "hari" in root_node) else 1

	if not berhasil:
		_sfx("res://assets/audio/sfx_fail.wav")
		_tampil_toast("❌ VLOG GAGAL! Terlalu banyak belibet (Kualitas " + str(mg_skor) + "%). Coba lagi!", 3.8)
		return

	# Tandai cooldown 1x per hari per NPC jika berhasil
	vlog_hari_sudah[npc_id] = hari_skrg
	var rating = "S+ VIRAL" if mg_skor >= 90 else ("A" if mg_skor >= 80 else ("B" if mg_skor >= 60 else "C"))
	var mult_skor = float(mg_skor) / 100.0
	var lv_npc = root_node.get_level_keakraban(npc_id) if (root_node != null and root_node.has_method("get_level_keakraban")) else 1
	var mult_akrab = 1.0 + (0.20 if lv_npc >= 2 else 0.0) + (0.25 if lv_npc >= 3 else 0.0)

	var judul = ""
	var kategori = ""
	var est_views = 0
	var est_subs = 0
	var est_uang = 0
	if mg_jenis == "review_bakso":
		var j_list = ["REVIEW BAKSO SOLO MAS IPIT! Kuahnya Bikin Nagih!", "MUKBANG BAKSO URAT JUMBO DEPAN KOMPLEK!", "JAJAN BAKSO MAS IPIT! Beneran Seenak Itu?!"]
		judul = "[" + rating + "] " + j_list[randi() % j_list.size()]
		kategori = "Kuliner"
		est_views = int(round(randi_range(950, 1600) * mult_skor * mult_akrab))
		est_subs = max(2, int(round(randi_range(8, 14) * mult_skor * mult_akrab)))
		est_uang = int(round(randi_range(20000, 34000) * mult_skor * mult_akrab))
	else:
		var j_list = ["WAWANCARA PAK RT JOKO! Rahasia Komplek Aman & Adem!", "GREBEK PAK RT 04 LAGI KELILING KOMPLEK!", "NGOBROL SERU BARENG PAK RT JOKO DI JALAN!"]
		judul = "[" + rating + "] " + j_list[randi() % j_list.size()]
		kategori = "Wawancara"
		est_views = int(round(randi_range(1000, 1700) * mult_skor * mult_akrab))
		est_subs = max(2, int(round(randi_range(9, 15) * mult_skor * mult_akrab)))
		est_uang = int(round(randi_range(22000, 38000) * mult_skor * mult_akrab))

	if root_node != null and root_node.has_method("tambah_vlog"):
		root_node.tambah_vlog({
			"judul": judul,
			"kategori": kategori,
			"hari": hari_skrg,
			"est_views": est_views,
			"est_subs": est_subs,
			"est_uang": est_uang
		})
	_naikkan_keakraban_npc(npc_id, 10)
	_sfx("res://assets/audio/sfx_notif.wav")
	_tampil_toast("🎬 Vlog Rating " + rating + " (" + str(mg_benar) + "/10 Benar • " + str(mg_skor) + "%) siap di-upload di RudiTube PC!", 4.2)

func _buka_bakso():
	if sedang_masak_bakso:
		return
	if not menu_toko_terbuka:
		_jeda_waktu_menu()
	menu_toko_terbuka = true
	win_toko.visible = true
	ui_prompt.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true

	var disc = _diskon_bakso_persen()
	var lbl_akrab = root_node.get_label_keakraban("mas_ipit") if (root_node != null and root_node.has_method("get_label_keakraban")) else ""
	lbl_toko_title.text = "🍜 BAKSO SOLO MAS IPIT" + ("  (-" + str(disc) + "%)" if disc > 0 else "")
	lbl_toko_saldo.text = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
	lbl_toko_status.text = ("Hubungan: " + lbl_akrab + " — " if lbl_akrab != "" else "") + ("Diskon keakraban " + str(disc) + "% aktif! " if disc > 0 else "") + "(Waktu dijeda selama memilih menu)"
	for c in box_toko_item.get_children():
		c.queue_free()

	for m in MENU_BAKSO:
		var nm: String = m[0]
		var hrg_asli: int = m[1]
		var hrg: int = _harga_bakso_akhir(hrg_asli)
		var stam: int = m[2]
		var desc: String = m[3]
		var id_item: String = m[4]
		var ikon_path: String = m[5]
		_tambah_baris_toko(nm, desc, _fmt_rp(hrg), Color(1.0, 0.62, 0.22), func():
			if sedang_masak_bakso:
				return
			if root_node == null or root_node.uang < hrg:
				_sfx("res://assets/audio/sfx_fail.wav")
				lbl_toko_status.text = "Saldo belum cukup! Butuh " + _fmt_rp(hrg)
				return
			_pilih_cara_beli_bakso(nm, hrg, stam, id_item, ikon_path)
		, ikon_path)

func _terapkan_baju_rt_joko(n_joko: Node3D):
	var tex_rapi = load("res://assets/characters/rt_joko_outfit_rapi.jpg") as Texture2D
	if tex_rapi == null:
		return
	var mesh_look = n_joko.find_child("avaturn_look_0", true, false) as MeshInstance3D
	if mesh_look != null and mesh_look.mesh != null:
		for s_idx in range(mesh_look.mesh.get_surface_count()):
			var mat_orig = mesh_look.get_active_material(s_idx)
			var mat_baru = StandardMaterial3D.new()
			if mat_orig is BaseMaterial3D:
				mat_baru = mat_orig.duplicate() as StandardMaterial3D
			mat_baru.albedo_texture = tex_rapi
			mat_baru.albedo_color = Color(1.0, 1.0, 1.0)
			mat_baru.normal_enabled = false
			mat_baru.roughness = 0.86
			mat_baru.metallic = 0.0
			mesh_look.set_surface_override_material(s_idx, mat_baru)

func _main_anim_joko(mode: String):
	if rt_joko != null and rt_joko.has_method("play_sprite_anim"):
		if joko_anim_aktif == mode:
			return
		joko_anim_aktif = mode
		rt_joko.play_sprite_anim(mode)
		return
	if anim_joko == null or joko_anim_aktif == mode:
		return
	joko_anim_aktif = mode
	if mode == "walk":
		if anim_joko.has_animation("Walk"):
			anim_joko.play("Walk", 0.2)
			return
		elif anim_joko.has_animation_library("walk"):
			var lib = anim_joko.get_animation_library("walk")
			var nm = _cari_anim_utama(lib)
			if nm != "":
				anim_joko.play("walk/" + nm, 0.2)
				return
	if joko_anim_idle != "" and anim_joko.has_animation(joko_anim_idle):
		anim_joko.play(joko_anim_idle, 0.2)

func _ambil_dialog_joko(daftar: Array, kunci: String) -> String:
	if daftar.size() == 0:
		return ""
	var prev: int = int(_idx_dialog_joko.get(kunci, -1))
	var idx: int = randi() % daftar.size()
	if daftar.size() > 1 and idx == prev:
		idx = (prev + 1 + (randi() % (daftar.size() - 1))) % daftar.size()
	_idx_dialog_joko[kunci] = idx
	return str(daftar[idx])

func _tambah_tombol_rudi(teks: String, warna: Color, aksi: Callable):
	var b = Button.new()
	b.text = " " + teks + " "
	b.custom_minimum_size = Vector2(155, 29)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.add_theme_stylebox_override("normal", _st(warna.darkened(0.42), warna, 10, 1, 10, 4))
	b.add_theme_stylebox_override("hover", _st(warna.darkened(0.18), warna.lightened(0.15), 10, 1, 10, 4))
	b.pressed.connect(aksi)
	box_pilihan_rudi.add_child(b)

func _tambah_header_keakraban_rudi(nama_npc: String, npc_id: String):
	if root_node == null or not root_node.has_method("get_label_keakraban"):
		return
	var lh = Label.new()
	lh.text = nama_npc + " • " + root_node.get_label_keakraban(npc_id)
	lh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lh.add_theme_font_size_override("font_size", 11)
	lh.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56))
	box_pilihan_rudi.add_child(lh)

func _tampil_pilihan_rudi():
	if bubble_rudi == null or box_pilihan_rudi == null:
		return
	mode_makanan_rudi = false
	lbl_bubble_rudi.visible = false
	box_pilihan_rudi.visible = true
	for c in box_pilihan_rudi.get_children():
		c.queue_free()

	_tambah_header_keakraban_rudi("👔 Pak RT", "rt_joko")
	_tambah_tombol_rudi("👋 Menyapa", Color(0.32, 0.72, 0.98), func():
		if sedang_ngobrol_joko:
			return
		_naikkan_keakraban_npc("rt_joko", 4)
		var u_rudi = _ambil_dialog_joko(DIALOG_RUDI_SAPA, "r_sapa")
		var b_joko = _ambil_dialog_joko(DIALOG_JOKO_SAPA, "sapa")
		_jalankan_dialog_rudi_joko(u_rudi, b_joko)
	)
	_tambah_tombol_rudi("🍜 Beri Makanan", Color(1.0, 0.62, 0.22), func():
		if sedang_ngobrol_joko:
			return
		_tampil_pilihan_makanan_rudi()
	)
	_tambah_tombol_rudi("❓ Bertanya", Color(0.58, 0.48, 0.96), func():
		if sedang_ngobrol_joko:
			return
		_naikkan_keakraban_npc("rt_joko", 4)
		var u_rudi = _ambil_dialog_joko(DIALOG_RUDI_TANYA, "r_tanya")
		var b_joko = _ambil_dialog_joko(DIALOG_JOKO_TANYA, "tanya")
		_jalankan_dialog_rudi_joko(u_rudi, b_joko)
	)
	_tambah_tombol_rudi("📹 Vlog Wawancara", Color(0.88, 0.22, 0.34), func():
		if sedang_ngobrol_joko:
			return
		_mulai_rekam_vlog("wawancara_rt")
	)
	_tambah_tombol_rudi("✕ Selesai", Color(0.45, 0.48, 0.58), func():
		_akhiri_ngobrol_joko()
	)

func _tampil_pilihan_makanan_rudi():
	if bubble_rudi == null or box_pilihan_rudi == null:
		return
	mode_makanan_rudi = true
	lbl_bubble_rudi.visible = false
	box_pilihan_rudi.visible = true
	for c in box_pilihan_rudi.get_children():
		c.queue_free()

	var tas = root_node.get_node_or_null("TasRudi") if root_node != null else null
	var ada_makanan = false
	if tas != null and "isi_tas" in tas and "KATALOG_ITEM" in tas:
		for id_it in tas.isi_tas.keys():
			var qty = int(tas.isi_tas[id_it])
			if qty <= 0 or not tas.KATALOG_ITEM.has(id_it):
				continue
			var info = tas.KATALOG_ITEM[id_it]
			if info["jenis"] != "stamina":
				continue
			ada_makanan = true
			var nm_it: String = info["nama"]
			var ik_it: String = info["ikon"]
			var item_id_cap: String = id_it
			_tambah_tombol_rudi(ik_it + " " + nm_it + " (x" + str(qty) + ")", info["warna"], func():
				if sedang_ngobrol_joko or int(tas.isi_tas.get(item_id_cap, 0)) <= 0:
					return
				tas.isi_tas[item_id_cap] = int(tas.isi_tas[item_id_cap]) - 1
				if tas.has_method("_update_badge"):
					tas._update_badge()
				_naikkan_keakraban_npc("rt_joko", 15)
				var lv_rt = root_node.get_level_keakraban("rt_joko") if (root_node != null and root_node.has_method("get_level_keakraban")) else 1
				var bonus_subs = 6 if lv_rt >= 3 else (4 if lv_rt == 2 else 2)
				if root_node != null and root_node.has_method("tambah_subs"):
					root_node.tambah_subs(bonus_subs)
				if root_node != null and root_node.has_method("simpan_game"):
					root_node.simpan_game()
				var u_rudi = _ambil_dialog_joko(DIALOG_RUDI_MAKANAN, "r_makan") % nm_it
				var b_joko = (_ambil_dialog_joko(DIALOG_JOKO_MAKANAN, "makan") % nm_it) + " (+" + str(bonus_subs) + " Subs!)"
				_jalankan_dialog_rudi_joko(u_rudi, b_joko)
			)

	if not ada_makanan:
		lbl_bubble_rudi.visible = true
		lbl_bubble_rudi.text = "Tas belum ada makanan!"

	_tambah_tombol_rudi("← Kembali", Color(0.45, 0.52, 0.68), func():
		_tampil_pilihan_rudi()
	)

func _jalankan_dialog_rudi_joko(ucapan_rudi: String, balasan_joko: String):
	sedang_ngobrol_joko = true
	if box_pilihan_rudi != null:
		box_pilihan_rudi.visible = false
	if lbl_bubble_rudi != null:
		lbl_bubble_rudi.visible = true
		lbl_bubble_rudi.text = "💬 " + ucapan_rudi
	if bubble_rudi != null:
		bubble_rudi.visible = true

	await get_tree().create_timer(1.15).timeout
	if not is_inside_tree():
		sedang_ngobrol_joko = false
		return

	_sfx("res://assets/audio/sfx_notif.wav")
	if lbl_bubble_joko != null:
		lbl_bubble_joko.text = "👔 " + balasan_joko
	if bubble_joko != null and joko_berhenti:
		bubble_joko.visible = true

	await get_tree().create_timer(1.15).timeout
	sedang_ngobrol_joko = false
	if joko_mode_ngobrol and not menu_toko_terbuka:
		_tampil_pilihan_rudi()

func _jalan_joko_ke(target_lokal: Vector3, kecepatan: float = 2.5):
	if rt_joko == null or not is_inside_tree():
		return
	var jarak = rt_joko.position.distance_to(target_lokal)
	if jarak < 0.03:
		return
	var dir = target_lokal - rt_joko.position
	var target_rot = atan2(dir.x, dir.z)
	var durasi = clamp(jarak / kecepatan, 0.15, 4.0)
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(rt_joko, "position", target_lokal, durasi).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(a: float):
		if rt_joko != null:
			rt_joko.rotation.y = lerp_angle(rt_joko.rotation.y, target_rot, a)
	, 0.0, 1.0, min(0.22, durasi))
	await tw.finished

func _putar_joko_ke(target_rot_y: float, durasi: float = 0.25):
	if rt_joko == null or not is_inside_tree():
		return
	var start_rot = rt_joko.rotation.y
	var tw = create_tween()
	tw.tween_method(func(t: float):
		if rt_joko != null:
			rt_joko.rotation.y = lerp_angle(start_rot, target_rot_y, t)
	, 0.0, 1.0, durasi)
	await tw.finished

func _sekuens_joko_beli_bakso():
	if joko_state == "beli_bakso" or sedang_masak_bakso or rt_joko == null or mas_ipit == null:
		return
	joko_state = "beli_bakso"
	joko_mau_bakso = false
	joko_jumlah_beli_bakso += 1
	sedang_masak_bakso = true
	var spd_npc: float = player.kecepatan if (player != null and "kecepatan" in player) else 2.5
	var y_j = rt_joko.position.y
	var y_i = pos_ipit_nyender.y

	# 1. Pak RT mendekat ke depan gerobak Mas Ipit
	_main_anim_joko("walk")
	await _jalan_joko_ke(Vector3(8.45, y_j, 1.05), spd_npc)
	await _putar_joko_ke(PI, 0.25)
	_main_anim_joko("idle")
	if lbl_bubble_joko != null and bubble_joko != null:
		lbl_bubble_joko.text = "👔 Mas Ipit, bakso urat satu bungkus ya!"
		bubble_joko.visible = true

	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		sedang_masak_bakso = false
		joko_state = "patroli"
		return

	# 2. Mas Ipit jawab & jalan ke belakang gerobak bikin bakso buat Pak RT!
	if lbl_bubble_ipit != null and bubble_ipit != null:
		lbl_bubble_ipit.text = "Siap Pak RT! Bentar tak racikin~"
		bar_masak_ipit.visible = false
		bubble_ipit.visible = true

	_main_anim_ipit("walk")
	await _jalan_ipit_ke(Vector3(7.15, y_i, -0.45), spd_npc)
	await _jalan_ipit_ke(Vector3(7.15, y_i, -1.82), spd_npc)
	await _jalan_ipit_ke(Vector3(8.65, y_i, -1.82), spd_npc)
	await _putar_ipit_ke(0.0, 0.22)

	_main_anim_ipit("masak")
	if bubble_ipit != null:
		bubble_ipit.visible = true
		bar_masak_ipit.visible = true
		bar_masak_ipit.value = 0.0
	var tw_load = create_tween()
	tw_load.tween_method(func(p: float):
		if bar_masak_ipit != null:
			bar_masak_ipit.value = p
		if lbl_bubble_ipit != null:
			var dots = ".".repeat((int(p / 12.0) % 3) + 1)
			lbl_bubble_ipit.text = "🍜 Bikin bakso Pak RT" + dots + " " + str(int(p)) + "%"
	, 0.0, 100.0, 2.6)
	await tw_load.finished

	if bar_masak_ipit != null:
		bar_masak_ipit.visible = false
	if lbl_bubble_ipit != null:
		lbl_bubble_ipit.text = "Ini Pak RT baksonya, anget-anget! 🍜"
	if lbl_bubble_joko != null:
		lbl_bubble_joko.text = "👔 Makasih banyak Mas Ipit! Mantap nih~"

	await get_tree().create_timer(1.4).timeout

	# 3. Pak RT jalan balik ke jalur jalan & lanjut jalan sampai keluar batas; Mas Ipit balik nyender!
	if bubble_joko != null:
		bubble_joko.visible = false
	_main_anim_joko("walk")
	_jalan_joko_balik_ke_jalan(y_j, spd_npc)

	_main_anim_ipit("walk")
	await _jalan_ipit_ke(Vector3(7.15, y_i, -1.82), spd_npc)
	await _jalan_ipit_ke(Vector3(7.15, y_i, -0.45), spd_npc)
	await _jalan_ipit_ke(pos_ipit_nyender, spd_npc)
	await _putar_ipit_ke(0.0, 0.25)
	_main_anim_ipit("sender")
	sedang_masak_bakso = false
	rudi_dekat_ipit = false

func _jalan_joko_balik_ke_jalan(y_j: float, spd_npc: float):
	await _jalan_joko_ke(Vector3(8.45, y_j, 3.3), spd_npc)
	if is_inside_tree():
		joko_state = "patroli"

func _akhiri_ngobrol_joko():
	joko_mode_ngobrol = false
	joko_berhenti = false
	sedang_ngobrol_joko = false
	if bubble_rudi != null and not ipit_mode_ngobrol:
		bubble_rudi.visible = false

func _buka_interaksi_ipit():
	if sedang_masak_bakso or menu_toko_terbuka:
		return
	ipit_mode_ngobrol = true
	joko_mode_ngobrol = false
	_tampil_pilihan_ipit()

func _tampil_pilihan_ipit():
	if bubble_rudi == null or box_pilihan_rudi == null:
		return
	lbl_bubble_rudi.visible = false
	box_pilihan_rudi.visible = true
	for c in box_pilihan_rudi.get_children():
		c.queue_free()
	_tambah_header_keakraban_rudi("🍜 Mas Ipit", "mas_ipit")
	_tambah_tombol_rudi("🍜 Beli Bakso", Color(1.0, 0.62, 0.22), func():
		if sedang_ngobrol_joko:
			return
		_akhiri_interaksi_ipit()
		_buka_bakso()
	)
	_tambah_tombol_rudi("💬 Ngobrol", Color(0.32, 0.72, 0.98), func():
		if sedang_ngobrol_joko:
			return
		_naikkan_keakraban_npc("mas_ipit", 4)
		var u_r = _ambil_dialog_joko(DIALOG_RUDI_IPIT_NGOBROL, "ri_ngobrol")
		var b_i = _ambil_dialog_joko(DIALOG_IPIT_NGOBROL, "i_ngobrol")
		_jalankan_dialog_rudi_ipit(u_r, b_i, false)
	)
	_tambah_tombol_rudi("🎁 Ngasih", Color(0.28, 0.86, 0.56), func():
		if sedang_ngobrol_joko:
			return
		_tampil_pilihan_kasih_ipit()
	)
	_tambah_tombol_rudi("❓ Bertanya", Color(0.58, 0.48, 0.96), func():
		if sedang_ngobrol_joko:
			return
		_naikkan_keakraban_npc("mas_ipit", 4)
		var u_r = _ambil_dialog_joko(DIALOG_RUDI_IPIT_TANYA, "ri_tanya")
		var b_i = _ambil_dialog_joko(DIALOG_IPIT_TANYA, "i_tanya")
		_jalankan_dialog_rudi_ipit(u_r, b_i, false)
	)
	_tambah_tombol_rudi("📹 Vlog Review Bakso", Color(0.88, 0.22, 0.34), func():
		if sedang_ngobrol_joko:
			return
		_mulai_rekam_vlog("review_bakso")
	)
	_tambah_tombol_rudi("✕ Batal", Color(0.45, 0.48, 0.58), func():
		_akhiri_interaksi_ipit()
	)
	bubble_rudi.visible = true

func _tampil_pilihan_kasih_ipit():
	if bubble_rudi == null or box_pilihan_rudi == null:
		return
	lbl_bubble_rudi.visible = false
	box_pilihan_rudi.visible = true
	for c in box_pilihan_rudi.get_children():
		c.queue_free()

	var tas = root_node.get_node_or_null("TasRudi") if root_node != null else null
	var ada_makanan = false
	if tas != null and "isi_tas" in tas and "KATALOG_ITEM" in tas:
		for id_it in tas.isi_tas.keys():
			var qty = int(tas.isi_tas[id_it])
			if qty <= 0 or not tas.KATALOG_ITEM.has(id_it):
				continue
			var info = tas.KATALOG_ITEM[id_it]
			if info["jenis"] != "stamina":
				continue
			ada_makanan = true
			var nm_it: String = info["nama"]
			var ik_it: String = info["ikon"]
			var item_id_cap: String = id_it
			_tambah_tombol_rudi(ik_it + " " + nm_it + " (x" + str(qty) + ")", info["warna"], func():
				if sedang_ngobrol_joko or int(tas.isi_tas.get(item_id_cap, 0)) <= 0:
					return
				var u_r = "Mas Ipit, ini ada " + nm_it + " buat mas!"
				if PRODUK_IPIT.has(item_id_cap):
					# Produk dari Mas Ipit sendiri -> Mas Ipit kebingungan (item tidak hilang)!
					var b_bingung = _ambil_dialog_joko(DIALOG_IPIT_KASIH_BINGUNG, "i_bingung") % nm_it
					_jalankan_dialog_rudi_ipit(u_r, b_bingung, true)
				else:
					tas.isi_tas[item_id_cap] = int(tas.isi_tas[item_id_cap]) - 1
					if tas.has_method("_update_badge"):
						tas._update_badge()
					_naikkan_keakraban_npc("mas_ipit", 15)
					if root_node != null and root_node.has_method("tambah_subs"):
						root_node.tambah_subs(2)
					if root_node != null and root_node.has_method("simpan_game"):
						root_node.simpan_game()
					var b_senang = _ambil_dialog_joko(DIALOG_IPIT_KASIH_SENANG, "i_kasih") % nm_it
					_jalankan_dialog_rudi_ipit(u_r, b_senang, false)
			)

	if not ada_makanan:
		lbl_bubble_rudi.visible = true
		lbl_bubble_rudi.text = "Tas belum ada makanan!"

	_tambah_tombol_rudi("← Kembali", Color(0.45, 0.52, 0.68), func():
		_tampil_pilihan_ipit()
	)

func _jalankan_dialog_rudi_ipit(ucapan_rudi: String, balasan_ipit: String, bingung: bool = false):
	sedang_ngobrol_joko = true
	if box_pilihan_rudi != null:
		box_pilihan_rudi.visible = false
	if lbl_bubble_rudi != null:
		lbl_bubble_rudi.visible = true
		lbl_bubble_rudi.text = "💬 " + ucapan_rudi
	if bubble_rudi != null:
		bubble_rudi.visible = true

	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree():
		sedang_ngobrol_joko = false
		return

	_sfx("res://assets/audio/sfx_fail.wav" if bingung else "res://assets/audio/sfx_notif.wav")
	if lbl_bubble_ipit != null:
		lbl_bubble_ipit.text = balasan_ipit
	if bar_masak_ipit != null:
		bar_masak_ipit.visible = false
	if bubble_ipit != null:
		bubble_ipit.visible = true

	await get_tree().create_timer(1.25).timeout
	sedang_ngobrol_joko = false
	if ipit_mode_ngobrol and not menu_toko_terbuka and not sedang_masak_bakso:
		_tampil_pilihan_ipit()

func _akhiri_interaksi_ipit():
	ipit_mode_ngobrol = false
	if bubble_rudi != null and not joko_mode_ngobrol:
		bubble_rudi.visible = false

func _buka_rt_joko(_pesan_awal: String = ""):
	ipit_mode_ngobrol = false
	joko_mode_ngobrol = true
	joko_berhenti = true
	if lbl_bubble_joko != null and (not bubble_joko.visible or lbl_bubble_joko.text == ""):
		lbl_bubble_joko.text = "👔 " + _ambil_dialog_joko(DIALOG_JOKO_DEKAT, "dekat")
	if bubble_joko != null:
		bubble_joko.visible = true
	if bubble_rudi != null:
		bubble_rudi.visible = true
	_tampil_pilihan_rudi()

func _buka_warkop():
	menu_toko_terbuka = true
	win_toko.visible = true
	ui_prompt.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true

	lbl_toko_title.text = "☕ WARKOP MBAK YANTI"
	lbl_toko_saldo.text = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
	lbl_toko_status.text = "Beli langsung di warkop lebih hemat 20%! Item masuk ke Tas Backpack."
	for c in box_toko_item.get_children():
		c.queue_free()

	for m in MENU_WARKOP:
		var nm: String = m[0]
		var hrg: int = m[1]
		var desc: String = m[3]
		var id_it: String = m[4]
		_tambah_baris_toko(nm, desc, _fmt_rp(hrg), Color(0.28, 0.90, 0.56), func():
			if root_node == null or root_node.uang < hrg:
				_sfx("res://assets/audio/sfx_fail.wav")
				lbl_toko_status.text = "Saldo belum cukup! Butuh " + _fmt_rp(hrg)
				return
			root_node.tambah_uang(-hrg, "Warkop: " + nm)
			var tas = root_node.get_node_or_null("TasRudi")
			if tas != null and tas.has_method("tambah_item"):
				tas.tambah_item(id_it, 1)
			_sfx("res://assets/audio/sfx_notif.wav")
			lbl_toko_saldo.text = _fmt_rp(root_node.uang)
			lbl_toko_status.text = "Berhasil beli " + nm + "! Sudah masuk ke Tas."
		)

func _buka_techshop():
	menu_toko_terbuka = true
	win_toko.visible = true
	ui_prompt.visible = false
	if player != null and "sedang_tidur" in player:
		player.sedang_tidur = true

	var pc = root_node.get_node_or_null("pc_setup") if root_node != null else null
	lbl_toko_title.text = "💻 RUDITECH STORE"
	lbl_toko_saldo.text = _fmt_rp(root_node.uang) if (root_node != null and "uang" in root_node) else "Rp 0"
	lbl_toko_status.text = "Upgrade gear streaming & beli voucher promosi langsung di toko!"
	for c in box_toko_item.get_children():
		c.queue_free()

	if pc != null and "lv_mic" in pc:
		for g in [
			["Mic Condenser Pro", "mic", pc.lv_mic, "Donasi +25% / Lv", Color(0.25, 0.92, 0.56)],
			["Webcam 4K HDR", "cam", pc.lv_cam, "Subscribers +30% / Lv", Color(1.0, 0.35, 0.68)],
			["Internet Fiber Pro", "net", pc.lv_net, "Penonton +10 / Lv", Color(0.28, 0.82, 1.0)]
		]:
			var nm: String = g[0]
			var jns: String = g[1]
			var lv: int = g[2]
			var ef: String = g[3]
			var wr: Color = g[4]
			var hrg = lv * 45000
			var lbl_btn = "MAX" if lv >= 5 else _fmt_rp(hrg)
			_tambah_baris_toko(nm + " (Lv." + str(lv) + "/5)", ef, lbl_btn, wr, func():
				if lv >= 5:
					return
				if root_node.uang < hrg:
					_sfx("res://assets/audio/sfx_fail.wav")
					lbl_toko_status.text = "Saldo kurang! Butuh " + _fmt_rp(hrg)
					return
				pc._beli_upgrade(jns)
				_buka_techshop()
			)

	_tambah_baris_toko("Voucher Promo Story (+8 Subs)", "Simpan di Tas & pakai kapan saja!", "Rp 15.000", Color(0.82, 0.42, 1.0), func():
		if root_node == null or root_node.uang < 15000:
			_sfx("res://assets/audio/sfx_fail.wav")
			lbl_toko_status.text = "Saldo kurang! Butuh Rp 15.000"
			return
		root_node.tambah_uang(-15000, "RudiTech: Voucher")
		var tas = root_node.get_node_or_null("TasRudi")
		if tas != null and tas.has_method("tambah_item"):
			tas.tambah_item("voucher_promo", 1)
		_sfx("res://assets/audio/sfx_notif.wav")
		lbl_toko_saldo.text = _fmt_rp(root_node.uang)
		lbl_toko_status.text = "Voucher Promo (+8 Subs) masuk ke Tas!"
	)

func _process(delta):
	if player == null:
		return

	# Nyalakan HANYA 1 lampu teras terdekat dengan Rudi saat malam (hemat GPU mobile/web: 1 OmniLight vs 6!)
	if root_node != null and "waktu_menit" in root_node:
		var jam_f = fmod(root_node.waktu_menit / 60.0, 24.0)
		var malam = (jam_f >= 17.5 or jam_f < 6.0)
		var nyala = (malam and di_luar_rumah)
		if not nyala:
			if _status_lampu_jalan != 0 or _lampu_terdekat_aktif != null:
				_status_lampu_jalan = 0
				_lampu_terdekat_aktif = null
				for l in lampu_jalan_list:
					l.visible = false
					l.light_energy = 0.0
		else:
			var terdekat: Light3D = null
			var min_d := INF
			var p_pos = player.global_position
			for l in lampu_jalan_list:
				var d = p_pos.distance_squared_to(l.global_position)
				if d < min_d:
					min_d = d
					terdekat = l
			if terdekat != _lampu_terdekat_aktif or _status_lampu_jalan != 1:
				_status_lampu_jalan = 1
				_lampu_terdekat_aktif = terdekat
				for l in lampu_jalan_list:
					var aktif = (l == terdekat)
					l.visible = aktif
					l.light_energy = 3.2 if aktif else 0.0

	# Kamera luar mengikuti Rudi secara mulus sepanjang & selebar jalan perumahan!
	if di_luar_rumah and cam_luar != null and cam_luar.current:
		var target_cam = Vector3(clamp(player.global_position.x, OFFSET_LUAR.x - 11.0, OFFSET_LUAR.x + 11.0), 0.0, clamp(player.global_position.z, OFFSET_LUAR.z - 0.5, OFFSET_LUAR.z + 6.5)) + Vector3(7.2, 10.2, 11.4)
		cam_luar.global_position = cam_luar.global_position.lerp(target_cam, 6.0 * delta)

	# Update Speech Bubble & Loading Bar melayang di atas kepala Mas Ipit!
	if bubble_ipit != null and mas_ipit != null:
		if di_luar_rumah and cam_luar != null and cam_luar.current and not sedang_transisi:
			var kepala_pos = mas_ipit.global_position + Vector3(0.0, 2.78, 0.0)
			var d_ipit = Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(mas_ipit.global_position.x, mas_ipit.global_position.z))
			if ipit_mode_ngobrol and (d_ipit > 2.8 or sedang_masak_bakso or menu_toko_terbuka):
				_akhiri_interaksi_ipit()
			if not sedang_masak_bakso:
				if d_ipit <= 4.2 and not menu_toko_terbuka:
					if not rudi_dekat_ipit:
						rudi_dekat_ipit = true
						lbl_bubble_ipit.text = DIALOG_IPIT[randi() % DIALOG_IPIT.size()]
						bar_masak_ipit.visible = false
					bubble_ipit.visible = true
				elif d_ipit > 4.7 or menu_toko_terbuka:
					rudi_dekat_ipit = false
					bubble_ipit.visible = false
			if bubble_ipit.visible:
				if not cam_luar.is_position_behind(kepala_pos):
					var scr = cam_luar.unproject_position(kepala_pos)
					bubble_ipit.reset_size()
					bubble_ipit.position = scr - Vector2(bubble_ipit.size.x * 0.5, bubble_ipit.size.y + 8.0)
		else:
			bubble_ipit.visible = false
			rudi_dekat_ipit = false
			if ipit_mode_ngobrol:
				_akhiri_interaksi_ipit()

	# AI Pak RT Joko:
	# - Jalan sampai keluar batas komplek (-17.5 / +17.5) -> menghilang & jeda 35-65 detik (tidak terlalu sering lewat)
	# - Sesekali mampir beli bakso ke gerobak Mas Ipit!
	# - Saat berpapasan (<= 2.25m): tetap jalan sambil menyapa; baru berhenti saat pencet tombol interaksi!
	if rt_joko != null:
		if di_luar_rumah and not sedang_transisi:
			if joko_state == "hilang":
				rt_joko.visible = false
				if anim_joko != null and anim_joko.is_playing():
					anim_joko.pause()
				if bubble_joko != null:
					bubble_joko.visible = false
				if bubble_rudi != null and not ipit_mode_ngobrol:
					bubble_rudi.visible = false
				joko_timer_muncul -= delta
				if joko_timer_muncul <= 0.0:
					# Muncul lagi dari ujung kiri atau kanan secara acak
					joko_patrol_arah = 1 if (randi() % 2 == 0) else -1
					rt_joko.position = Vector3(-17.5 if joko_patrol_arah > 0 else 17.5, 0.12, 3.3)
					rt_joko.rotation.y = PI * 0.5 if joko_patrol_arah > 0 else -PI * 0.5
					rt_joko.visible = true
					# Maksimal 1-2 kali beli bakso saja dalam 1 game!
					joko_mau_bakso = (joko_jumlah_beli_bakso < joko_maks_beli_bakso and randf() < 0.28)
					joko_state = "patroli"
					rudi_dekat_joko = false
			elif joko_state == "beli_bakso":
				rt_joko.visible = true
				if bubble_rudi != null and not ipit_mode_ngobrol:
					bubble_rudi.visible = false
			else:
				rt_joko.visible = true
				var p2 = Vector2(player.global_position.x, player.global_position.z)
				var j2 = Vector2(rt_joko.global_position.x, rt_joko.global_position.z)
				var d_joko = p2.distance_to(j2)

				# Kalau sudah menjauh saat sedang mode ngobrol -> otomatis selesai & Pak RT jalan lagi!
				if joko_mode_ngobrol and d_joko > 2.6 and not sedang_ngobrol_joko:
					_akhiri_ngobrol_joko()

				if joko_mode_ngobrol:
					joko_berhenti = true
					_main_anim_joko("idle")
					var dir_r = player.global_position - rt_joko.global_position
					var rot_r = atan2(dir_r.x, dir_r.z)
					rt_joko.rotation.y = lerp_angle(rt_joko.rotation.y, rot_r, 8.0 * delta)
					if bubble_joko != null:
						bubble_joko.visible = (not menu_toko_terbuka)
					if bubble_rudi != null:
						bubble_rudi.visible = (not menu_toko_terbuka)
				else:
					joko_berhenti = false
					if bubble_rudi != null and not ipit_mode_ngobrol:
						bubble_rudi.visible = false
					# Jalan lurus menyusuri komplek dengan kecepatan sama persis seperti Rudi (2.5)
					_main_anim_joko("walk")
					var spd_joko: float = player.kecepatan if (player != null and "kecepatan" in player) else 2.5
					rt_joko.position.x += float(joko_patrol_arah) * spd_joko * delta
					var target_rot_j = PI * 0.5 if joko_patrol_arah > 0 else -PI * 0.5
					rt_joko.rotation.y = lerp_angle(rt_joko.rotation.y, target_rot_j, 6.0 * delta)

					# Sesekali mampir beli bakso (maks 1-2x per game) pas lewat depan gerobak Mas Ipit!
					if joko_mau_bakso and joko_jumlah_beli_bakso < joko_maks_beli_bakso and ada_bakso and not sedang_masak_bakso and not menu_toko_terbuka and abs(rt_joko.position.x - 8.45) <= 0.35:
						_sekuens_joko_beli_bakso()
					# Sampai keluar batas komplek -> menghilang! Malam jauh lebih sepi (95-160 dtk), siang/sore (45-80 dtk)
					elif (joko_patrol_arah > 0 and rt_joko.position.x >= 17.5) or (joko_patrol_arah < 0 and rt_joko.position.x <= -17.5):
						joko_state = "hilang"
						var jam_skrg = fmod(root_node.waktu_menit / 60.0, 24.0) if (root_node != null and "waktu_menit" in root_node) else 12.0
						var sepi_malam = (jam_skrg >= 19.0 or jam_skrg < 6.0)
						joko_timer_muncul = randf_range(95.0, 160.0) if sepi_malam else randf_range(45.0, 80.0)
						rt_joko.visible = false
						rudi_dekat_joko = false
						if bubble_joko != null:
							bubble_joko.visible = false
					elif d_joko <= 2.25 and not menu_toko_terbuka:
						if not rudi_dekat_joko:
							rudi_dekat_joko = true
							if lbl_bubble_joko != null:
								lbl_bubble_joko.text = "👔 " + _ambil_dialog_joko(DIALOG_JOKO_DEKAT, "dekat")
						if bubble_joko != null:
							bubble_joko.visible = true
					else:
						rudi_dekat_joko = false
						if bubble_joko != null:
							bubble_joko.visible = false

			# Posisikan bubble Pak RT & Rudi secara dinamis (otomatis atas/bawah agar TIDAK PERNAH ketimpa!)
			if cam_luar != null and cam_luar.current:
				var vp_sz = get_viewport().get_visible_rect().size
				var pos_j := Vector2.ZERO
				var sz_j := Vector2.ZERO
				var ada_bj := false
				if bubble_joko != null and bubble_joko.visible:
					var kepala_j = rt_joko.global_position + Vector3(0.0, 2.78, 0.0)
					if not cam_luar.is_position_behind(kepala_j):
						var scr_j = cam_luar.unproject_position(kepala_j)
						bubble_joko.reset_size()
						sz_j = bubble_joko.size
						pos_j = Vector2(
							clamp(scr_j.x - sz_j.x * 0.5, 10.0, max(10.0, vp_sz.x - sz_j.x - 10.0)),
							clamp(scr_j.y - sz_j.y - 10.0, 48.0, max(48.0, vp_sz.y - sz_j.y - 10.0))
						)
						bubble_joko.position = pos_j
						ada_bj = true

				if bubble_rudi != null and bubble_rudi.visible:
					var kepala_r = player.global_position + Vector3(0.0, 1.90, 0.0)
					var kaki_r = player.global_position + Vector3(0.0, -0.95, 0.0)
					if not cam_luar.is_position_behind(kepala_r):
						var scr_r = cam_luar.unproject_position(kepala_r)
						var scr_kaki = cam_luar.unproject_position(kaki_r)
						bubble_rudi.reset_size()
						var sz_r = bubble_rudi.size
						var pos_r = Vector2(
							clamp(scr_r.x - sz_r.x * 0.5, 10.0, max(10.0, vp_sz.x - sz_r.x - 10.0)),
							clamp(scr_r.y - sz_r.y - 10.0, 48.0, max(48.0, vp_sz.y - sz_r.y - 10.0))
						)
						if ada_bj:
							var rect_j = Rect2(pos_j, sz_j).grow(6.0)
							var rect_r = Rect2(pos_r, sz_r)
							if rect_j.intersects(rect_r):
								# Jika bertabrakan, taruh bubble karakter yang lebih bawah di BAWAH kakinya (atau di bawah bubble satunya)!
								if scr_r.y >= pos_j.y + sz_j.y * 0.5:
									# Rudi di bawah Pak RT -> bubble Rudi pindah ke bawah kaki Rudi (bebas ketimpa!)
									pos_r.y = clamp(max(scr_kaki.y + 12.0, pos_j.y + sz_j.y + 12.0), 48.0, max(48.0, vp_sz.y - sz_r.y - 16.0))
								else:
									# Rudi di atas Pak RT -> bubble Rudi naik di atas bubble Pak RT, atau bubble Pak RT turun ke bawah
									var y_atas = pos_j.y - sz_r.y - 12.0
									if y_atas >= 48.0:
										pos_r.y = y_atas
									else:
										var kaki_j = rt_joko.global_position + Vector3(0.0, 0.05, 0.0)
										var scr_kj = cam_luar.unproject_position(kaki_j)
										pos_j.y = clamp(max(scr_kj.y + 12.0, pos_r.y + sz_r.y + 12.0), 48.0, max(48.0, vp_sz.y - sz_j.y - 16.0))
										bubble_joko.position = pos_j
						if ipit_mode_ngobrol and bubble_ipit != null and bubble_ipit.visible:
							var rect_ip = Rect2(bubble_ipit.position, bubble_ipit.size).grow(6.0)
							if rect_ip.intersects(Rect2(pos_r, sz_r)):
								pos_r.y = clamp(max(scr_kaki.y + 12.0, bubble_ipit.position.y + bubble_ipit.size.y + 12.0), 48.0, max(48.0, vp_sz.y - sz_r.y - 16.0))
						bubble_rudi.position = pos_r
		else:
			if bubble_joko != null:
				bubble_joko.visible = false
			if bubble_rudi != null:
				bubble_rudi.visible = false
			rudi_dekat_joko = false
			joko_berhenti = false
			joko_mode_ngobrol = false

	# Update timer Minigame Susun Kalimat Vlog (12 detik per kalimat!)
	if minigame_vlog_aktif:
		if not mg_kunci_input:
			mg_timer -= delta
			if bar_mg_waktu != null:
				bar_mg_waktu.value = max(0.0, mg_timer)
			if mg_timer <= 0.0:
				_cek_kalimat_minigame(true)
		ui_prompt.visible = false
		aksi_prompt_aktif = ""
		return

	if sedang_transisi or menu_toko_terbuka or ("sedang_tidur" in player and player.sedang_tidur):
		ui_prompt.visible = false
		aksi_prompt_aktif = ""
		return

	var pos_p = Vector2(player.global_position.x, player.global_position.z)
	aksi_prompt_aktif = ""

	if not di_luar_rumah:
		if keset_dalam != null:
			var d_k = pos_p.distance_to(Vector2(keset_dalam.global_position.x, keset_dalam.global_position.z))
			if d_k <= JARAK_PINTU:
				aksi_prompt_aktif = "keluar"
				lbl_prompt.text = "[E] Keluar Rumah"
	else:
		if pos_p.distance_to(Vector2(pos_pintu_luar.x, pos_pintu_luar.z)) <= JARAK_TOKO:
			aksi_prompt_aktif = "masuk"
			lbl_prompt.text = "[E] Masuk ke Kamar Rudi"
		elif rt_joko != null and joko_state == "patroli" and not joko_mode_ngobrol and pos_p.distance_to(Vector2(rt_joko.global_position.x, rt_joko.global_position.z)) <= 2.25:
			aksi_prompt_aktif = "rt_joko"
			lbl_prompt.text = "[E] Ngobrol dengan Pak RT Joko"
		elif ada_bakso and not sedang_masak_bakso and not ipit_mode_ngobrol and pos_p.distance_to(Vector2(pos_bakso.x, pos_bakso.z)) <= JARAK_TOKO:
			aksi_prompt_aktif = "bakso"
			lbl_prompt.text = "[E] Ngobrol dengan Mas Ipit"

	ui_prompt.visible = (aksi_prompt_aktif != "")

func _unhandled_input(event):
	if minigame_vlog_aktif and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_BACKSPACE:
			_hapus_kata_minigame()
			get_viewport().set_input_as_handled()
			return
	if player == null or sedang_transisi:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if menu_toko_terbuka:
				_tutup_toko()
			elif aksi_prompt_aktif != "":
				_jalankan_aksi_aktif()
		elif event.keycode == KEY_ESCAPE and menu_toko_terbuka:
			_tutup_toko()
