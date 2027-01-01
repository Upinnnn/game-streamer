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
var _mat_glow_lampu: StandardMaterial3D = null
var _glow_lampu_list: Array[MeshInstance3D] = []
var _glow_lampu_alpha: float = 0.0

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
var _col_joko: CollisionShape3D = null
var anim_joko: AnimationPlayer

# 5 Warga Komplek (patroli bergantian maks 2 aktif sekaligus agar FPS tetap ringan!)
const DATA_WARGA_KOMPLEK = [
	{
		"id": "bambang", "nama": "Pak Bambang (Hansip)", "path": "res://assets/characters/warga_bambang_hansip.glb",
		"z": 1.65, "speed": 1.85,
		"sapa": [
			"Siap Mas Rudi! Komplek RT 04 aman terkendali!",
			"Halo Mas Rudi! Jangan begadang terus ya, jaga kesehatan!",
			"Lapor Mas Rudi, patroli keliling komplek lancar jaya!"
		],
		"balas": [
			"Siap laksanakan Mas Rudi! Kalau ada apa-apa panggil Pak Bambang saja!",
			"Mantap Mas Rudi, nanti malam saya ikut nonton live sambil jaga pos ronda!",
			"Terima kasih Mas Rudi! Semangat terus bikin kontennya!"
		]
	},
	{
		"id": "dinda", "nama": "Mbak Dinda", "path": "res://assets/characters/warga_dinda.glb",
		"z": 5.05, "speed": 2.05,
		"sapa": [
			"Eh Kak Rudi! Live semalam seru banget lho!",
			"Hai Kak Rudi! Kapan nih live lagi, aku selalu nonton!",
			"Halo Kak Rudi, lagi cari angin di luar ya?"
		],
		"balas": [
			"Hehe makasih Kak Rudi! Aku udah subscribe dari awal banget lho!",
			"Nanti aku ajak teman-teman kampus nonton channel Kak Rudi juga ya!",
			"Semangat terus Kak Rudi, semoga cepat tembus 100 ribu subscribers!"
		]
	},
	{
		"id": "nisa", "nama": "Mbak Nisa", "path": "res://assets/characters/warga_nisa.glb",
		"z": 5.85, "speed": 1.95,
		"sapa": [
			"Assalamualaikum Mas Rudi! Lagi santai ya?",
			"Halo Mas Rudi, mau beli bakso Mas Ipit juga?",
			"Sore Mas Rudi! Komplek hari ini adem banget ya."
		],
		"balas": [
			"Waalaikumsalam! Sukses terus ya Mas Rudi channel streaming-nya!",
			"Iya nih, tadi habis belanja sayur sebentar. Semangat terus ya Mas!",
			"Terima kasih sudah nyapa Mas Rudi, ibu-ibu komplek suka lihat vlog-nya!"
		]
	},
	{
		"id": "haji_rahman", "nama": "Pak Haji Rahman", "path": "res://assets/characters/warga_haji_rahman.glb",
		"z": 2.35, "speed": 1.60,
		"sapa": [
			"Assalamualaikum Nak Rudi, sehat selalu ya!",
			"Halo Nak Rudi, semangat berkarya yang bermanfaat ya!",
			"MasyaAllah, anak muda komplek kita makin sukses aja!"
		],
		"balas": [
			"Alhamdulillah, bapak selalu doakan rezeki Nak Rudi makin berkah!",
			"Jangan lupa istirahat dan jaga ibadah di sela-sela live ya Nak!",
			"Warga sini bangga punya anak muda kreatif seperti kamu, Nak Rudi."
		]
	}
]
var warga_list: Array = []
var bubble_warga: PanelContainer
var lbl_bubble_warga: Label
var _warga_terdekat_idx: int = -1
var _warga_sapa_hari: Dictionary = {}
var _interaksi_harian: Dictionary = {} # key "npc_id:aksi" -> hari terakhir (anti-spam)
var _warga_spawn_timer: float = 2.0
var warga_mode_ngobrol: bool = false
var _warga_ngobrol_target: String = "" # "warga_0".."warga_3" atau "ojol"
var _sedang_dialog_warga: bool = false

# Profil Sifat, Kepribadian & Tingkat Kesulitan Berteman untuk SEMUA 7 NPC!
const KEPRIBADIAN_NPC = {
	"mas_ipit": {
		"nama": "Mas Ipit", "sifat": "Ramah & Humoris", "kesulitan": "Mudah",
		"warna": Color(0.32, 0.90, 0.52),
		"mult_sapa": 1.25, "mult_tanya": 1.20, "mult_hadiah": 1.20,
		"favorit": ["kopi_susu", "nasi_goreng", "energy_rgb"],
		"tidak_suka": [], "jam_ramah": [],
		"dingin": []
	},
	"dinda": {
		"nama": "Mbak Dinda", "sifat": "Ekstrovert & Fans Berat", "kesulitan": "Mudah",
		"warna": Color(0.32, 0.90, 0.52),
		"mult_sapa": 1.35, "mult_tanya": 1.30, "mult_hadiah": 1.25,
		"favorit": ["es_teh_ipit", "energy_rgb", "kopi_susu"],
		"tidak_suka": ["bakso_urat"], "jam_ramah": [15, 22],
		"dingin": []
	},
	"dedi": {
		"nama": "Bang Dedi (Ojol)", "sifat": "Sibuk & Santai", "kesulitan": "Sedang",
		"warna": Color(1.0, 0.85, 0.32),
		"mult_sapa": 0.95, "mult_tanya": 0.75, "mult_hadiah": 1.10,
		"favorit": ["energy_rgb", "es_teh_ipit", "kopi_susu"],
		"tidak_suka": ["mie_instan"], "jam_ramah": [11, 20],
		"dingin": []
	},
	"rt_joko": {
		"nama": "Pak RT Joko", "sifat": "Wibawa & Formal", "kesulitan": "Sedang",
		"warna": Color(1.0, 0.85, 0.32),
		"mult_sapa": 0.85, "mult_tanya": 1.00, "mult_hadiah": 0.95,
		"favorit": ["bakso_urat", "nasi_goreng", "kopi_susu"],
		"tidak_suka": ["energy_rgb"], "jam_ramah": [7, 17],
		"dingin": []
	},
	"nisa": {
		"nama": "Mbak Nisa", "sifat": "Pemalu & Hati-hati", "kesulitan": "Sulit",
		"warna": Color(1.0, 0.56, 0.24),
		"mult_sapa": 0.65, "mult_tanya": 0.55, "mult_hadiah": 0.80,
		"favorit": ["mie_ayam_bakso", "es_teh_ipit", "bakso_biasa"],
		"tidak_suka": ["energy_rgb"], "jam_ramah": [8, 16],
		"dingin": [
			"Eh... iya, halo Mas Rudi. Maaf saya agak sungkan, baru kenal soalnya.",
			"Oh, halo Mas... maaf ya saya lagi agak buru-buru pulang.",
			"Iya Mas Rudi, baik kok. Permisi dulu ya..."
		]
	},
	"bambang": {
		"nama": "Pak Bambang (Hansip)", "sifat": "Disiplin & Curigaan", "kesulitan": "Sulit",
		"warna": Color(1.0, 0.56, 0.24),
		"mult_sapa": 0.55, "mult_tanya": 0.50, "mult_hadiah": 0.85,
		"favorit": ["kopi_susu", "nasi_goreng", "bakso_urat"],
		"tidak_suka": ["es_teh_ipit"], "jam_ramah": [17, 5],
		"dingin": [
			"Hmm... Mas Rudi ya? Saya lagi tugas patroli, jangan mengganggu dulu.",
			"Keamanan komplek urusan serius Mas, tidak sempat ngobrol lama.",
			"Kalau nggak ada laporan darurat, nanti saja ya Mas. Saya harus keliling."
		]
	},
	"haji_rahman": {
		"nama": "Pak Haji Rahman", "sifat": "Bijak & Selektif", "kesulitan": "Sangat Sulit",
		"warna": Color(0.98, 0.34, 0.38),
		"mult_sapa": 0.45, "mult_tanya": 0.65, "mult_hadiah": 0.65,
		"favorit": ["bakso_biasa", "nasi_goreng", "es_teh_ipit"],
		"tidak_suka": ["energy_rgb"], "jam_ramah": [6, 16],
		"dingin": [
			"Waalaikumsalam, Nak. Bapak belum terlalu kenal dekat, jaga sikap ya di komplek.",
			"Anak muda zaman sekarang sering lupa waktu. Buktikan dulu keseriusanmu, Nak.",
			"Terima kasih sudah menyapa, tapi bapak masih mengamati kesopananmu dulu ya."
		]
	}
}

# Bang Dedi (Ojol naik Motor Ojek Paket + sesekali ambil orderan di Gerobak Bakso Mas Ipit!)
var ojol_root: Node3D
var ojol_anim: AnimationPlayer
var ojol_roda_depan: Node3D
var ojol_roda_belakang: Node3D
var _ojol_prev_pos: Vector3 = Vector3.ZERO
var _col_ojol: CollisionShape3D = null
var ojol_state: String = "hilang" # "hilang", "lewat", "ambil_bakso"
var ojol_arah: int = 1
var ojol_speed_cur: float = 5.0
var ojol_klakson_cd: float = 0.0
var ojol_timer: float = 6.0
var ojol_ambil_bakso: bool = false
var ojol_teks: String = ""
var ojol_teks_timer: float = 0.0
var bubble_ojol: PanelContainer
var lbl_bubble_ojol: Label
const DIALOG_TANYA_WARGA = {
	"bambang": [
		["Pak Bambang, komplek aman kan malam ini?", "Aman terkendali Mas Rudi! Saya keliling tiap jam biar warga tenang!"],
		["Pak Bambang suka nonton live streaming nggak?", "Suka dong Mas! Sambil jaga pos ronda, channel Mas Rudi bikin melek!"]
	],
	"dinda": [
		["Mbak Dinda paling suka konten live aku yang mana?", "Yang main game horor Kak Rudi! Seru banget pas Kak Rudi kaget haha!"],
		["Mbak Dinda kuliah jurusan apa nih?", "Desain Komunikasi Visual Kak! Kapan-kapan aku bantu bikin thumbnail ya!"]
	],
	"nisa": [
		["Mbak Nisa, di komplek ini paling enak jajan apa ya?", "Bakso urat Mas Ipit dong Mas Rudi, kuahnya gurih banget bikin nagih!"],
		["Ibu-ibu komplek sering nonton vlog aku nggak Mbak?", "Sering banget Mas! Kemarin aja di grup WA komplek pada muji vlog Mas Rudi!"]
	],
	"haji_rahman": [
		["Pak Haji, minta tips sukses dong buat anak muda!", "Kuncinya jujur, konsisten, dan jangan lupa berdoa sebelum mulai live ya Nak Rudi!"],
		["Pak Haji sehat terus ya, rajin jalan pagi sore!", "Alhamdulillah Nak Rudi, jalan kaki keliling komplek bikin badan tetap bugar!"]
	],
	"dedi": [
		["Bang Dedi, hari ini orderan GoMakan rame nggak?", "Alhamdulillah gacor Mas Rudi! Paling banyak orderan dari bakso Mas Ipit nih!"],
		["Bang Dedi hati-hati di jalan ya, sering ngebut nggak?", "Santai Mas Rudi, keselamatan nomor satu! Kalau ada orang di depan pasti saya rem!"]
	]
}
const ORDERAN_OJOL = [
	["Bu Sari (Blok B)", "2 Bakso Urat + 1 Es Teh"],
	["Mas Andre (Blok C)", "1 Mie Ayam Bakso Komplit"],
	["Mbak Rina (Blok A)", "2 Bakso Biasa + Sambal Banyak"],
	["Pak Slamet (Blok D)", "1 Bakso Urat Jumbo + 1 Es Teh"]
]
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
		_pasang_kolisi_npc(mas_ipit, 0.25, 1.5)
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
		_col_joko = _pasang_kolisi_npc(rt_joko, 0.25, 1.5)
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
	_siapkan_warga_komplek(world)
	_siapkan_ojol_dedi(world)
	_haluskan_visual_komplek(world)
	mobil_lewat = world.get_node_or_null("MobilPutih") as Node3D

	# Matikan 6 OmniLight3D berat (0 lampu dinamis malam!) & ganti dengan 6 glow cahaya hangat statis di jalan (additive unshaded)
	lampu_jalan_list.clear()
	bohlam_jalan_list.clear()
	_glow_lampu_list.clear()
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 0.90, 0.62, 1.0), Color(1.0, 0.78, 0.40, 0.42), Color(1.0, 0.68, 0.25, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)
	gtex.width = 128
	gtex.height = 128
	_mat_glow_lampu = StandardMaterial3D.new()
	_mat_glow_lampu.albedo_texture = gtex
	_mat_glow_lampu.albedo_color = Color(1.0, 0.80, 0.42, 0.0)
	_mat_glow_lampu.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_glow_lampu.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_glow_lampu.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mat_glow_lampu.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_mat_glow_lampu.cull_mode = BaseMaterial3D.CULL_DISABLED

	for child in world.get_children():
		if child is Light3D and child.name.begins_with("LampuRumah"):
			child.light_energy = 0.0
			child.visible = false
			lampu_jalan_list.append(child)
			var is_bakso = (child.name == "LampuRumahBakso")
			var pm := PlaneMesh.new()
			pm.size = Vector2(8.5, 8.5) if is_bakso else Vector2(11.5, 10.5)
			var mi := MeshInstance3D.new()
			mi.name = "Glow" + child.name
			mi.mesh = pm
			mi.material_override = _mat_glow_lampu
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var gz = (child.position.z + 2.2) if child.position.z < 4.0 else (child.position.z - 2.4)
			mi.position = Vector3(child.position.x, 0.132, clamp(gz, 0.0, 8.0))
			mi.visible = false
			world.add_child(mi)
			_glow_lampu_list.append(mi)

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
			if m.mesh != null:
				for si in range(m.mesh.get_surface_count()):
					var mat = m.get_active_material(si)
					if mat is StandardMaterial3D:
						mat.normal_enabled = false
						mat.roughness = max(mat.roughness, 0.72)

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

func _haluskan_visual_komplek(world: Node3D):
	if world == null:
		return
	# 1. Haluskan material bangunan/pagar/prop (Anisotropic + matte hangat + lepas normal map kasar)
	for m in world.find_children("*", "MeshInstance3D", true, false):
		if m.name == "BlobShadow" or m.name.begins_with("Glow") or m.name.begins_with("AoStrip"):
			continue
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if m.mesh != null:
			for si in range(m.mesh.get_surface_count()):
				var mat = m.get_active_material(si)
				if mat is StandardMaterial3D:
					mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					mat.normal_enabled = false
					mat.roughness = max(mat.roughness, 0.78)
					mat.metallic = min(mat.metallic, 0.12)

	# 2. Tambah 2 strip Ambient Occlusion (AO) lembut di sepanjang pertemuan tembok/pagar dengan jalan (0 shadow real-time!)
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.06, 0.05, 0.10, 0.34), Color(0.06, 0.05, 0.10, 0.12), Color(0.06, 0.05, 0.10, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_LINEAR
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	gtex.width = 16
	gtex.height = 64
	var mat_ao := StandardMaterial3D.new()
	mat_ao.albedo_texture = gtex
	mat_ao.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_ao.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_ao.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat_ao.cull_mode = BaseMaterial3D.CULL_DISABLED

	for cfg_ao in [
		["AoStripAtas", Vector3(0.0, 0.126, -1.85), 0.0],
		["AoStripBawah", Vector3(0.0, 0.126, 10.05), PI]
	]:
		var pm := PlaneMesh.new()
		pm.size = Vector2(52.0, 1.45)
		var mi := MeshInstance3D.new()
		mi.name = cfg_ao[0]
		mi.mesh = pm
		mi.material_override = mat_ao
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = cfg_ao[1]
		mi.rotation.y = cfg_ao[2]
		world.add_child(mi)

	# 3. Tambah bayangan kontak lembut (blob shadow) di bawah Gerobak Bakso & Sepeda Balap
	var grb = world.get_node_or_null("GerobakBakso") as Node3D
	if grb != null:
		_pasang_blob_shadow(grb, 2.05)
	var mtr = world.get_node_or_null("MotorMerah") as Node3D
	if mtr != null:
		_pasang_blob_shadow(mtr, 1.35)

func _pasang_kolisi_npc(parent_n: Node3D, radius: float = 0.25, tinggi: float = 1.5) -> CollisionShape3D:
	if parent_n == null:
		return null
	var body = parent_n.get_node_or_null("NpcBody") as AnimatableBody3D
	if body != null:
		return body.get_node_or_null("NpcCol") as CollisionShape3D
	body = AnimatableBody3D.new()
	body.name = "NpcBody"
	body.sync_to_physics = false
	var col = CollisionShape3D.new()
	col.name = "NpcCol"
	var shp = CylinderShape3D.new()
	shp.radius = radius
	shp.height = tinggi
	col.shape = shp
	col.position = Vector3(0.0, tinggi * 0.5, 0.0)
	body.add_child(col)
	parent_n.add_child(body)
	return col

func _siapkan_warga_komplek(_world: Node3D):
	warga_list.clear()
	for cfg in DATA_WARGA_KOMPLEK:
		warga_list.append({
			"cfg": cfg,
			"node": null,
			"anim": null,
			"col": null,
			"aktif": false,
			"arah": 1,
			"pause_timer": 0.0,
			"cooldown": randf_range(3.0, 14.0),
			"dekat": false,
			"minggir_ojol": false,
			"teks": ""
		})
	_warga_spawn_timer = 1.8

func _pastikan_node_warga(w: Dictionary) -> Node3D:
	if w["node"] != null and is_instance_valid(w["node"]):
		return w["node"]
	if komplek_luar == null:
		return null
	var cfg: Dictionary = w["cfg"]
	var sc = load(str(cfg["path"]))
	if sc == null:
		return null
	var n = sc.instantiate() as Node3D
	if n == null:
		return null
	n.name = "Warga_" + str(cfg["id"])
	n.scale = Vector3(1.42, 1.42, 1.42)
	n.visible = false
	komplek_luar.add_child(n)
	_optimasi_mesh_karakter(n)
	_pasang_blob_shadow(n, 0.85)
	var col = _pasang_kolisi_npc(n, 0.25, 1.5)
	if col != null:
		col.disabled = true
	var ap = n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		for anm in ["Idle", "Walk", "Wave"]:
			if ap.has_animation(anm):
				ap.get_animation(anm).loop_mode = Animation.LOOP_LINEAR
	w["node"] = n
	w["anim"] = ap
	w["col"] = col
	return n

func _akhiri_ngobrol_warga():
	warga_mode_ngobrol = false
	_warga_ngobrol_target = ""
	_sedang_dialog_warga = false
	if bubble_rudi != null and not joko_mode_ngobrol and not ipit_mode_ngobrol:
		bubble_rudi.visible = false

func _buka_ngobrol_warga(target_key: String):
	if menu_toko_terbuka or _sedang_dialog_warga:
		return
	ipit_mode_ngobrol = false
	joko_mode_ngobrol = false
	joko_berhenti = false
	warga_mode_ngobrol = true
	_warga_ngobrol_target = target_key
	if target_key.begins_with("warga_"):
		var idx = int(target_key.substr(6))
		if idx >= 0 and idx < warga_list.size():
			var w: Dictionary = warga_list[idx]
			w["pause_timer"] = 99.0
			var ap = w["anim"] as AnimationPlayer
			if ap != null and ap.has_animation("Idle"):
				ap.play("Idle", 0.2)
	_tampil_pilihan_warga()

func _info_target_warga() -> Dictionary:
	if _warga_ngobrol_target == "ojol":
		return {"id": "dedi", "nama": "🛵 Bang Dedi (Ojol)", "nama_pendek": "Bang Dedi", "node": ojol_root}
	elif _warga_ngobrol_target.begins_with("warga_"):
		var idx = int(_warga_ngobrol_target.substr(6))
		if idx >= 0 and idx < warga_list.size():
			var cfg: Dictionary = warga_list[idx]["cfg"]
			return {"id": str(cfg["id"]), "nama": "🧑 " + str(cfg["nama"]), "nama_pendek": str(cfg["nama"]), "node": warga_list[idx]["node"], "idx": idx, "cfg": cfg}
	return {}

func _set_teks_target_warga(teks: String, durasi: float = 4.0):
	if _warga_ngobrol_target == "ojol":
		ojol_teks = "Bang Dedi (Ojol): \"" + teks + "\""
		ojol_teks_timer = durasi
	elif _warga_ngobrol_target.begins_with("warga_"):
		var idx = int(_warga_ngobrol_target.substr(6))
		if idx >= 0 and idx < warga_list.size():
			var cfg: Dictionary = warga_list[idx]["cfg"]
			warga_list[idx]["teks"] = str(cfg["nama"]) + ": \"" + teks + "\""
			warga_list[idx]["pause_timer"] = max(durasi, 4.0)

func _jalankan_dialog_rudi_warga(ucapan_rudi: String, balasan_npc: String, bonus_subs: int = 0):
	if _sedang_dialog_warga:
		return
	_sedang_dialog_warga = true
	if box_pilihan_rudi != null:
		box_pilihan_rudi.visible = false
	if lbl_bubble_rudi != null and bubble_rudi != null:
		lbl_bubble_rudi.text = "🧑 Rudi: \"" + ucapan_rudi + "\""
		lbl_bubble_rudi.visible = true
		bubble_rudi.visible = true
	_sfx("res://assets/audio/sfx_notif.wav")
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree() or not warga_mode_ngobrol:
		_sedang_dialog_warga = false
		return
	_set_teks_target_warga(balasan_npc, 4.5)
	if _warga_ngobrol_target.begins_with("warga_"):
		var idx = int(_warga_ngobrol_target.substr(6))
		if idx >= 0 and idx < warga_list.size():
			var ap = warga_list[idx]["anim"] as AnimationPlayer
			if ap != null and ap.has_animation("Wave"):
				ap.play("Wave", 0.2)
	if bonus_subs > 0 and root_node != null and root_node.has_method("tambah_subs"):
		root_node.tambah_subs(bonus_subs)
	await get_tree().create_timer(2.4).timeout
	_sedang_dialog_warga = false
	if is_inside_tree() and warga_mode_ngobrol:
		_tampil_pilihan_warga()

func _tampil_pilihan_warga():
	if bubble_rudi == null or box_pilihan_rudi == null:
		return
	var info = _info_target_warga()
	if info.is_empty():
		_akhiri_ngobrol_warga()
		return
	var wid: String = info["id"]
	var nm_penuh: String = info["nama"]
	var nm_pendek: String = info["nama_pendek"]

	lbl_bubble_rudi.visible = false
	box_pilihan_rudi.visible = true
	for c in box_pilihan_rudi.get_children():
		c.queue_free()

	_tambah_header_keakraban_rudi(nm_penuh, wid)
	_tambah_tombol_rudi("👋 Menyapa", Color(0.28, 0.72, 0.98), func():
		if _sedang_dialog_warga:
			return
		var res = _hitung_poin_keakraban(wid, "sapa")
		_naikkan_keakraban_npc(wid, int(res["poin"]))
		var lv_now = root_node.get_level_keakraban(wid) if (root_node != null and root_node.has_method("get_level_keakraban")) else 1
		var prof: Dictionary = KEPRIBADIAN_NPC.get(wid, {})
		var dingin_arr: Array = prof.get("dingin", [])
		var balas := "Halo Mas Rudi! Semangat terus ya bikin kontennya!"
		if lv_now == 1 and dingin_arr.size() > 0:
			balas = str(dingin_arr[randi() % dingin_arr.size()])
		elif info.has("cfg"):
			var arr: Array = info["cfg"]["balas"]
			balas = str(arr[randi() % arr.size()])
		else:
			var arr_o = [
				"Siap Mas Rudi! Kalau laper tinggal order GoMakan, langsung gas!",
				"Halo Mas Rudi! Semangat terus live streaming-nya ya!",
				"Mantap Mas Rudi! Jangan lupa kasih bintang 5 kalau saya yang nganter hehe!"
			]
			balas = str(arr_o[randi() % arr_o.size()])
		var hari_skrg = root_node.hari if (root_node != null and "hari" in root_node) else 1
		var sub_b := 0
		if int(_warga_sapa_hari.get(wid, -1)) != hari_skrg:
			_warga_sapa_hari[wid] = hari_skrg
			sub_b = 1 if lv_now == 1 else (2 if lv_now == 2 else 3)
			var tag_jam = " (Jam Ramah!)" if res["bonus_jam"] else ""
			_tampil_toast("🤝 " + nm_pendek + " (+" + str(res["poin"]) + " Akrab" + tag_jam + ", +" + str(sub_b) + " Subs)", 2.6)
		_jalankan_dialog_rudi_warga("Halo " + nm_pendek + "! Apa kabar hari ini?", balas, sub_b)
	)
	_tambah_tombol_rudi("❓ Bertanya", Color(0.58, 0.48, 0.96), func():
		if _sedang_dialog_warga:
			return
		var res = _hitung_poin_keakraban(wid, "tanya")
		_naikkan_keakraban_npc(wid, int(res["poin"]))
		var lv_now = root_node.get_level_keakraban(wid) if (root_node != null and root_node.has_method("get_level_keakraban")) else 1
		var prof: Dictionary = KEPRIBADIAN_NPC.get(wid, {})
		var dingin_arr: Array = prof.get("dingin", [])
		var qa_list: Array = DIALOG_TANYA_WARGA.get(wid, [["Gimana suasana komplek hari ini?", "Komplek kita selalu ramai dan nyaman Mas Rudi!"]])
		var qa: Array = qa_list[randi() % qa_list.size()]
		var jawab = str(qa[1])
		if lv_now == 1 and dingin_arr.size() > 0 and randf() < 0.45:
			jawab = str(dingin_arr[randi() % dingin_arr.size()])
		_jalankan_dialog_rudi_warga(str(qa[0]), jawab, 0)
	)
	_tambah_tombol_rudi("🎁 Beri Makanan", Color(0.28, 0.86, 0.56), func():
		if _sedang_dialog_warga:
			return
		_tampil_pilihan_kasih_warga()
	)
	_tambah_tombol_rudi("✕ Pamit", Color(0.45, 0.48, 0.58), func():
		if _warga_ngobrol_target.begins_with("warga_"):
			var idx = int(_warga_ngobrol_target.substr(6))
			if idx >= 0 and idx < warga_list.size():
				warga_list[idx]["pause_timer"] = 0.2
		_akhiri_ngobrol_warga()
	)
	bubble_rudi.visible = true

func _tampil_pilihan_kasih_warga():
	if bubble_rudi == null or box_pilihan_rudi == null:
		return
	var info = _info_target_warga()
	if info.is_empty():
		_akhiri_ngobrol_warga()
		return
	var wid: String = info["id"]
	var nm_pendek: String = info["nama_pendek"]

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
			var it_info = tas.KATALOG_ITEM[id_it]
			if it_info["jenis"] != "stamina":
				continue
			ada_makanan = true
			var nm_it: String = it_info["nama"]
			var ik_it: String = it_info["ikon"]
			var item_id_cap: String = id_it
			_tambah_tombol_rudi(ik_it + " " + nm_it + " (x" + str(qty) + ")", it_info["warna"], func():
				if _sedang_dialog_warga or int(tas.isi_tas.get(item_id_cap, 0)) <= 0:
					return
				tas.isi_tas[item_id_cap] = int(tas.isi_tas[item_id_cap]) - 1
				if tas.has_method("_update_badge"):
					tas._update_badge()
				var res = _hitung_poin_keakraban(wid, "hadiah", item_id_cap)
				var pts: int = int(res["poin"])
				_naikkan_keakraban_npc(wid, pts)
				if res["status"] == "favorit":
					_tampil_toast("💖 FAVORIT " + nm_pendek + "! (+" + str(pts) + " Akrab, +4 Subs)", 3.2)
					_jalankan_dialog_rudi_warga(
						nm_pendek + ", ini ada " + nm_it + " spesial buat kamu!",
						"WAH! " + nm_it + " ini favorit saya banget Mas Rudi! Makasih banyak ya, saya langsung bantu promo channel Mas Rudi! (+4 Subs!)",
						4
					)
				elif res["status"] == "tidak_suka":
					_tampil_toast("😅 " + nm_pendek + " kurang suka " + nm_it + " (" + str(pts) + " Akrab)", 3.0)
					_jalankan_dialog_rudi_warga(
						nm_pendek + ", ini ada " + nm_it + " buat kamu!",
						"Aduh maaf Mas Rudi, sebenarnya saya kurang cocok sama " + nm_it + "... tapi makasih ya niat baiknya.",
						0
					)
				else:
					_tampil_toast("🎁 " + nm_pendek + " senang! (+" + str(pts) + " Akrab, +2 Subs)", 2.8)
					_jalankan_dialog_rudi_warga(
						nm_pendek + ", ini ada " + nm_it + " buat kamu!",
						"Wah makasih banyak Mas Rudi dikasih " + nm_it + "! Baik banget, semoga channel-nya makin rame ya! (+2 Subs!)",
						2
					)
			)
	if not ada_makanan:
		var l_kosong = Label.new()
		l_kosong.text = "Tas kosong! Beli makanan dulu di Mas Ipit / GoMakan."
		l_kosong.autowrap_mode = TextServer.AUTOWRAP_WORD
		l_kosong.custom_minimum_size = Vector2(210, 0)
		l_kosong.add_theme_font_size_override("font_size", 11)
		l_kosong.add_theme_color_override("font_color", Color(0.85, 0.78, 0.65))
		box_pilihan_rudi.add_child(l_kosong)
	_tambah_tombol_rudi("← Kembali", Color(0.45, 0.48, 0.58), func():
		_tampil_pilihan_warga()
	)
	bubble_rudi.visible = true

func _sapa_warga(idx: int):
	_buka_ngobrol_warga("warga_" + str(idx))

func _update_warga_komplek(delta: float):
	_warga_terdekat_idx = -1
	if warga_list.is_empty():
		return
	if not di_luar_rumah or sedang_transisi or komplek_luar == null:
		if bubble_warga != null:
			bubble_warga.visible = false
		for w in warga_list:
			if w["node"] != null and is_instance_valid(w["node"]):
				w["node"].visible = false
			if w["col"] != null and is_instance_valid(w["col"]):
				w["col"].disabled = true
			if w["anim"] != null and is_instance_valid(w["anim"]) and w["anim"].is_playing():
				w["anim"].pause()
		return

	# Hitung berapa warga yang sedang aktif (maksimal 2 sekaligus agar komplek ramai & tetap lancar!)
	var aktif_cnt := 0
	for w in warga_list:
		if w["aktif"]:
			aktif_cnt += 1

	_warga_spawn_timer -= delta
	if aktif_cnt < 2 and _warga_spawn_timer <= 0.0:
		var jam_now := 12.0
		if root_node != null and "waktu_menit" in root_node:
			jam_now = fmod(root_node.waktu_menit / 60.0, 24.0)
		var kandidat: Array = []
		for i in range(warga_list.size()):
			if warga_list[i]["aktif"]:
				continue
			# Pak Bambang (Hansip) hanya patroli sore ke malam (16:30 - 05:30)!
			if str(warga_list[i]["cfg"]["id"]) == "bambang" and not (jam_now >= 16.5 or jam_now < 5.5):
				continue
			kandidat.append(i)
		if kandidat.size() > 0:
			var pick = kandidat[randi() % kandidat.size()]
			var w: Dictionary = warga_list[pick]
			var n = _pastikan_node_warga(w)
			if n != null:
				var cfg: Dictionary = w["cfg"]
				w["arah"] = 1 if (randi() % 2 == 0) else -1
				n.position = Vector3(-17.5 if w["arah"] > 0 else 17.5, 0.12, float(cfg["z"]))
				n.rotation.y = PI * 0.5 if w["arah"] > 0 else -PI * 0.5
				n.visible = true
				if w["col"] != null:
					w["col"].disabled = false
				if w["anim"] != null and w["anim"].has_animation("Walk"):
					w["anim"].play("Walk", 0.2)
				w["aktif"] = true
				w["pause_timer"] = 0.0
				w["dekat"] = false
				w["teks"] = ""
				_warga_spawn_timer = randf_range(9.0, 18.0)

	var p2 = Vector2(player.global_position.x, player.global_position.z)
	var best_idx := -1
	var best_dist := 2.45
	var show_bubble_idx := -1
	var show_bubble_dist := 3.0

	for i in range(warga_list.size()):
		var w: Dictionary = warga_list[i]
		if not w["aktif"] or w["node"] == null or not is_instance_valid(w["node"]):
			continue
		var n = w["node"] as Node3D
		var cfg: Dictionary = w["cfg"]
		var ap = w["anim"] as AnimationPlayer
		n.visible = true
		if w["col"] != null and w["col"].disabled:
			w["col"].disabled = false

		var w2 = Vector2(n.global_position.x, n.global_position.z)
		var dist = p2.distance_to(w2)
		var sedang_ngobrol_ini = (warga_mode_ngobrol and _warga_ngobrol_target == "warga_" + str(i))

		if sedang_ngobrol_ini:
			# Tetap diam menghadap Rudi selama menu interaksi belum ditutup!
			w["pause_timer"] = max(float(w["pause_timer"]), 0.5)
			var dir = player.global_position - n.global_position
			n.rotation.y = lerp_angle(n.rotation.y, atan2(dir.x, dir.z), 8.0 * delta)
			if ap != null and ap.has_animation("Idle") and ap.current_animation != "Wave" and ap.current_animation != "Idle":
				ap.play("Idle", 0.2)
		elif w["pause_timer"] > 0.0:
			w["pause_timer"] -= delta
			if not w.get("minggir_ojol", false):
				var dir = player.global_position - n.global_position
				n.rotation.y = lerp_angle(n.rotation.y, atan2(dir.x, dir.z), 7.0 * delta)
			if w["pause_timer"] <= 0.0:
				n.rotation.y = PI * 0.5 if w["arah"] > 0 else -PI * 0.5
				if ap != null and ap.has_animation("Walk"):
					ap.play("Walk", 0.2)
		else:
			n.position.x += float(w["arah"]) * float(cfg["speed"]) * delta
			n.rotation.y = PI * 0.5 if w["arah"] > 0 else -PI * 0.5
			if ap != null and ap.has_animation("Walk") and (ap.current_animation != "Walk" or not ap.is_playing()):
				ap.play("Walk", 0.2)
			if (w["arah"] > 0 and n.position.x > 18.0) or (w["arah"] < 0 and n.position.x < -18.0):
				w["aktif"] = false
				n.visible = false
				if w["col"] != null:
					w["col"].disabled = true
				if ap != null and ap.is_playing():
					ap.pause()
				continue

		if sedang_ngobrol_ini:
			show_bubble_idx = i
			show_bubble_dist = -1.0
		elif dist <= 2.75:
			if not w["dekat"]:
				w["dekat"] = true
				if w["pause_timer"] <= 0.0:
					var sapa_arr: Array = cfg["sapa"]
					w["teks"] = str(cfg["nama"]) + ": \"" + str(sapa_arr[randi() % sapa_arr.size()]) + "\""
			if dist < show_bubble_dist:
				show_bubble_dist = dist
				show_bubble_idx = i
		else:
			w["dekat"] = false
			if (w["pause_timer"] > 0.0 or w.get("minggir_ojol", false)) and dist < 8.5 and show_bubble_idx == -1:
				show_bubble_idx = i

		if dist < best_dist:
			best_dist = dist
			best_idx = i

	_warga_terdekat_idx = best_idx

	if bubble_warga != null:
		if show_bubble_idx != -1 and cam_luar != null and cam_luar.current:
			var ws: Dictionary = warga_list[show_bubble_idx]
			var ns = ws["node"] as Node3D
			var kepala = ns.global_position + Vector3(0.0, 2.75, 0.0)
			if not cam_luar.is_position_behind(kepala) and str(ws["teks"]) != "":
				lbl_bubble_warga.text = str(ws["teks"])
				bubble_warga.visible = true
				var scr = cam_luar.unproject_position(kepala)
				var vp_sz = get_viewport().get_visible_rect().size
				bubble_warga.reset_size()
				var sz = bubble_warga.size
				bubble_warga.position = Vector2(
					clamp(scr.x - sz.x * 0.5, 10.0, max(10.0, vp_sz.x - sz.x - 10.0)),
					clamp(scr.y - sz.y - 10.0, 48.0, max(48.0, vp_sz.y - sz.y - 10.0))
				)
			else:
				bubble_warga.visible = false
		else:
			bubble_warga.visible = false

func _siapkan_ojol_dedi(_world: Node3D):
	ojol_root = null
	ojol_anim = null
	_col_ojol = null
	ojol_state = "hilang"
	ojol_timer = randf_range(18.0, 30.0)
	ojol_teks = ""
	ojol_teks_timer = 0.0

func _pastikan_node_ojol() -> Node3D:
	if ojol_root != null and is_instance_valid(ojol_root):
		return ojol_root
	if komplek_luar == null:
		return null
	var sc_motor = load("res://assets/ext_komplek/motor_ojek_paket.glb")
	var sc_dedi = load("res://assets/characters/warga_dedi_ojol.glb")
	if sc_motor == null or sc_dedi == null:
		return null
	ojol_root = Node3D.new()
	ojol_root.name = "OjolDediMotor"
	ojol_root.scale = Vector3(1.42, 1.42, 1.42)
	ojol_root.visible = false
	komplek_luar.add_child(ojol_root)

	var motor = sc_motor.instantiate() as Node3D
	motor.name = "MotorOjekPaket"
	motor.position = Vector3(0.0, 0.10, 0.0)
	for m in motor.find_children("*", "MeshInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ojol_root.add_child(motor)
	ojol_roda_depan = motor.find_child("WheelFront", true, false) as Node3D
	ojol_roda_belakang = motor.find_child("WheelRear", true, false) as Node3D

	var dedi = sc_dedi.instantiate() as Node3D
	dedi.name = "BangDedi"
	dedi.position = Vector3(0.0, 0.12, -0.14)
	ojol_root.add_child(dedi)
	_optimasi_mesh_karakter(dedi)
	_pasang_blob_shadow(ojol_root, 1.35)
	_col_ojol = _pasang_kolisi_npc(ojol_root, 0.55, 1.5)
	if _col_ojol != null:
		_col_ojol.disabled = true

	ojol_anim = dedi.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ojol_anim != null:
		for anm in ["RideScooter", "RideTrail", "Idle", "Wave"]:
			if ojol_anim.has_animation(anm):
				ojol_anim.get_animation(anm).loop_mode = Animation.LOOP_LINEAR
	return ojol_root

func _gerak_ojol_ke(target_lokal: Vector3, kecepatan: float = 4.6):
	if ojol_root == null or not is_inside_tree():
		return
	var jarak = ojol_root.position.distance_to(target_lokal)
	if jarak < 0.05:
		return
	var dir = target_lokal - ojol_root.position
	ojol_root.rotation.y = atan2(dir.x, dir.z)
	var tw = create_tween()
	tw.tween_property(ojol_root, "position", target_lokal, jarak / max(0.5, kecepatan))
	await tw.finished

func _putar_ojol_ke(target_rot_y: float, durasi: float = 0.28):
	if ojol_root == null or not is_inside_tree():
		return
	var start_rot = ojol_root.rotation.y
	var tw = create_tween()
	tw.tween_method(func(t: float):
		if ojol_root != null and is_instance_valid(ojol_root):
			ojol_root.rotation.y = lerp_angle(start_rot, target_rot_y, t)
	, 0.0, 1.0, durasi)
	await tw.finished

func _sekuens_ojol_ambil_bakso():
	if ojol_state == "ambil_bakso" or sedang_masak_bakso or joko_state == "beli_bakso" or ojol_root == null or mas_ipit == null:
		return
	ojol_state = "ambil_bakso"
	ojol_ambil_bakso = false
	var y_o = ojol_root.position.y
	var ord: Array = ORDERAN_OJOL[randi() % ORDERAN_OJOL.size()]

	# 1. Bang Dedi menepi & parkir SEJAJAR pinggir jalan di depan gerobak bakso Mas Ipit!
	var rot_sejajar = PI * 0.5 if ojol_arah > 0 else -PI * 0.5
	await _gerak_ojol_ke(Vector3(8.5 - float(ojol_arah) * 2.2, y_o, 2.2), 3.6)
	await _gerak_ojol_ke(Vector3(8.5, y_o, 1.45), 2.8)
	await _putar_ojol_ke(rot_sejajar, 0.28)

	ojol_teks = "Bang Dedi (Ojol): \"Permisi Mas Ipit! Ambil orderan GoMakan a/n " + str(ord[0]) + " ya!\""
	ojol_teks_timer = 10.0
	await get_tree().create_timer(1.4).timeout

	# 2. Mas Ipit meracik pesanan GoMakan di belakang gerobak!
	if not sedang_masak_bakso and not ipit_mode_ngobrol and is_inside_tree():
		sedang_masak_bakso = true
		var y_i = pos_ipit_nyender.y
		if lbl_bubble_ipit != null and bubble_ipit != null:
			lbl_bubble_ipit.text = "Siap Bang Dedi! Sebentar ya, saya bungkusin " + str(ord[1]) + "!"
			bubble_ipit.visible = true
		_main_anim_ipit("walk")
		await _jalan_ipit_ke(Vector3(7.15, y_i, -0.45), 2.1)
		await _jalan_ipit_ke(Vector3(7.15, y_i, -1.82), 2.1)
		await _jalan_ipit_ke(Vector3(8.55, y_i, -1.82), 2.1)
		await _putar_ipit_ke(0.0, 0.2)
		_main_anim_ipit("masak")
		if lbl_bubble_ipit != null:
			lbl_bubble_ipit.text = "Bungkus orderan GoMakan (" + str(ord[1]) + ")..."
		await get_tree().create_timer(2.3).timeout

		if lbl_bubble_ipit != null:
			lbl_bubble_ipit.text = "Ini pesanannya Bang Dedi! Hati-hati di jalan ya!"
		ojol_teks = "Bang Dedi (Ojol): \"Siap makasih banyak Mas Ipit! Gas antar dulu! 🛵\""
		ojol_teks_timer = 3.5
		await get_tree().create_timer(1.6).timeout

		# Mas Ipit kembali nyender di depan gerobak
		_main_anim_ipit("walk")
		await _jalan_ipit_ke(Vector3(7.15, y_i, -1.82), 2.1)
		await _jalan_ipit_ke(Vector3(7.15, y_i, -0.45), 2.1)
		await _jalan_ipit_ke(pos_ipit_nyender, 2.1)
		await _putar_ipit_ke(0.0, 0.22)
		_main_anim_ipit("sender")
		sedang_masak_bakso = false
	else:
		await get_tree().create_timer(2.0).timeout

	# 3. Bang Dedi menepi keluar perlahan kembali ke jalur jalan & lanjut melaju!
	if ojol_root != null and is_instance_valid(ojol_root):
		await _gerak_ojol_ke(Vector3(8.5 + float(ojol_arah) * 3.0, y_o, 3.2), 3.0)
		await _gerak_ojol_ke(Vector3(8.5 + float(ojol_arah) * 5.2, y_o, 5.4), 3.8)
		ojol_root.rotation.y = PI * 0.5 if ojol_arah > 0 else -PI * 0.5
	ojol_state = "lewat"

func _interaksi_ojol_dan_warga(w: Dictionary):
	if w.get("minggir_ojol", false) or w["node"] == null or not is_instance_valid(w["node"]):
		return
	w["minggir_ojol"] = true
	w["pause_timer"] = 5.0
	var n = w["node"] as Node3D
	var cfg: Dictionary = w["cfg"]
	var ap = w["anim"] as AnimationPlayer
	var z_asal: float = float(cfg["z"])

	# 1. Warga berhenti, nengok ke arah motor Bang Dedi & beri reaksi ramah!
	if ojol_root != null and is_instance_valid(ojol_root):
		var dir_o = ojol_root.global_position - n.global_position
		var rot_o = atan2(dir_o.x, dir_o.z)
		var tw_r = create_tween()
		tw_r.tween_property(n, "rotation:y", rot_o, 0.22)
	var reaksi = [
		"Eh Bang Dedi! Monggo lewat dulu, hati-hati ya!",
		"Waduh kaget Bang! Iya sebentar saya minggir dulu!",
		"Siap Bang Dedi! Silakan lewat dulu, semangat nariknya!"
	]
	w["teks"] = str(cfg["nama"]) + ": \"" + str(reaksi[randi() % reaksi.size()]) + "\""
	if ap != null:
		if ap.has_animation("Wave"):
			ap.play("Wave", 0.18)
		elif ap.has_animation("Idle"):
			ap.play("Idle", 0.18)
	await get_tree().create_timer(1.35).timeout
	if not is_inside_tree() or not w["aktif"] or not is_instance_valid(n):
		w["minggir_ojol"] = false
		return

	# 2. Warga melangkah minggir ke samping menjauhi jalur motor (z = 5.4)!
	var z_minggir = 3.55 if z_asal <= 5.4 else 7.35
	var target_m = Vector3(n.position.x, n.position.y, z_minggir)
	n.rotation.y = 0.0 if z_minggir > n.position.z else PI
	if ap != null and ap.has_animation("Walk"):
		ap.play("Walk", 0.15)
	var tw_m = create_tween()
	tw_m.tween_property(n, "position", target_m, 0.85)
	await tw_m.finished
	if not is_inside_tree() or not w["aktif"] or not is_instance_valid(n):
		w["minggir_ojol"] = false
		return

	# 3. Tunggu sebentar sampai motor lewat, lalu balik ke jalur & lanjut jalan!
	if ap != null and ap.has_animation("Idle"):
		ap.play("Idle", 0.18)
	await get_tree().create_timer(1.4).timeout
	if not is_inside_tree() or not w["aktif"] or not is_instance_valid(n):
		w["minggir_ojol"] = false
		return
	var target_b = Vector3(n.position.x, n.position.y, z_asal)
	n.rotation.y = 0.0 if z_asal > n.position.z else PI
	if ap != null and ap.has_animation("Walk"):
		ap.play("Walk", 0.15)
	var tw_b = create_tween()
	tw_b.tween_property(n, "position", target_b, 0.8)
	await tw_b.finished
	w["minggir_ojol"] = false
	w["pause_timer"] = 0.0
	if is_instance_valid(n):
		n.rotation.y = PI * 0.5 if w["arah"] > 0 else -PI * 0.5

func _sapa_ojol_dedi():
	if ojol_root == null or ojol_state == "hilang":
		return
	_buka_ngobrol_warga("ojol")

func _update_ojol_dedi(delta: float):
	if not di_luar_rumah or sedang_transisi or komplek_luar == null:
		if bubble_ojol != null:
			bubble_ojol.visible = false
		if ojol_root != null and is_instance_valid(ojol_root):
			ojol_root.visible = false
		if _col_ojol != null and is_instance_valid(_col_ojol):
			_col_ojol.disabled = true
		if ojol_anim != null and is_instance_valid(ojol_anim) and ojol_anim.is_playing():
			ojol_anim.pause()
		return

	if ojol_teks_timer > 0.0:
		ojol_teks_timer -= delta
		if ojol_teks_timer <= 0.0:
			ojol_teks = ""
	if ojol_klakson_cd > 0.0:
		ojol_klakson_cd -= delta

	# Kalau sedang mode ngobrol dengan warga/ojol tapi Rudi sudah menjauh -> otomatis tutup!
	if warga_mode_ngobrol and not _sedang_dialog_warga:
		var tinfo = _info_target_warga()
		var tn = tinfo.get("node", null) as Node3D
		if tn == null or not is_instance_valid(tn) or not tn.visible:
			_akhiri_ngobrol_warga()
		else:
			var d_w = Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(tn.global_position.x, tn.global_position.z))
			if d_w > 3.4:
				if _warga_ngobrol_target.begins_with("warga_"):
					var wi = int(_warga_ngobrol_target.substr(6))
					if wi >= 0 and wi < warga_list.size():
						warga_list[wi]["pause_timer"] = 0.2
				_akhiri_ngobrol_warga()

	if ojol_state == "hilang":
		if ojol_root != null and is_instance_valid(ojol_root):
			ojol_root.visible = false
		if _col_ojol != null and is_instance_valid(_col_ojol):
			_col_ojol.disabled = true
		if ojol_anim != null and is_instance_valid(ojol_anim) and ojol_anim.is_playing():
			ojol_anim.pause()
		ojol_timer -= delta
		if ojol_timer <= 0.0:
			var n = _pastikan_node_ojol()
			if n != null:
				ojol_arah = 1 if (randi() % 2 == 0) else -1
				n.position = Vector3(-19.5 if ojol_arah > 0 else 19.5, 0.12, 5.4)
				n.rotation.y = PI * 0.5 if ojol_arah > 0 else -PI * 0.5
				n.visible = true
				if _col_ojol != null:
					_col_ojol.disabled = false
				if ojol_anim != null and ojol_anim.has_animation("RideScooter"):
					ojol_anim.play("RideScooter", 0.15)
				ojol_ambil_bakso = (randf() < 0.55)
				ojol_speed_cur = 5.0
				_ojol_prev_pos = n.position
				ojol_state = "lewat"
	elif ojol_state == "lewat":
		if ojol_root != null and is_instance_valid(ojol_root):
			ojol_root.visible = true
			if _col_ojol != null and _col_ojol.disabled:
				_col_ojol.disabled = false
			if ojol_anim != null and ojol_anim.has_animation("RideScooter") and (ojol_anim.current_animation != "RideScooter" or not ojol_anim.is_playing()):
				ojol_anim.play("RideScooter", 0.15)

			# Otomatis rem & berhenti jika Rudi ATAU warga lain ada di depan jalur motor atau sedang ngobrol!
			var dx_r = player.global_position.x - ojol_root.global_position.x
			var dz_r = abs(player.global_position.z - ojol_root.global_position.z)
			var rudi_di_depan = (dx_r * float(ojol_arah) > -0.35 and dx_r * float(ojol_arah) < 3.1 and dz_r < 1.35)
			var warga_di_depan := false
			var warga_depan_ref: Dictionary = {}
			for w in warga_list:
				if not w["aktif"] or w["node"] == null or not is_instance_valid(w["node"]):
					continue
				var wn = w["node"] as Node3D
				var dx_w = wn.global_position.x - ojol_root.global_position.x
				var dz_w = abs(wn.global_position.z - ojol_root.global_position.z)
				if dx_w * float(ojol_arah) > -0.35 and dx_w * float(ojol_arah) < 3.4 and dz_w < 1.35:
					warga_di_depan = true
					warga_depan_ref = w
					break

			var sedang_ngobrol_ojol = (warga_mode_ngobrol and _warga_ngobrol_target == "ojol")
			if rudi_di_depan or warga_di_depan or sedang_ngobrol_ojol:
				ojol_speed_cur = lerpf(ojol_speed_cur, 0.0, min(1.0, 12.0 * delta))
				if rudi_di_depan and not sedang_ngobrol_ojol and ojol_klakson_cd <= 0.0:
					ojol_klakson_cd = 4.5
					ojol_teks = "Bang Dedi (Ojol): \"Tiinnn! Permisi Mas Rudi, awas ketabrak nih! 🛵\""
					ojol_teks_timer = 2.6
					_sfx("res://assets/audio/sfx_klakson_motor.wav")
				elif warga_di_depan and not warga_depan_ref.is_empty():
					if ojol_klakson_cd <= 0.0:
						ojol_klakson_cd = 4.5
						ojol_teks = "Bang Dedi (Ojol): \"Tiinnn! Permisi " + str(warga_depan_ref["cfg"]["nama"]) + ", numpang lewat ya! 🛵\""
						ojol_teks_timer = 2.8
						_sfx("res://assets/audio/sfx_klakson_motor.wav")
					if not warga_depan_ref.get("minggir_ojol", false):
						_interaksi_ojol_dan_warga(warga_depan_ref)
			else:
				ojol_speed_cur = lerpf(ojol_speed_cur, 5.0, min(1.0, 5.0 * delta))

			ojol_root.position.x += float(ojol_arah) * ojol_speed_cur * delta
			ojol_root.rotation.y = PI * 0.5 if ojol_arah > 0 else -PI * 0.5
			if ojol_ambil_bakso and ada_bakso and not sedang_masak_bakso and joko_state != "beli_bakso" and abs(ojol_root.position.x - (8.5 - float(ojol_arah) * 4.2)) < 0.8:
				_sekuens_ojol_ambil_bakso()
			elif (ojol_arah > 0 and ojol_root.position.x > 20.5) or (ojol_arah < 0 and ojol_root.position.x < -20.5):
				ojol_state = "hilang"
				var jam_o = fmod(root_node.waktu_menit / 60.0, 24.0) if (root_node != null and "waktu_menit" in root_node) else 12.0
				ojol_timer = randf_range(75.0, 120.0) if (jam_o >= 22.0 or jam_o < 6.0) else randf_range(55.0, 95.0)
				ojol_root.visible = false
				if _col_ojol != null:
					_col_ojol.disabled = true
				if ojol_anim != null and ojol_anim.is_playing():
					ojol_anim.pause()
	elif ojol_state == "ambil_bakso":
		if ojol_root != null and is_instance_valid(ojol_root):
			ojol_root.visible = true
			if _col_ojol != null and _col_ojol.disabled:
				_col_ojol.disabled = false
			if ojol_anim != null and ojol_anim.has_animation("RideScooter") and (ojol_anim.current_animation != "RideScooter" or not ojol_anim.is_playing()):
				ojol_anim.play("RideScooter", 0.15)

	if ojol_root != null and is_instance_valid(ojol_root) and ojol_root.visible:
		var d_roda = ojol_root.position.distance_to(_ojol_prev_pos)
		if d_roda > 0.001 and d_roda < 5.0:
			var spin = d_roda * 2.8
			if ojol_roda_depan != null:
				ojol_roda_depan.rotation.x += spin
			if ojol_roda_belakang != null:
				ojol_roda_belakang.rotation.x += spin
		_ojol_prev_pos = ojol_root.position

	if bubble_ojol != null:
		if ojol_root != null and ojol_root.visible and ojol_teks != "" and cam_luar != null and cam_luar.current:
			var kepala = ojol_root.global_position + Vector3(0.0, 3.0, 0.0)
			if not cam_luar.is_position_behind(kepala):
				lbl_bubble_ojol.text = ojol_teks
				bubble_ojol.visible = true
				var scr = cam_luar.unproject_position(kepala)
				var vp_sz = get_viewport().get_visible_rect().size
				bubble_ojol.reset_size()
				var sz = bubble_ojol.size
				bubble_ojol.position = Vector2(
					clamp(scr.x - sz.x * 0.5, 10.0, max(10.0, vp_sz.x - sz.x - 10.0)),
					clamp(scr.y - sz.y - 10.0, 48.0, max(48.0, vp_sz.y - sz.y - 10.0))
				)
			else:
				bubble_ojol.visible = false
		else:
			bubble_ojol.visible = false

func _buat_kamera_luar():
	cam_luar = Camera3D.new()
	cam_luar.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam_luar.size = 9.0
	cam_luar.rotation_degrees = Vector3(-34.0, 32.0, 0.0)
	add_child(cam_luar)

func _st(bg: Color, _border: Color = Color(0.08, 0.08, 0.10, 1.0), rad: int = 12, bw: int = 3, ph: int = 16, pv: int = 8) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color(0.08, 0.08, 0.10, 1.0)
	s.set_border_width_all(max(bw, 2))
	s.set_corner_radius_all(rad)
	s.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
	s.shadow_size = 1
	s.shadow_offset = Vector2(4, 4)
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
	ui_prompt.add_theme_stylebox_override("panel", _st(Color(1.0, 0.85, 0.24, 1.0), Color(0.08, 0.08, 0.10, 1.0), 14, 3, 18, 8))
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
	lbl_prompt.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	ui_prompt.add_child(lbl_prompt)

	# 2. Jendela Menu Toko (Gaya Komik Kertas Krem #FFFDF2 + tinta hitam 3px!)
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
	var ws = _st(Color(1.0, 0.992, 0.949, 1.0), Color(0.08, 0.08, 0.10, 1.0), 18, 3, 18, 14)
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
	lbl_toko_title.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	head.add_child(lbl_toko_title)

	lbl_toko_saldo = Label.new()
	lbl_toko_saldo.text = "Rp 50.000"
	lbl_toko_saldo.add_theme_font_size_override("font_size", 13)
	lbl_toko_saldo.add_theme_color_override("font_color", Color(0.10, 0.45, 0.22))
	head.add_child(lbl_toko_saldo)

	var btn_c = Button.new()
	btn_c.text = " ✕ "
	btn_c.add_theme_stylebox_override("normal", _st(Color(1.0, 0.35, 0.37, 1.0), Color(0.08, 0.08, 0.10, 1.0), 8, 2, 10, 4))
	btn_c.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_c.pressed.connect(_tutup_toko)
	head.add_child(btn_c)

	lbl_toko_status = Label.new()
	lbl_toko_status.text = ""
	lbl_toko_status.add_theme_font_size_override("font_size", 12)
	lbl_toko_status.add_theme_color_override("font_color", Color(0.85, 0.32, 0.06))
	v.add_child(lbl_toko_status)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 3)
	sep.color = Color(0.08, 0.08, 0.10, 1.0)
	v.add_child(sep)

	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	box_toko_item = VBoxContainer.new()
	box_toko_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box_toko_item.add_theme_constant_override("separation", 8)
	sc.add_child(box_toko_item)

	# 3. Speech Bubble Komik di atas kepala Mas Ipit
	bubble_ipit = PanelContainer.new()
	bubble_ipit.visible = false
	bubble_ipit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs = _st(Color(1.0, 0.992, 0.949, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 12, 7)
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

	# 3b. Speech Bubble Komik di atas kepala Pak RT Joko
	bubble_joko = PanelContainer.new()
	bubble_joko.visible = false
	bubble_joko.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bj = _st(Color(0.94, 0.98, 1.0, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 12, 7)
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

	# 3b2. Bubble Ucapan Warga Komplek (Komik)
	bubble_warga = PanelContainer.new()
	bubble_warga.visible = false
	bubble_warga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bw = _st(Color(1.0, 0.992, 0.949, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 12, 7)
	bubble_warga.add_theme_stylebox_override("panel", bw)
	ui_layer.add_child(bubble_warga)

	lbl_bubble_warga = Label.new()
	lbl_bubble_warga.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_bubble_warga.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_bubble_warga.custom_minimum_size = Vector2(210, 0)
	lbl_bubble_warga.add_theme_font_size_override("font_size", 13)
	lbl_bubble_warga.add_theme_color_override("font_color", Color(0.10, 0.16, 0.14))
	lbl_bubble_warga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_warga.add_child(lbl_bubble_warga)

	# 3b3. Bubble Ucapan Bang Dedi (Ojol Komik)
	bubble_ojol = PanelContainer.new()
	bubble_ojol.visible = false
	bubble_ojol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bo = _st(Color(0.90, 1.0, 0.92, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 12, 7)
	bubble_ojol.add_theme_stylebox_override("panel", bo)
	ui_layer.add_child(bubble_ojol)

	lbl_bubble_ojol = Label.new()
	lbl_bubble_ojol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_bubble_ojol.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_bubble_ojol.custom_minimum_size = Vector2(220, 0)
	lbl_bubble_ojol.add_theme_font_size_override("font_size", 13)
	lbl_bubble_ojol.add_theme_color_override("font_color", Color(0.08, 0.18, 0.12))
	lbl_bubble_ojol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_ojol.add_child(lbl_bubble_ojol)

	# 3c. Bubble Pilihan & Ucapan Komik di atas kepala Rudi (krem kuning #FFF8D6 + tinta hitam!)
	bubble_rudi = PanelContainer.new()
	bubble_rudi.visible = false
	var br = _st(Color(1.0, 0.973, 0.84, 1.0), Color(0.08, 0.08, 0.10, 1.0), 16, 3, 10, 8)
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
	lbl_bubble_rudi.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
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
	panel_toast.add_theme_stylebox_override("panel", _st(Color(1.0, 0.85, 0.24, 1.0), Color(0.08, 0.08, 0.10, 1.0), 12, 3, 14, 8))
	ui_layer.add_child(panel_toast)

	lbl_toast = Label.new()
	lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_toast.add_theme_font_size_override("font_size", 13)
	lbl_toast.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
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
	elif aksi_prompt_aktif == "warga":
		_sapa_warga(_warga_terdekat_idx)
	elif aksi_prompt_aktif == "ojol_dedi":
		_sapa_ojol_dedi()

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
	var cs = _st(Color(1.0, 0.973, 0.84, 1.0), Color(0.08, 0.08, 0.10, 1.0), 12, 2, 12, 10)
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
	l1.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	tv.add_child(l1)

	var l2 = Label.new()
	l2.text = desc
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD
	l2.add_theme_font_size_override("font_size", 11)
	l2.add_theme_color_override("font_color", Color(0.28, 0.30, 0.36))
	tv.add_child(l2)

	var b = Button.new()
	b.text = " " + tombol + " "
	b.custom_minimum_size = Vector2(115, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg_b = warna.lightened(0.18)
	b.add_theme_stylebox_override("normal", _st(bg_b, Color(0.08, 0.08, 0.10, 1.0), 10, 2, 8, 4))
	b.add_theme_stylebox_override("hover", _st(bg_b.lightened(0.12), Color(0.08, 0.08, 0.10, 1.0), 10, 2, 8, 4))
	b.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	b.add_theme_color_override("font_hover_color", Color(0.08, 0.08, 0.10))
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

func _hitung_poin_keakraban(npc_id: String, aksi: String, item_id: String = "") -> Dictionary:
	var prof: Dictionary = KEPRIBADIAN_NPC.get(npc_id, {})
	var base := 5.0 if aksi == "sapa" else (5.0 if aksi == "tanya" else 14.0)
	var mult := 1.0
	if aksi == "sapa":
		mult = float(prof.get("mult_sapa", 1.0))
	elif aksi == "tanya":
		mult = float(prof.get("mult_tanya", 1.0))
	else:
		mult = float(prof.get("mult_hadiah", 1.0))

	# Cek status favorit / kurang suka pada hadiah makanan
	var status := "biasa"
	if aksi == "hadiah" and item_id != "":
		var fav: Array = prof.get("favorit", [])
		var tdk: Array = prof.get("tidak_suka", [])
		if fav.has(item_id):
			status = "favorit"
			mult *= 2.0
		elif tdk.has(item_id):
			return {"poin": -3, "status": "tidak_suka", "bonus_jam": false}

	# Bonus jam ramah (mis. Pak Bambang Hansip lebih ramah saat jaga malam!)
	var bonus_jam := false
	var jr: Array = prof.get("jam_ramah", [])
	if jr.size() == 2 and root_node != null and "waktu_menit" in root_node:
		var jam_i = int(fmod(root_node.waktu_menit / 60.0, 24.0))
		var h0: int = int(jr[0])
		var h1: int = int(jr[1])
		if (h0 <= h1 and jam_i >= h0 and jam_i <= h1) or (h0 > h1 and (jam_i >= h0 or jam_i <= h1)):
			bonus_jam = true
			mult *= 1.35

	# Anti-spam harian untuk sapa & tanya (interaksi ke-2 dst di hari yang sama = 50%)
	if aksi != "hadiah":
		var hari_skrg = root_node.hari if (root_node != null and "hari" in root_node) else 1
		var k_h = npc_id + ":" + aksi
		if int(_interaksi_harian.get(k_h, -1)) == hari_skrg:
			mult *= 0.5
		else:
			_interaksi_harian[k_h] = hari_skrg

	var hasil = max(1, int(round(base * mult)))
	return {"poin": hasil, "status": status, "bonus_jam": bonus_jam}

func _naikkan_keakraban_npc(npc_id: String, poin: int):
	if root_node == null or not root_node.has_method("tambah_keakraban"):
		return
	if poin > 0 and root_node.has_method("tambah_mood"):
		root_node.tambah_mood(4.0)
	var naik_lv = root_node.tambah_keakraban(npc_id, poin)
	if naik_lv:
		var prof: Dictionary = KEPRIBADIAN_NPC.get(npc_id, {})
		var nama_npc = str(prof.get("nama", npc_id))
		var lbl_lv = root_node.get_label_keakraban(npc_id)
		var bonus = ""
		if npc_id == "mas_ipit":
			bonus = " • Diskon Bakso " + str(_diskon_bakso_persen()) + "%!"
		elif npc_id == "rt_joko":
			var lv_rt = root_node.get_level_keakraban("rt_joko")
			bonus = " • Bonus Promo Warga RT (+Subs naik)!" if lv_rt >= 2 else ""
		else:
			bonus = " • Makin ramah & bonus Subs sapaan naik!"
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

func _terapkan_baju_rt_joko(_n_joko: Node3D):
	pass

func _main_anim_joko(mode: String):
	if rt_joko != null and rt_joko.has_method("play_sprite_anim"):
		if joko_anim_aktif == mode:
			return
		joko_anim_aktif = mode
		rt_joko.play_sprite_anim(mode)
		return
	if anim_joko == null or (joko_anim_aktif == mode and anim_joko.is_playing()):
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
	b.custom_minimum_size = Vector2(155, 30)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	b.add_theme_color_override("font_hover_color", Color(0.08, 0.08, 0.10))
	b.add_theme_color_override("font_pressed_color", Color(0.08, 0.08, 0.10))
	var bg_btn = warna.lightened(0.22)
	b.add_theme_stylebox_override("normal", _st(bg_btn, Color(0.08, 0.08, 0.10, 1.0), 10, 2, 10, 4))
	b.add_theme_stylebox_override("hover", _st(bg_btn.lightened(0.12), Color(0.08, 0.08, 0.10, 1.0), 10, 2, 10, 4))
	b.pressed.connect(aksi)
	box_pilihan_rudi.add_child(b)

func _tambah_header_keakraban_rudi(nama_npc: String, npc_id: String):
	if root_node == null or not root_node.has_method("get_label_keakraban"):
		return
	var lh = Label.new()
	lh.text = nama_npc + " • " + root_node.get_label_keakraban(npc_id)
	lh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lh.add_theme_font_size_override("font_size", 11)
	lh.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	box_pilihan_rudi.add_child(lh)
	var prof: Dictionary = KEPRIBADIAN_NPC.get(npc_id, {})
	if not prof.is_empty():
		var lp = Label.new()
		lp.text = str(prof["sifat"]) + " • " + str(prof["kesulitan"])
		lp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lp.add_theme_font_size_override("font_size", 10)
		lp.add_theme_color_override("font_color", prof.get("warna", Color(0.2, 0.2, 0.25)).darkened(0.35))
		box_pilihan_rudi.add_child(lp)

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
		var res = _hitung_poin_keakraban("rt_joko", "sapa")
		_naikkan_keakraban_npc("rt_joko", int(res["poin"]))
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
		var res = _hitung_poin_keakraban("rt_joko", "tanya")
		_naikkan_keakraban_npc("rt_joko", int(res["poin"]))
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
				var res = _hitung_poin_keakraban("rt_joko", "hadiah", item_id_cap)
				var pts: int = int(res["poin"])
				_naikkan_keakraban_npc("rt_joko", pts)
				var lv_rt = root_node.get_level_keakraban("rt_joko") if (root_node != null and root_node.has_method("get_level_keakraban")) else 1
				var bonus_subs = 0 if res["status"] == "tidak_suka" else (6 if lv_rt >= 3 else (4 if lv_rt == 2 else 2))
				if res["status"] == "favorit":
					bonus_subs += 2
				if bonus_subs > 0 and root_node != null and root_node.has_method("tambah_subs"):
					root_node.tambah_subs(bonus_subs)
				if root_node != null and root_node.has_method("simpan_game"):
					root_node.simpan_game()
				var u_rudi = _ambil_dialog_joko(DIALOG_RUDI_MAKANAN, "r_makan") % nm_it
				var b_joko := ""
				if res["status"] == "tidak_suka":
					_tampil_toast("😅 Pak RT kurang cocok dengan " + nm_it + " (" + str(pts) + " Akrab)", 3.0)
					b_joko = "Aduh Mas Rudi, bapak sudah tua kurang kuat minum " + nm_it + " hehe... makasih ya niat baiknya."
				elif res["status"] == "favorit":
					_tampil_toast("💖 FAVORIT Pak RT! (+" + str(pts) + " Akrab, +" + str(bonus_subs) + " Subs)", 3.2)
					b_joko = "WAH! " + nm_it + " ini kesukaan Bapak banget Rud! Langsung Bapak share channel kamu ke grup RT! (+" + str(bonus_subs) + " Subs!)"
				else:
					b_joko = (_ambil_dialog_joko(DIALOG_JOKO_MAKANAN, "makan") % nm_it) + " (+" + str(bonus_subs) + " Subs!)"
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
	if bubble_rudi != null and not ipit_mode_ngobrol and not warga_mode_ngobrol:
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
					var res = _hitung_poin_keakraban("mas_ipit", "hadiah", item_id_cap)
					var pts: int = int(res["poin"])
					_naikkan_keakraban_npc("mas_ipit", pts)
					var bonus_s = 4 if res["status"] == "favorit" else 2
					if root_node != null and root_node.has_method("tambah_subs"):
						root_node.tambah_subs(bonus_s)
					if root_node != null and root_node.has_method("simpan_game"):
						root_node.simpan_game()
					if res["status"] == "favorit":
						_tampil_toast("💖 FAVORIT Mas Ipit! (+" + str(pts) + " Akrab, +" + str(bonus_s) + " Subs)", 3.2)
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
	if bubble_rudi != null and not joko_mode_ngobrol and not warga_mode_ngobrol:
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

	# Fade halus 6 glow cahaya lampu rumah statis saat malam (0 OmniLight3D = super ringan & diam di tempat!)
	if _mat_glow_lampu != null and root_node != null and "waktu_menit" in root_node:
		var jam_f = fmod(root_node.waktu_menit / 60.0, 24.0)
		var malam = (jam_f >= 17.5 or jam_f < 6.0)
		var target_a = 1.0 if (malam and di_luar_rumah) else 0.0
		_glow_lampu_alpha = lerpf(_glow_lampu_alpha, target_a, min(1.0, 3.5 * delta))
		var aktif = (_glow_lampu_alpha > 0.02)
		_mat_glow_lampu.albedo_color = Color(1.0, 0.82, 0.48, _glow_lampu_alpha * 0.24 if aktif else 0.0)
		for g in _glow_lampu_list:
			if g != null and g.visible != aktif:
				g.visible = aktif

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
				if _col_joko != null and not _col_joko.disabled:
					_col_joko.disabled = true
				if anim_joko != null and anim_joko.is_playing():
					anim_joko.pause()
					joko_anim_aktif = ""
				if bubble_joko != null:
					bubble_joko.visible = false
				if bubble_rudi != null and not ipit_mode_ngobrol and not warga_mode_ngobrol:
					bubble_rudi.visible = false
				joko_timer_muncul -= delta
				if joko_timer_muncul <= 0.0:
					# Muncul lagi dari ujung kiri atau kanan secara acak
					joko_patrol_arah = 1 if (randi() % 2 == 0) else -1
					rt_joko.position = Vector3(-17.5 if joko_patrol_arah > 0 else 17.5, 0.12, 3.3)
					rt_joko.rotation.y = PI * 0.5 if joko_patrol_arah > 0 else -PI * 0.5
					rt_joko.visible = true
					if _col_joko != null:
						_col_joko.disabled = false
					# Maksimal 1-2 kali beli bakso saja dalam 1 game!
					joko_mau_bakso = (joko_jumlah_beli_bakso < joko_maks_beli_bakso and randf() < 0.28)
					joko_state = "patroli"
					rudi_dekat_joko = false
			elif joko_state == "beli_bakso":
				rt_joko.visible = true
				if _col_joko != null and _col_joko.disabled:
					_col_joko.disabled = false
				if bubble_rudi != null and not ipit_mode_ngobrol and not warga_mode_ngobrol:
					bubble_rudi.visible = false
			else:
				rt_joko.visible = true
				if _col_joko != null and _col_joko.disabled:
					_col_joko.disabled = false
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
					if bubble_rudi != null and not ipit_mode_ngobrol and not warga_mode_ngobrol:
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

	_update_warga_komplek(delta)
	_update_ojol_dedi(delta)
	_hindari_tumpukan_bubble_rudi()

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
		elif _warga_terdekat_idx != -1 and not ipit_mode_ngobrol and not joko_mode_ngobrol and not warga_mode_ngobrol:
			aksi_prompt_aktif = "warga"
			lbl_prompt.text = "[E] Ngobrol dengan " + str(warga_list[_warga_terdekat_idx]["cfg"]["nama"])
		elif ojol_root != null and ojol_root.visible and ojol_state != "hilang" and not ipit_mode_ngobrol and not joko_mode_ngobrol and not warga_mode_ngobrol and pos_p.distance_to(Vector2(ojol_root.global_position.x, ojol_root.global_position.z)) <= 2.95:
			aksi_prompt_aktif = "ojol_dedi"
			lbl_prompt.text = "[E] Ngobrol dengan Bang Dedi (Ojol)"

	ui_prompt.visible = (aksi_prompt_aktif != "")

func _hindari_tumpukan_bubble_rudi():
	if bubble_rudi == null or not bubble_rudi.visible or cam_luar == null or not cam_luar.current or player == null:
		return
	var vp_sz = get_viewport().get_visible_rect().size
	var kaki_r = player.global_position + Vector3(0.0, -0.95, 0.0)
	var scr_kaki = cam_luar.unproject_position(kaki_r)
	bubble_rudi.reset_size()
	var sz_r = bubble_rudi.size
	var pos_r = bubble_rudi.position
	for other in [bubble_warga, bubble_ojol]:
		if other == null or not other.visible:
			continue
		other.reset_size()
		var rect_o = Rect2(other.position, other.size).grow(8.0)
		var rect_r = Rect2(pos_r, sz_r)
		if rect_o.intersects(rect_r):
			# Coba pindah ke bawah kaki Rudi / di bawah bubble lawan; jika mentok bawah layar, taruh di atas bubble lawan!
			var y_bawah = max(scr_kaki.y + 12.0, other.position.y + other.size.y + 12.0)
			if y_bawah + sz_r.y <= vp_sz.y - 14.0:
				pos_r.y = y_bawah
			else:
				var y_atas = other.position.y - sz_r.y - 10.0
				if y_atas >= 48.0:
					pos_r.y = y_atas
				else:
					# Geser menyamping jika ruang vertikal sempit
					if pos_r.x >= other.position.x:
						pos_r.x = clamp(other.position.x + other.size.x + 10.0, 10.0, max(10.0, vp_sz.x - sz_r.x - 10.0))
					else:
						pos_r.x = clamp(other.position.x - sz_r.x - 10.0, 10.0, max(10.0, vp_sz.x - sz_r.x - 10.0))
	bubble_rudi.position = pos_r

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
