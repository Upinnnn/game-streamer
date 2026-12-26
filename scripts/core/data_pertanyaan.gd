extends Object

# =====================================================================
# 1. KHUSUS STREAM: GAME HORROR (50 Skenario Unik)
# =====================================================================
const EVENT_HORROR = [
	{
		"tanya": "[HOROR] Senter di game tiba-tiba redup di lorong gelap!",
		"opsi": [
			["Tetap maju nekat sambil teriak kecil!", 16, 1400, 2, "Raka_ID", "#48c9b0", "WKWK nekat banget bang, serem!!"],
			["Cari baterai cadangan pelan-pelan", 10, 800, 1, "MasAgus", "#5dade2", "Pinter bang main aman dulu"],
			["Diam di pojokan ketakutan", -8, 0, 0, "BocilEpep", "#ec7063", "Yaelah maju dong bang wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Ada bayangan hantu lewat di kaca jendela game!",
		"opsi": [
			["Teriak kaget sampai hampir jatuh dari kursi!", 18, 1600, 2, "Siti_99", "#f4d03f", "NGAKAK PARAH KAGETNYA BANG 😂😂"],
			["Deketin kacanya buat lihat lebih jelas!", 14, 1200, 2, "ProPlayer99", "#58d68d", "Mental baja nih bang Rudi!"],
			["Langsung tutup mata & pause game", -6, 200, 0, "Nadia07", "#eb984e", "Yah di-pause bang, lanjutin dong~"]
		]
	},
	{
		"tanya": "[HOROR] Pintu ruangan di game tiba-tiba terbanting keras!",
		"opsi": [
			["Bercanda: 'Permisi mbak, jangan banting pintu!'", 16, 1300, 2, "KopiSusu", "#48c9b0", "WKWK hantunya dimarahin bang Rudi 😂"],
			["Langsung lari sembunyi di dalam lemari", 11, 800, 1, "BudiGaming", "#58d68d", "Gercep banget sembunyinya bang!"],
			["Lepas headset karena terlalu kaget", -9, 0, -1, "BocilEpep", "#ec7063", "Yah kok dilepas headsetnya bang..."]
		]
	},
	{
		"tanya": "[HOROR] Penonton di chat ngasih spoiler letak jumpscare di depan!",
		"opsi": [
			["Marah lucu: 'Woy jangan spoiler dong!'", 14, 1000, 2, "DindaChan", "#af7ac5", "Haha maaf bang keceplosan wkwk"],
			["Pura-pura gak baca & tetap jalan normal", 12, 900, 1, "MasAgus", "#5dade2", "Profesional banget bang Rudi!"],
			["Ngambek & berhenti main sebentar", -12, 0, -1, "ProPlayer99", "#ec7063", "Yah jangan ngambek dong bang..."]
		]
	},
	{
		"tanya": "[HOROR] Kamu ketemu teka-teki kunci brankas misterius di game!",
		"opsi": [
			["Ajak penonton di chat bantu pecahkan kode!", 17, 1400, 2, "BudiGaming", "#58d68d", "Coba 1945 bang! Seru banget ikut mikir!"],
			["Pecahkan sendiri sambil jelasin petunjuknya", 12, 900, 1, "WargaKos", "#5dade2", "Wih pinter juga bang Rudi!"],
			["Nyerah & asal pencet angka sembarangan", -5, 200, 0, "Raka_ID", "#eb984e", "Wkwk malah nebak ngawur bang"]
		]
	},
	{
		"tanya": "[HOROR] Suara tangisan misterius terdengar dari lantai atas di game!",
		"opsi": [
			["Naik ke atas sambil bilang 'Halo ada orang?'", 17, 1500, 2, "SultanSawer", "#f4d03f", "BERANI BANGET BANG!! GAS!! 🔥"],
			["Periksa ruangan bawah dulu baru naik", 10, 700, 1, "Siti_99", "#58d68d", "Bener bang cek dulu biar aman"],
			["Muter balik ke pintu keluar rumah", -7, 0, 0, "BocilEpep", "#ec7063", "Yah malah mau pulang bang wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Karaktermu dikejar monster cepat di koridor sempit!",
		"opsi": [
			["Lari zig-zag sambil teriak panik lucu!", 18, 1600, 2, "Raka_ID", "#48c9b0", "JANTUNGKU IKUT MAU COPOT BANG 😂"],
			["Fokus penuh & berhasil kabur mulus!", 15, 1300, 2, "ProPlayer99", "#58d68d", "GOKIL GOYANGANNYA LOLOS!!"],
			["Kena tangkap & Game Over langsung", -4, 300, 0, "MasAgus", "#f5b041", "Wkwk yah kena deh, ulang lagi bang!"]
		]
	},
	{
		"tanya": "[HOROR] Penonton tantang: 'Bang mainnya volume 100% dong!'",
		"opsi": [
			["Gas naikin volume biar makin tegang!", 16, 1500, 2, "SultanSawer", "#f4d03f", "INI BARU STREAMER HOROR SEJATI!!"],
			["Naikin dikit aja biar telinga aman", 10, 800, 1, "DindaChan", "#af7ac5", "Iya bang kasihan telinganya nanti"],
			["Tolak: 'Gak berani ah serem'", -8, 0, 0, "BocilEpep", "#ec7063", "Yah penakut nih bang Rudi wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Boneka di ruang tamu game tiba-tiba pindah posisi sendiri!",
		"opsi": [
			["Zoom kamera ke bonekanya sambil melongo!", 15, 1200, 2, "Nadia07", "#f1948a", "IIHH MERINDING BANGET LIHATNYA!!"],
			["Langsung lari keluar kamar tanpa noleh!", 12, 900, 1, "KopiSusu", "#48c9b0", "Langkah paling logis wkwk"],
			["Gak sadar & lewat aja", -5, 100, 0, "BudiGaming", "#f5b041", "BANG ITU BONEKANYA PINDAH WOYY!"]
		]
	},
	{
		"tanya": "[HOROR] Ada pilihan 2 pintu di game: Kiri (gelap) atau Kanan (berdarah).",
		"opsi": [
			["Suruh chat vote Kiri atau Kanan!", 16, 1300, 2, "WargaKos", "#58d68d", "KANAN BANG KANAN!! Seru banget!"],
			["Pilih pintu Kanan yang paling serem!", 14, 1100, 2, "ProPlayer99", "#f4d03f", "Gas pantang mundur bang!"],
			["Bingung kelamaan di depan pintu", -8, 0, -1, "BocilEpep", "#ec7063", "Kelamaan bang pilih aja satu..."]
		]
	},
	{
		"tanya": "[HOROR] Lampu di dalam game mati total, cuma ada suara langkah kaki!",
		"opsi": [
			["Bisik-bisik pelan ke mic biar penonton ikut tegang", 17, 1500, 2, "DindaChan", "#af7ac5", "Ya ampun jadi ikutan deg-degan!!"],
			["Nyalain korek api di game & cek sekeliling", 12, 900, 1, "MasAgus", "#5dade2", "Keren bang suasananya dapet banget"],
			["Teriak gak jelas terus nabrak tembok", 4, 400, 0, "Raka_ID", "#f5b041", "Wkwk panik sendiri bang Rudi"]
		]
	},
	{
		"tanya": "[HOROR] Kamu berhasil tamatkan 1 chapter game horor yang susah!",
		"opsi": [
			["Selebrasi keren & tos ke arah Facecam!", 16, 1400, 2, "BudiGaming", "#58d68d", "GG BANG RUDI!! MANTAP!! 🔥"],
			["Tarik napas lega & bahas alur ceritanya", 13, 1000, 2, "Siti_99", "#5dade2", "Ceritanya ternyata keren juga ya bang"],
			["Bilang: 'Gampang amat cuma segini'", -6, 300, 0, "Raka_ID", "#eb984e", "Padahal tadi teriak-teriak bang wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Telepon tua di rumah kosong game tiba-tiba berdering!",
		"opsi": [
			["Angkat teleponnya sambil bilang 'Halo pizza?'", 17, 1400, 2, "KopiSusu", "#48c9b0", "WKWK malah pesan pizza ke hantu 😂"],
			["Angkat pelan-pelan & dengerin suaranya", 12, 900, 1, "Siti_99", "#58d68d", "Aduh suaranya bikin merinding!"],
			["Biarkan berdering & lari menjauh", -5, 200, 0, "BocilEpep", "#ec7063", "Angkat dong bang biar tau lore-nya!"]
		]
	},
	{
		"tanya": "[HOROR] TV tabung di sudut ruangan game menyala sendiri penuh semut!",
		"opsi": [
			["Mendekat sambil baca tulisan samar di layar TV", 15, 1200, 2, "ProPlayer99", "#58d68d", "Wah ada petunjuk tersembunyi tuh!"],
			["Langsung cabut kabel TV-nya di game!", 13, 1000, 1, "Raka_ID", "#f5b041", "Bener bang hemat listrik wkwk"],
			["Noleh ke belakang karena takut", -6, 100, 0, "Nadia07", "#eb984e", "Jangan takut bang, aku temenin!"]
		]
	},
	{
		"tanya": "[HOROR] Ada catatan harian berdarah tergeletak di meja game!",
		"opsi": [
			["Bacain isi catatannya dengan suara dramatis!", 17, 1500, 2, "DindaChan", "#af7ac5", "Suara bang Rudi kayak dubber film!"],
			["Baca cepat buat cari kode kunci saja", 10, 700, 1, "MasAgus", "#5dade2", "Oke sip langsung ketemu kodenya"],
			["Skip gak usah dibaca", -9, 0, -1, "WargaKos", "#ec7063", "Yah padahal pengen tau ceritanya..."]
		]
	},
	{
		"tanya": "[HOROR] Kamu melihat tulisan 'JANGAN MENOLEH' di dinding game!",
		"opsi": [
			["Langsung noleh ke belakang buat konten!", 18, 1600, 2, "SultanSawer", "#f4d03f", "WKWK PENURUT BANGET YA BANG 😂"],
			["Jalan mundur pelan sambil tetap waspada", 13, 1000, 2, "BudiGaming", "#58d68d", "IQ 200 nih bang Rudi!"],
			["Diam kaku gak gerak-gerak", -7, 0, 0, "BocilEpep", "#ec7063", "Woy jalan bang kok malah patung"]
		]
	},
	{
		"tanya": "[HOROR] Ada suara ketukan 3 kali di pintu kamarmu (tapi di dalam game)!",
		"opsi": [
			["Cek lubang intip pintu dengan tegang!", 16, 1300, 2, "Siti_99", "#f5b041", "IH ADA MATA NGINTIP BALIK BANG!!"],
			["Tanya: 'Siapa di luar? Paket COD ya?'", 15, 1200, 2, "Raka_ID", "#48c9b0", "Wkwk hantu antar paket COD 😂"],
			["Sembunyi di bawah kasur game", 8, 500, 1, "Nadia07", "#5dade2", "Aman bang ngumpet dulu aja"]
		]
	},
	{
		"tanya": "[HOROR] Kamu nemu ruang bawah tanah gelap tanpa tangga balik!",
		"opsi": [
			["Lompat turun: 'Demi penonton kita gas!'", 17, 1500, 2, "ProPlayer99", "#f4d03f", "GAS TERUS PANTANG MUNDUR!! 🔥"],
			["Senterin dulu ke bawah buat lihat apa isinya", 12, 900, 1, "MasAgus", "#5dade2", "Cek dulu bang siapa tau ada jebakan"],
			["Batal turun & muter-muter di atas", -8, 0, -1, "BocilEpep", "#ec7063", "Yah bosen bang muter mulu..."]
		]
	},
	{
		"tanya": "[HOROR] Cermin kamar mandi di game menampilkan sosok berdiri di belakangmu!",
		"opsi": [
			["Spontan teriak & langsung putar kamera 180°!", 17, 1400, 2, "DindaChan", "#af7ac5", "JANTUNGKU HAMPIR COPOT BANG!!"],
			["Pura-pura ngaca & sisiran santai", 15, 1200, 2, "KopiSusu", "#48c9b0", "WKWK hantunya bingung dicuekin 😂"],
			["Tutup layar pakai tangan", -6, 100, 0, "WargaKos", "#eb984e", "Kok ditutup bang gak kelihatan!"]
		]
	},
	{
		"tanya": "[HOROR] Musik latar game tiba-tiba berhenti total — tanda bahaya!",
		"opsi": [
			["Bilang pelan: 'Guys, kalau musik mati artinya...'", 16, 1300, 2, "BudiGaming", "#58d68d", "SIAP-SIAP JUMPSCARE GUYS!!"],
			["Langsung lari cari tempat persembunyian!", 13, 1000, 1, "ProPlayer99", "#5dade2", "Insting pro player nih!"],
			["Gak sadar & jalan santai sambil nyanyi", 10, 800, 1, "Raka_ID", "#f5b041", "Wkwk bentar lagi kaget nih pasti 😂"]
		]
	},
	{
		"tanya": "[HOROR] Kamu kehabisan obat penyembuh saat darah karakter tinggal 10%!",
		"opsi": [
			["Mode serius! Main stealth tanpa ketahuan!", 17, 1500, 2, "ProPlayer99", "#58d68d", "CLUTCH PARAH!! DEG-DEGAN BANGET!"],
			["Minta doa dari chat biar gak ketemu hantu", 14, 1000, 2, "Siti_99", "#af7ac5", "Bismillah lolos bang Rudi! 🙏"],
			["Pasrah & sengaja nabrak hantu", -7, 100, 0, "MasAgus", "#ec7063", "Yah kok nyerah bang..."]
		]
	},
	{
		"tanya": "[HOROR] Ada NPC misterius di game menawarkan kunci tapi suaranya aneh.",
		"opsi": [
			["Ambil kuncinya sambil ngobrol curiga!", 15, 1200, 2, "WargaKos", "#5dade2", "Hati-hati bang jangan-jangan jebakan!"],
			["Tanya pendapat chat: Ambil atau Jangan?", 16, 1300, 2, "Nadia07", "#58d68d", "AMBIL BANG! Pasti penting buat pintu!"],
			["Langsung tinggal pergi tanpa ambil", -8, 0, -1, "BudiGaming", "#ec7063", "Lah nanti gak bisa buka pintu bang!"]
		]
	},
	{
		"tanya": "[HOROR] Lift tua di rumah sakit game tiba-tiba macet di lantai 4!",
		"opsi": [
			["Pencet semua tombol lift sambil panik lucu!", 16, 1300, 2, "Raka_ID", "#48c9b0", "WKWK tombolnya dijadiin piano 😂"],
			["Cari celah di atap lift buat kabur", 14, 1100, 2, "ProPlayer99", "#58d68d", "Keren bang kayak film aksi!"],
			["Duduk pasrah nunggu di pojok lift", -7, 0, 0, "BocilEpep", "#ec7063", "Jangan bengong bang cari jalan!"]
		]
	},
	{
		"tanya": "[HOROR] Penonton bilang: 'Bang di belakang kursimu ada yang gerak tuh!'",
		"opsi": [
			["Ikutan noleh panik terus ketawa sadar dikerjain!", 17, 1400, 2, "Siti_99", "#f4d03f", "WKWKWK KENA PRANK CHAT BANG 😂"],
			["Balas: 'Itu cuma jaketku woy jangan nakutin!'", 14, 1000, 2, "KopiSusu", "#58d68d", "Haha hampir percaya tadi bang!"],
			["Jadi parno beneran & matiin game sebentar", -9, 0, -1, "MasAgus", "#ec7063", "Duh maaf bang cuma bercanda kok..."]
		]
	},
	{
		"tanya": "[HOROR] Kamu ketemu mesin ketik tua yang mengetik sendiri di game!",
		"opsi": [
			["Baca tiap huruf yang diketik sambil merinding!", 15, 1200, 2, "DindaChan", "#af7ac5", "Serem banget tulisannya..."],
			["Candaan: 'Wah bantu kerjain skripsiku dong!'", 16, 1300, 2, "WargaKos", "#48c9b0", "WKWK hantu disuruh ngetik skripsi 😂"],
			["Langsung lari keluar ruangan", 8, 500, 1, "BudiGaming", "#5dade2", "Kabur dulu cari aman bang!"]
		]
	},
	{
		"tanya": "[HOROR] Ada suara tawa anak kecil menggema di sekolah kosong game!",
		"opsi": [
			["Ikutin arah suaranya buat bongkar misteri!", 17, 1500, 2, "SultanSawer", "#f4d03f", "NYALI BAJA BANG RUDI!! 🔥"],
			["Jalan pelan sambil senter ke segala arah", 12, 900, 1, "MasAgus", "#5dade2", "Hati-hati bang cek kelas kiri kanan"],
			["Tutup telinga & lari balik ke gerbang", -6, 100, 0, "BocilEpep", "#ec7063", "Yah mundur lagi bang wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Kamu menemukan kamera CCTV di pos satpam game!",
		"opsi": [
			["Cek satu-satu semua layar CCTV kayak FNAF!", 16, 1400, 2, "BudiGaming", "#58d68d", "Wih vibes FNAF banget bang! Seru!"],
			["Pantau cuma kamera yang ada hantunya", 12, 900, 1, "ProPlayer99", "#5dade2", "Fokus pantau target bang!"],
			["Tinggalin pos satpam tanpa cek CCTV", -8, 0, -1, "Siti_99", "#ec7063", "Padahal bisa lihat posisi hantu bang!"]
		]
	},
	{
		"tanya": "[HOROR] Hantu di game muncul persis di depan pintu yang harus kamu lewati!",
		"opsi": [
			["Lempar botol kaca buat alihkan perhatiannya!", 17, 1500, 2, "ProPlayer99", "#58d68d", "TAKTIK JENIUS!! LOLOS MULUS!!"],
			["Tunggu dengan sabar sambil menahan napas", 13, 1000, 1, "DindaChan", "#af7ac5", "Aduh ikut nahan napas nih bang!"],
			["Tabrak lari lurus aja nekat!", 9, 800, 1, "Raka_ID", "#f5b041", "WKWK nekat banget bang Rudi 😂"]
		]
	},
	{
		"tanya": "[HOROR] Penonton request: 'Bang coba main tanpa pakai senter 30 detik!'",
		"opsi": [
			["Terima tantangan! Matiin senter di game!", 18, 1600, 2, "SultanSawer", "#f4d03f", "GOKIL GELAP TOTAL TAPI TETAP GAS!!"],
			["Matiin 10 detik aja biar gak nyasar", 12, 900, 1, "KopiSusu", "#58d68d", "Udah bikin deg-degan banget bang!"],
			["Tolak: 'Gak kelihatan apa-apa dong'", -5, 100, 0, "BocilEpep", "#eb984e", "Yah gak seru bang wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Lukisan tua di dinding game matanya ikut melirik ke arahmu!",
		"opsi": [
			["Balas melotot ke lukisannya di depan Facecam!", 16, 1300, 2, "Raka_ID", "#48c9b0", "WKWK adu tatap sama lukisan 😂"],
			["Amati lukisannya siapa tau ada tombol rahasia", 14, 1100, 2, "MasAgus", "#58d68d", "Beneran ada brankas di baliknya!"],
			["Cepat-cepat jalan lewat sambil merem", 6, 400, 0, "Nadia07", "#f1948a", "Sama bang aku juga merem haha"]
		]
	},
	{
		"tanya": "[HOROR] Kamu ketemu sumur tua di halaman belakang rumah game!",
		"opsi": [
			["Intip ke dalam sumur sambil nyenterin ke bawah!", 16, 1400, 2, "Siti_99", "#f4d03f", "JANGAN BANG NANTI ADA YANG NAIK!!"],
			["Lempar batu kecil buat tes kedalamannya", 12, 900, 1, "WargaKos", "#5dade2", "Cerdas bang cek dulu dari jauh"],
			["Langsung balik badan gak mau dekat sumur", 7, 400, 1, "KopiSusu", "#58d68d", "Paling aman jauhin sumur emang wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Radio tua di game tiba-tiba menyala memutar lagu sinden kuno!",
		"opsi": [
			["Dengerin sebentar biar penonton ikut merinding!", 16, 1300, 2, "DindaChan", "#af7ac5", "Bulu kudukku langsung berdiri bang!!"],
			["Langsung matiin radionya cepat-cepat!", 13, 1000, 1, "BudiGaming", "#58d68d", "Gercep banget bang matiinnya wkwk"],
			["Ikutan nyanyi biar gak takut", 15, 1200, 2, "Raka_ID", "#48c9b0", "WKWK hantunya malah bingung 😂"]
		]
	},
	{
		"tanya": "[HOROR] Kamu harus melewati jembatan kayu reyot di hutan berkabut!",
		"opsi": [
			["Jalan pelan sambil komentar dramatis!", 14, 1100, 2, "MasAgus", "#58d68d", "Awas patah kayunya bang!!"],
			["Lari sprint sekencangnya menyeberang!", 16, 1300, 2, "ProPlayer99", "#f4d03f", "GAS POL!! HAMPIR JATUH TADI!!"],
			["Ragu-ragu bolak-balik di ujung jembatan", -7, 0, 0, "BocilEpep", "#ec7063", "Nyebrang aja bang kelamaan..."]
		]
	},
	{
		"tanya": "[HOROR] Ada 3 kunci dengan warna beda di meja, tapi cuma 1 yang asli!",
		"opsi": [
			["Minta chat tebak: Merah, Emas, atau Berkarat?", 16, 1300, 2, "Nadia07", "#58d68d", "YANG BERKARAT BANG! Biasanya asli!"],
			["Ambil kunci Emas yang paling mencolok", 11, 800, 1, "Siti_99", "#f5b041", "Semoga bener kunci emasnya bang!"],
			["Ambil semua tapi tas game penuh", 6, 400, 0, "Raka_ID", "#eb984e", "Wkwk kebanyakan mungut barang bang"]
		]
	},
	{
		"tanya": "[HOROR] Tiba-tiba ada tulisan 'SAVE GAME?' muncul di tengah lorong sepi.",
		"opsi": [
			["Langsung Save! 'Kalau ada Save berarti ada Boss!'", 16, 1300, 2, "ProPlayer99", "#58d68d", "Valid 100% hukum game horor!"],
			["Gak usah Save biar makin menantang!", 15, 1400, 2, "SultanSawer", "#f4d03f", "HARDCORE MODE!! GOKIL BANG!!"],
			["Lupa Save & langsung jalan terus", -5, 200, 0, "BudiGaming", "#ec7063", "SAVE DULU BANG NANTI NGULANG!"]
		]
	},
	{
		"tanya": "[HOROR] Kamu ketemu kursi goyang yang bergerak sendiri di loteng!",
		"opsi": [
			["Bilang: 'Mbah, numpang lewat ya Mbah!'", 16, 1300, 2, "KopiSusu", "#48c9b0", "Sopan banget bang Rudi sama penghuni 😂"],
			["Periksa sekitar kursi siapa tau ada item", 13, 1000, 1, "MasAgus", "#5dade2", "Dapat kunci loteng tuh bang!"],
			["Langsung turun tangga buru-buru", 7, 400, 0, "Nadia07", "#f1948a", "Sama bang aku juga kabur haha"]
		]
	},
	{
		"tanya": "[HOROR] Layar game tiba-tiba bergetar dan penuh efek glitch merah!",
		"opsi": [
			["Tetap tenang & cari sumber gangguannya!", 15, 1200, 2, "ProPlayer99", "#58d68d", "Keren bang gak panik sama sekali!"],
			["Teriak: 'WADUH PC-KU KENAPA NIH?!' (bercanda)", 16, 1300, 2, "Raka_ID", "#f4d03f", "WKWK hampir ikut panik bang 😂"],
			["Pencet Alt+F4 gak sengaja", -12, 0, -1, "BocilEpep", "#ec7063", "YAH KOK MALAH KELUAR GAME BANG!"]
		]
	},
	{
		"tanya": "[HOROR] Hantu Boss muncul di ruangan terakhir dengan musik epic!",
		"opsi": [
			["Fokus penuh! Lawan Boss dengan strategi matang!", 18, 1700, 3, "SultanSawer", "#f4d03f", "BOSS FIGHT PALING SERU!! GG!! 🔥"],
			["Lari muter ruangan sambil cari kelemahan Boss", 14, 1100, 2, "BudiGaming", "#58d68d", "Tembak lampunya bang! Itu kelemahannya!"],
			["Panik pencet tombol asal-asalan", -5, 200, 0, "MasAgus", "#eb984e", "Tenang bang jangan panik!"]
		]
	},
	{
		"tanya": "[HOROR] Ada jam dinding di game yang jarumnya berputar mundur cepat!",
		"opsi": [
			["Bahas teori misteri waktunya bareng chat!", 15, 1200, 2, "WargaKos", "#5dade2", "Wah kayaknya ini time loop bang!"],
			["Cocokkan jamnya dengan petunjuk di buku", 13, 1000, 1, "Siti_99", "#58d68d", "Wih pinter langsung kebuka pintunya!"],
			["Abaikan & jalan terus tanpa peduli", -5, 100, 0, "DindaChan", "#eb984e", "Padahal itu puzzle utamanya bang"]
		]
	},
	{
		"tanya": "[HOROR] Penonton nanya: 'Bang gak takut nanti kebawa mimpi main ini?'",
		"opsi": [
			["Jawab pede: 'Aman, kan ada Pasukan RGB yang nemenin!'", 16, 1300, 2, "Nadia07", "#af7ac5", "Aww manis banget bang Rudi ❤️"],
			["Jawab jujur: 'Agak takut sih, tidur nyalain LED!'", 14, 1000, 2, "KopiSusu", "#48c9b0", "Wkwk sama bang aku juga gak berani gelap"],
			["Jawab sombong: 'Gak ada apa-apanya ini mah'", 6, 400, 0, "Raka_ID", "#f5b041", "Tadi aja loncat dari kursi bang wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Kamu ketemu ruangan penuh manekin yang menghadap ke dinding!",
		"opsi": [
			["Jalan pelan sambil awasin manekin jangan kedip!", 16, 1300, 2, "BudiGaming", "#58d68d", "AWAS BANG YANG BELAKANG GERAK!!"],
			["Coba dorong satu manekin buat ngetes", 14, 1100, 2, "Raka_ID", "#f4d03f", "Iseng banget bang Rudi wkwk"],
			["Mundur & cari jalan memutar lain", 9, 600, 1, "Siti_99", "#5dade2", "Bener bang cari aman aja"]
		]
	},
	{
		"tanya": "[HOROR] Pintu keluar sudah di depan mata, tapi ada satu item rahasia di belakang!",
		"opsi": [
			["Balik ambil item rahasia demi Good Ending!", 18, 1600, 3, "ProPlayer99", "#f4d03f", "TRUE ENDING HUNTER!! MANTAP!! 🔥"],
			["Langsung keluar aja yang penting selamat!", 11, 800, 1, "MasAgus", "#58d68d", "Yang penting lolos hidup-hidup bang!"],
			["Malah nyasar gak ketemu dua-duanya", -7, 100, 0, "BocilEpep", "#ec7063", "Wkwk malah nyasar lagi bang"]
		]
	},
	{
		"tanya": "[HOROR] Suara ketawa menyeramkan terdengar tepat dari sebelah kiri headset!",
		"opsi": [
			["Kaget menoleh ke kiri beneran di dunia nyata!", 17, 1400, 2, "DindaChan", "#af7ac5", "WKWK refleks noleh beneran bang 😂"],
			["Langsung senterin sisi kiri di dalam game", 13, 1000, 1, "BudiGaming", "#58d68d", "Audio 3D game-nya gila sih!"],
			["Kecilkan volume jadi 0% biar gak serem", -9, 0, -1, "SultanSawer", "#ec7063", "Yah jangan di-mute bang hilang seremnya"]
		]
	},
	{
		"tanya": "[HOROR] Kamu harus memperbaiki 3 sekring listrik di gudang gelap!",
		"opsi": [
			["Fokus cepat pasang semua sekring sambil tegang!", 16, 1300, 2, "ProPlayer99", "#58d68d", "Cepat banget tangannya bang!"],
			["Pasang 1 lalu sembunyi, main rapi & aman", 12, 900, 1, "WargaKos", "#5dade2", "Strategi sabar paling manjur!"],
			["Salah pasang terus kesetrum di game", 5, 300, 0, "Raka_ID", "#f5b041", "Wkwk malah kesetrum bang Rudi"]
		]
	},
	{
		"tanya": "[HOROR] Ada bayangan tangan muncul di balik tirai kamar mandi game!",
		"opsi": [
			["Buka tirainya cepat sambil teriak 'CI LUK BA!'", 17, 1500, 2, "KopiSusu", "#48c9b0", "WKWK hantunya dikagetin balik 😂"],
			["Intip pelan dari samping tirai", 12, 900, 1, "Siti_99", "#58d68d", "Deg-degan banget liatnya bang!"],
			["Langsung keluar kamar mandi & kunci pintu", 9, 600, 1, "Nadia07", "#5dade2", "Pintunya langsung dikunci dong wkwk"]
		]
	},
	{
		"tanya": "[HOROR] Di meja game ada kaset VHS bertuliskan 'JANGAN DIPUTAR'.",
		"opsi": [
			["Langsung putar kasetnya buat konten!", 17, 1500, 2, "SultanSawer", "#f4d03f", "Aturan #1 horor: dilarang = gas!! 🔥"],
			["Tanya chat dulu berani nonton gak", 14, 1000, 2, "DindaChan", "#af7ac5", "PUTAR BANG!! Kita nonton bareng!"],
			["Simpan aja di tas gak usah diputar", -6, 100, 0, "BocilEpep", "#ec7063", "Yah penasaran padahal bang..."]
		]
	},
	{
		"tanya": "[HOROR] Hujan petir di dalam game menyambar keras menerangi sosok di halaman!",
		"opsi": [
			["Pause 1 detik & tunjuk sosoknya ke penonton!", 15, 1200, 2, "BudiGaming", "#58d68d", "GILA DETIL BANGET BANG KELIHATAN!"],
			["Lari cepat tutup semua gorden jendela!", 13, 1000, 1, "MasAgus", "#5dade2", "Bener bang tutup gorden biar tenang"],
			["Gak lihat karena lagi baca chat", 5, 300, 0, "Raka_ID", "#f5b041", "BANG TADI ADA YANG BERDIRI DI LUAR!!"]
		]
	},
	{
		"tanya": "[HOROR] Kamu harus kabur lewat hutan berkabut dengan kompas rusak!",
		"opsi": [
			["Ikuti suara lonceng samar sebagai petunjuk!", 16, 1300, 2, "WargaKos", "#58d68d", "Tajam banget pendengarannya bang!"],
			["Tandai pohon yang dilewati biar gak muter-muter", 13, 1000, 2, "Siti_99", "#5dade2", "Keren kayak pramuka beneran!"],
			["Lari lurus terus sampai nabrak pagar", 4, 300, 0, "Raka_ID", "#eb984e", "Wkwk malah mentok pagar bang"]
		]
	},
	{
		"tanya": "[HOROR] Ada pesan misterius di HP karakter game: 'Aku di belakangmu.'",
		"opsi": [
			["Balas bercanda: 'Bawa gorengan gak?'", 16, 1400, 2, "KopiSusu", "#48c9b0", "WKWK hantunya disuruh bawa gorengan 😂"],
			["Langsung sprint lari ke ruangan terang!", 13, 1000, 1, "ProPlayer99", "#58d68d", "Refleks dewa langsung kabur!"],
			["Diam baca pesannya berulang-ulang", -6, 100, 0, "BocilEpep", "#ec7063", "LARI BANG JANGAN DIBACA DOANG!"]
		]
	},
	{
		"tanya": "[HOROR] Ending game horor akhirnya terbuka — penonton pada tegang!",
		"opsi": [
			["Beri reaksi epik & kasih rating jujur buat gamenya!", 17, 1500, 3, "SultanSawer", "#f4d03f", "REVIEW-NYA MANTAP! Ditunggu game berikutnya!"],
			["Tepuk tangan & ucapin makasih ke penonton yang nemenin", 15, 1200, 2, "Nadia07", "#58d68d", "Seru banget nemenin bang Rudi hari ini ❤️"],
			["Langsung matiin game tanpa komentar", -9, 0, -1, "MasAgus", "#ec7063", "Loh kok langsung ditutup bang..."]
		]
	}
]

# =====================================================================
# 2. KHUSUS STREAM: NGOBROL SANTAI / JUST CHATTING (50 Skenario Unik)
# =====================================================================
const EVENT_SANTAI = [
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang makanan warteg favorit abang apa?'",
		"opsi": [
			["Jawab semangat: 'Telor dadar + orek tempe!'", 14, 1000, 2, "WargaKos", "#58d68d", "SETUJU!! Menu wajib anak kos wkwk"],
			["Ajak chat debat: Bubur diaduk vs gak diaduk!", 17, 1300, 2, "Raka_ID", "#f4d03f", "GAK DIADUK GARIS KERAS BANG!! 🔥"],
			["Jawab singkat: 'Apa aja deh'", -6, 0, 0, "Siti_99", "#ec7063", "Yah singkat amat bang jawabnya..."]
		]
	},
	{
		"tanya": "[SANTAI] Nadia07 curhat di chat:\n'Bang lagi capek banget tugas numpuk...'",
		"opsi": [
			["Kasih semangat hangat & doa biar lancar!", 17, 1400, 2, "Nadia07", "#58d68d", "Makasih bang Rudi, jadi semangat lagi ❤️"],
			["Kasih tebak-tebakan receh biar dia ketawa", 14, 1000, 2, "DindaChan", "#af7ac5", "Wkwk receh tapi bikin senyum bang!"],
			["Bilang: 'Jangan curhat di sini dong'", -14, 0, -2, "Siti_99", "#ec7063", "Duh jahat amat bang jawabnya..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton minta cerita pengalaman paling kocak waktu sekolah!",
		"opsi": [
			["Cerita jujur & kocak sampai ketawa bareng!", 16, 1300, 2, "KopiSusu", "#48c9b0", "WKWKWK ngakak parah ceritanya bang 😂"],
			["Cerita singkat tapi ada pesan moralnya", 11, 800, 1, "MasAgus", "#5dade2", "Wah keren juga pengalamannya bang"],
			["Bilang: 'Lupa semua ah gak ada cerita'", -8, 0, 0, "BocilEpep", "#ec7063", "Yah gak seru bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang awalnya kenapa pengen jadi streamer?'",
		"opsi": [
			["Cerita tulus soal mimpi & berterima kasih ke fans", 18, 1500, 3, "SultanSawer", "#f4d03f", "RESPECT!! Kita dukung terus bang Rudi!"],
			["Bercanda: 'Biar ada temen ngobrol pas malam wkwk'", 13, 900, 2, "WargaKos", "#58d68d", "Sama bang, aku juga kesepian wkwk"],
			["Jawab: 'Ya cuma biar cepat kaya lah'", -10, 0, -1, "DindaChan", "#ec7063", "Waduh jujur banget tapi agak kaget..."]
		]
	},
	{
		"tanya": "[SANTAI] Chat minta sesi Q&A cepat 5 pertanyaan random!",
		"opsi": [
			["Gas! Jawab cepat semua pertanyaan chat!", 16, 1300, 2, "BudiGaming", "#58d68d", "YEAY pertanyaanku dibaca bang!!"],
			["Pilih 2 pertanyaan paling unik buat dibahas dalam", 12, 900, 1, "Siti_99", "#5dade2", "Asik pembahasannya nyambung banget"],
			["Tolak: 'Capek ah baca chat'", -12, 0, -1, "BocilEpep", "#ec7063", "Loh kan ini stream ngobrol bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang lebih suka kucing atau anjing?'",
		"opsi": [
			["Jawab: 'Kucing oren! Soalnya bar-bar lucu!'", 15, 1100, 2, "DindaChan", "#af7ac5", "Wkwk tim kucing oren hadir!! 🐱"],
			["Jawab: 'Dua-duanya lucu asal jangan gigit!'", 11, 800, 1, "Nadia07", "#58d68d", "Bener juga sih bang haha"],
			["Jawab: 'Gak suka hewan sama sekali'", -5, 100, 0, "KopiSusu", "#eb984e", "Oh gitu ya bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Dimas_21 tanya: 'Bang kasih tips biar pede ngomong di kamera!'",
		"opsi": [
			["Kasih 3 tips praktis + semangatin dia!", 16, 1200, 2, "Dimas_21", "#58d68d", "Makasih ilmunya bang Rudi! Auto subs!"],
			["Bilang: 'Anggap kamera itu temen deket aja'", 11, 800, 1, "WargaKos", "#f5b041", "Simpel tapi ngena banget bang!"],
			["Bilang: 'Ya tinggal ngomong aja susah amat'", -12, 0, -1, "Siti_99", "#ec7063", "Ngegas amat bang jawabnya..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton minta kamu kasih nilai (1-10) ide game buatan mereka!",
		"opsi": [
			["Kasih review detail & pujian yang membangun!", 17, 1400, 2, "ProPlayer99", "#58d68d", "Wah makasih masukannya bang!!"],
			["Kasih nilai lucu: '9/10, kurang mie instan!'", 13, 900, 2, "Raka_ID", "#f5b041", "Wkwk harus banget ada mie instan ya 😂"],
			["Kasih nilai 2/10 semua tanpa alasan", -12, 0, -2, "BudiGaming", "#ec7063", "Jahat amat bang nilainya..."]
		]
	},
	{
		"tanya": "[SANTAI] Chat rame bahas film/anime paling bagus ditonton pas hujan!",
		"opsi": [
			["Rekomendasiin film favorit + bahas serunya!", 14, 1000, 2, "KopiSusu", "#48c9b0", "Langsung masuk watchlist malam ini!"],
			["Tanya balik rekomendasi terbaik dari penonton", 13, 900, 2, "Nadia07", "#af7ac5", "Coba nonton ini bang, bagus banget!"],
			["Bilang: 'Aku gak pernah nonton apa-apa'", -4, 100, 0, "MasAgus", "#eb984e", "Oh gitu, lanjut topik lain bang"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton ingetin: 'Bang jangan lupa minum air putih!'",
		"opsi": [
			["Langsung minum & ajak semua chat ikut minum!", 15, 1100, 2, "Siti_99", "#58d68d", "Hydration check! Makasih udah ngingetin!"],
			["Bilang makasih sambil senyum ke Facecam", 10, 700, 1, "DindaChan", "#af7ac5", "Sama-sama bang, jaga kesehatan ya!"],
			["Cuek: 'Gak haus kok santai'", -4, 100, 0, "WargaKos", "#eb984e", "Jangan lupa jaga kesehatan bang~"]
		]
	},
	{
		"tanya": "[SANTAI] Ada penonton ulang tahun hari ini dan minta diucapin!",
		"opsi": [
			["Ucapin meriah + nyanyiin Happy Birthday singkat!", 18, 1600, 3, "Nadia07", "#f4d03f", "MAKASIH BANYAK BANG RUDI!! TERHARU 😭❤️"],
			["Ucapin selamat ulang tahun dengan ramah", 12, 800, 1, "MasAgus", "#58d68d", "HBD ya buat yang ultah!"],
			["Lewatin aja gak usah diucapin", -11, 0, -1, "Siti_99", "#ec7063", "Yah kasihan padahal lagi ultah..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang kalau 10.000 Subs mau bikin acara apa?'",
		"opsi": [
			["Janji bikin live spesial 12 jam + mabar bareng!", 17, 1400, 2, "ProPlayer99", "#f4d03f", "SIAP NUNGGUIN 10K SUBS BANG!! 🔥"],
			["Janji bikin giveaway kecil buat penonton setia", 15, 1200, 2, "BocilEpep", "#58d68d", "ASIKK aku pantau terus channel-nya!"],
			["Jawab: 'Ah kayaknya gak bakal nyampe'", -8, 0, -1, "DindaChan", "#ec7063", "Harus optimis dong bang!"]
		]
	},
	{
		"tanya": "[SANTAI] Chat mulai debat panas: 'Tim Mie Goreng atau Mie Kuah?'",
		"opsi": [
			["Jawab diplomatis: 'Mie Goreng + telor setengah matang!'", 16, 1200, 2, "WargaKos", "#58d68d", "PERPADUAN SURGA DUNIA BANG!!"],
			["Jawab: 'Mie Kuah pas hujan gak ada obat!'", 14, 1000, 2, "KopiSusu", "#48c9b0", "Tim Mie Kuah merapat!! 🍜"],
			["Jawab: 'Dua-duanya gak enak'", -9, 0, -1, "Raka_ID", "#ec7063", "Wah pernyataan kontroversial bang wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang lebih pilih kopi hitam atau es teh manis?'",
		"opsi": [
			["Jawab: 'Kopi susu biar melek ngonten!'", 14, 1000, 2, "KopiSusu", "#f5b041", "Kopi susu garis keras hadir!! ☕"],
			["Jawab: 'Es teh manis jumbo Rp 3.000 paling mantap!'", 16, 1200, 2, "BudiGaming", "#58d68d", "WKWK es teh jumbo penyelamat hidup!"],
			["Jawab: 'Gak suka minuman dingin'", 4, 300, 0, "MasAgus", "#5dade2", "Bagus bang lebih sehat air hangat"]
		]
	},
	{
		"tanya": "[SANTAI] Ada penonton baru bingung cara mulai belajar bikin game!",
		"opsi": [
			["Kasih semangat: 'Mulai aja dari Godot, gratis & seru!'", 17, 1400, 2, "Dimas_21", "#58d68d", "Wah langsung aku download Godot bang!"],
			["Bilang: 'Mulai dari proyek kecil dulu biar gak pusing'", 13, 900, 2, "MasAgus", "#5dade2", "Setuju bang yang penting konsisten"],
			["Bilang: 'Susah banget, gak usah dicoba'", -12, 0, -2, "Dimas_21", "#ec7063", "Yah padahal baru mau belajar..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton ngajak main tebak-tebakan bapak-bapak di chat!",
		"opsi": [
			["Ladenin! Lempar 2 tebak-tebakan super receh!", 17, 1400, 2, "Raka_ID", "#f4d03f", "WKWKWK RECEH BANGET TAPI NGAKAK 😂"],
			["Tebak jawaban dari chat sambil ketawa geli", 13, 900, 2, "Siti_99", "#58d68d", "Haha ketawanya bang Rudi nular!"],
			["Bilang: 'Garing ah gak lucu'", -9, 0, -1, "BocilEpep", "#ec7063", "Yah padahal biar rame bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang negara impian yang pengen dikunjungi mana?'",
		"opsi": [
			["Jawab: 'Jepang! Mau lihat Akihabara & makan ramen!'", 15, 1100, 2, "DindaChan", "#af7ac5", "Sama bang! Pengen ke Jepang juga!"],
			["Jawab: 'Keliling Indonesia dulu, Bali & Raja Ampat!'", 16, 1200, 2, "Nadia07", "#58d68d", "Bangga Indonesia! Keren banget bang!"],
			["Jawab: 'Di kamar aja udah cukup'", 8, 500, 1, "WargaKos", "#f5b041", "Kaum rebahan sejati wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton curhat lagi patah hati habis diputusin pacarnya.",
		"opsi": [
			["Kasih nasihat bijak + bilang 'Di sini banyak temen!'", 17, 1400, 2, "Siti_99", "#58d68d", "Bang Rudi cocok jadi motivator ❤️"],
			["Bercanda halus biar dia gak sedih lagi", 13, 900, 2, "Raka_ID", "#48c9b0", "Semangat bro! Mending mabar aja!"],
			["Ketawain dia di depan semua penonton", -15, 0, -2, "DindaChan", "#ec7063", "Waduh jangan diketawain dong bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Chat nanya: 'Bang lebih suka bangun pagi atau begadang?'",
		"opsi": [
			["Jawab: 'Tim begadang tapi besoknya nyesel wkwk'", 16, 1200, 2, "WargaKos", "#f5b041", "RELATE 1000% BANG!! 😂"],
			["Jawab: 'Usahain tidur cukup biar stamina 100%!'", 13, 900, 1, "MasAgus", "#58d68d", "Contoh yang baik nih buat penonton!"],
			["Jawab: 'Gak pernah tidur aku mah'", 7, 400, 1, "BocilEpep", "#5dade2", "Robot kali bang gak tidur wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang kalau bisa punya 1 kekuatan super mau apa?'",
		"opsi": [
			["Jawab: 'Teleportasi! Biar gak pernah kena macet!'", 16, 1200, 2, "KopiSusu", "#48c9b0", "Setuju bang! Anti macet & hemat bensin!"],
			["Jawab: 'Bisa hentikan waktu biar bisa tidur lama!'", 15, 1100, 2, "Nadia07", "#af7ac5", "Wkwk mimpi semua orang tuh bang!"],
			["Jawab: 'Gak mau punya kekuatan apa-apa'", -5, 100, 0, "BudiGaming", "#eb984e", "Kurang seru jawabannya bang wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Ada penonton mau mulai diet tapi susah nahan gorengan!",
		"opsi": [
			["Ketawa: 'Gorengan hangat + cabe rawit emang ujian terberat!'", 16, 1300, 2, "Raka_ID", "#f4d03f", "WKWK bener banget gak bisa nolak 😂"],
			["Kasih tips sehat: kurangi pelan-pelan & olahraga", 12, 900, 1, "Siti_99", "#58d68d", "Makasih tipsnya bang Rudi!"],
			["Bilang: 'Gak usah diet, makan terus aja'", 9, 600, 1, "WargaKos", "#f5b041", "Ajaran sesat tapi enak bang wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang tipe HP atau PC pertama yang abang punya apa?'",
		"opsi": [
			["Cerita nostalgia PC kentang zaman dulu!", 16, 1300, 2, "BudiGaming", "#58d68d", "Nostalgia banget main game di PC kentang!"],
			["Cerita sambil bersyukur sekarang udah punya setup keren", 14, 1100, 2, "MasAgus", "#5dade2", "Keren banget perjalanannya bang!"],
			["Bilang: 'Rahasia gak boleh tau'", -7, 0, 0, "BocilEpep", "#ec7063", "Yah rahasia amat bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton minta kamu kasih 1 kata penyemangat buat minggu ini!",
		"opsi": [
			["Bilang tulus: 'Pelan-pelan gak apa-apa, yang penting jalan!'", 18, 1500, 3, "DindaChan", "#af7ac5", "Quotes terbaik malam ini!! Makasih bang ❤️"],
			["Teriak semangat: 'GAS POL PANTANG MENYERAH!!'", 15, 1100, 2, "ProPlayer99", "#f4d03f", "SIAP BANG!! SEMANGAT!! 🔥"],
			["Bilang: 'Ya gitu deh jalani aja'", -5, 100, 0, "Siti_99", "#eb984e", "Kok lemes banget bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Chat lagi bahas nostalgia jajanan SD zaman dulu!",
		"opsi": [
			["Sebutin: 'Telur gulung, lidi-lidian, sama es gabus!'", 17, 1400, 2, "WargaKos", "#58d68d", "AUTO LAPER BANG TELUR GULUNG!! 🤤"],
			["Tanya balik jajanan favorit masa kecil penonton", 14, 1000, 2, "Nadia07", "#f5b041", "Cilor sama papeda paling enak bang!"],
			["Bilang: 'Aku gak pernah jajan waktu SD'", -4, 100, 0, "Raka_ID", "#eb984e", "Masa sih bang gak pernah jajan wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang hobi lain selain main PC apa?'",
		"opsi": [
			["Jawab: 'Main gitar & dengerin band indie!'", 15, 1100, 2, "Dimas_21", "#af7ac5", "Pantesan di kamar ada gitar & poster band!"],
			["Jawab: 'Dekorasi kamar & ngoprek teknologi!'", 14, 1000, 2, "KopiSusu", "#48c9b0", "Kelihatan dari kamarnya estetik banget!"],
			["Jawab: 'Cuma rebahan doang'", 9, 600, 1, "BocilEpep", "#f5b041", "Hobi sejuta umat bang wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang lebih enak hujan deras atau cuaca cerah?'",
		"opsi": [
			["Jawab: 'Hujan sore sambil ngopi & live stream!'", 16, 1200, 2, "KopiSusu", "#48c9b0", "Vibes paling nyaman sedunia bang! 🌧️☕"],
			["Jawab: 'Cerah dong biar jemuran kering!'", 14, 1000, 2, "Siti_99", "#58d68d", "Wkwk pikiran anak mandiri banget bang 😂"],
			["Jawab: 'Gak peduli cuaca di luar'", -4, 100, 0, "MasAgus", "#eb984e", "Hehe bener juga sih di dalam kamar"]
		]
	},
	{
		"tanya": "[SANTAI] Ada penonton yang besok mau ujian sekolah/kuliah dan grogi!",
		"opsi": [
			["Doain sukses + kasih tips tidur cukup malam ini!", 17, 1400, 2, "Nadia07", "#58d68d", "Aamiin makasih bang Rudi! Habis ini tidur!"],
			["Bercanda: 'Jangan lupa bawa pulpen, jangan cuma bawa doa!'", 15, 1100, 2, "Raka_ID", "#f5b041", "Wkwk bener juga bang jangan lupa pulpen 😂"],
			["Bilang: 'Santai aja paling gampang'", 5, 300, 0, "Dimas_21", "#5dade2", "Semoga beneran gampang ya bang!"]
		]
	},
	{
		"tanya": "[SANTAI] Chat minta kamu tebak usia rata-rata penonton di live ini!",
		"opsi": [
			["Tebak lucu: 'Umur boleh 20-an tapi jiwa masih 15!'", 16, 1200, 2, "WargaKos", "#48c9b0", "WKWK KETAHUAN BANGET BANG 😂"],
			["Ajak penonton ketik asal kota masing-masing!", 17, 1300, 2, "BudiGaming", "#58d68d", "Bandung hadir! Surabaya hadir! Medan hadir!"],
			["Bilang: 'Pasti bocil semua nih'", -10, 0, -1, "MasAgus", "#ec7063", "Woy aku udah kerja bang wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang kalau dapat uang Rp 1 Miliar mau buat apa?'",
		"opsi": [
			["Jawab: 'Bikin studio keren & bantu keluarga dulu!'", 17, 1400, 3, "SultanSawer", "#f4d03f", "Mulia banget niatnya bang! Aamiin!"],
			["Jawab: 'Beli PC spek dewa + traktir semua penonton!'", 16, 1300, 2, "BocilEpep", "#58d68d", "CATAT YA BANG TRAKTIR PENONTON!!"],
			["Jawab: 'Simpan di bawah kasur aja'", 9, 600, 1, "Raka_ID", "#f5b041", "Wkwk nanti kasurnya ketinggian bang 😂"]
		]
	},
	{
		"tanya": "[SANTAI] Chat lagi bahas olahraga favorit buat jaga badan tetap fit.",
		"opsi": [
			["Jawab: 'Badminton! Seru banget main bareng temen!'", 15, 1100, 2, "ProPlayer99", "#58d68d", "Badminton emang olahraga sejuta umat!"],
			["Jawab: 'Jogging pagi atau push-up 10x di kamar!'", 13, 900, 1, "MasAgus", "#5dade2", "Mantap bang biar gak jompo duduk mulu!"],
			["Jawab: 'Olahraga jari di keyboard aja cukup'", 11, 800, 1, "BudiGaming", "#f5b041", "Wkwk atlet e-sports sejati bang 😂"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang suka baca buku atau komik gak?'",
		"opsi": [
			["Sebutin komik/manga favorit yang seru banget!", 15, 1100, 2, "DindaChan", "#af7ac5", "Wah satu selera kita bang!!"],
			["Tunjukin rak buku di kamar & cerita sedikit", 14, 1000, 2, "Siti_99", "#58d68d", "Keren banget rak bukunya rapi!"],
			["Jawab: 'Pusing liat tulisan banyak'", 6, 400, 0, "Raka_ID", "#eb984e", "Sama bang langsung ngantuk wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang kalau lagi stres biasanya ngapain?'",
		"opsi": [
			["Jawab: 'Matiin lampu, nyalain RGB, terus dengerin musik!'", 17, 1300, 2, "KopiSusu", "#48c9b0", "Vibes healing paling ampuh bang! ✨"],
			["Jawab: 'Tidur sebentar biar pikiran segar lagi'", 13, 900, 1, "Nadia07", "#58d68d", "Bener banget tidur itu obat terbaik!"],
			["Jawab: 'Gak pernah stres aku mah'", 6, 400, 0, "MasAgus", "#5dade2", "Mantap bang mental kuat!"]
		]
	},
	{
		"tanya": "[SANTAI] Chat nanya: 'Bang lebih suka pantai atau gunung buat liburan?'",
		"opsi": [
			["Jawab: 'Pantai! Liat aja wallpaper PC-ku pantai!'", 16, 1200, 2, "Siti_99", "#48c9b0", "Pantesan wallpapernya Nusa Penida! 🏖️"],
			["Jawab: 'Gunung! Udaranya dingin enak buat ngopi!'", 14, 1000, 2, "WargaKos", "#58d68d", "Tim gunung hadir!! Sejuk banget!"],
			["Jawab: 'Mall aja yang ada AC-nya'", 11, 800, 1, "DindaChan", "#f5b041", "Wkwk realistis banget bang 😂"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton minta kamu sapa penonton yang lagi nonton diam-diam (lurker)!",
		"opsi": [
			["Sapa hangat: 'Halo tim silent reader, makasih udah nemenin!'", 17, 1400, 3, "WargaKos", "#58d68d", "Akhirnya tim silent reader disapa 😭❤️"],
			["Bercanda: 'Yang cuma ngintip ayo ketik angka 1!'", 15, 1100, 2, "Raka_ID", "#f4d03f", "1 1 1 1 1 HADIR BANG!!"],
			["Bilang: 'Kalau gak komen ngapain nonton'", -13, 0, -2, "Siti_99", "#ec7063", "Yah padahal lagi sambil kerja bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang paling takut sama hewan apa?'",
		"opsi": [
			["Jawab jujur: 'Kecoa terbang! Semua orang langsung lari!'", 17, 1400, 2, "BudiGaming", "#f4d03f", "WKWK KECOA TERBANG MUSUH SEMUA UMAT 😂"],
			["Jawab: 'Cicak jatuh ke meja pas lagi fokus!'", 15, 1100, 2, "Nadia07", "#af7ac5", "Ihh bener banget bikin kaget!!"],
			["Jawab: 'Gak takut sama hewan apapun'", 7, 400, 0, "ProPlayer99", "#5dade2", "Kuat banget bang Rudi!"]
		]
	},
	{
		"tanya": "[SANTAI] Ada penonton bingung pilih jurusan kuliah: IT atau Desain?",
		"opsi": [
			["Kasih saran bijak: 'Ikutin yang paling kamu betah ngerjainnya!'", 16, 1200, 2, "Dimas_21", "#58d68d", "Makasih sarannya bang, jadi tercerahkan!"],
			["Bilang: 'Bikin game aja, dapet IT sama Desain sekaligus!'", 17, 1300, 2, "ProPlayer99", "#f4d03f", "BENER BANGET BANG!! Paket komplit!"],
			["Bilang: 'Gak usah kuliah aja'", -11, 0, -1, "MasAgus", "#ec7063", "Waduh jangan gitu dong sarannya bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang jam tidur paling malam pernah jam berapa?'",
		"opsi": [
			["Ngaku: 'Pernah sampai subuh keasyikan ngoprek PC!'", 15, 1100, 2, "WargaKos", "#f5b041", "Sama bang, tau-tau udah ada ayam berkokok 😂"],
			["Jawab: 'Maksimal jam 11 biar besok tetap fit!'", 12, 800, 1, "Siti_99", "#58d68d", "Disiplin banget bang!"],
			["Jawab: 'Gak inget ah'", -5, 100, 0, "BocilEpep", "#eb984e", "Yah singkat amat bang"]
		]
	},
	{
		"tanya": "[SANTAI] Chat lagi bahas kebiasaan unik orang Indonesia di rumah.",
		"opsi": [
			["Sebutin: 'Kaleng biskuit isinya rengginang / alat jahit!'", 17, 1400, 2, "Raka_ID", "#f4d03f", "WKWKWK PRANK TERBESAR SEPANJANG MASA 😂"],
			["Sebutin: 'Kipas angin harus angka 3 baru bisa tidur!'", 15, 1100, 2, "KopiSusu", "#48c9b0", "Relate parah bang!!"],
			["Bilang: 'Gak ada yang unik ah'", -6, 0, 0, "Nadia07", "#ec7063", "Yah padahal banyak yang lucu bang"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang lebih suka nasi goreng atau sate ayam?'",
		"opsi": [
			["Jawab: 'Nasi goreng tek-tek malam hari juara!'", 16, 1200, 2, "BudiGaming", "#58d68d", "Denger bunyi tek-tek langsung laper!"],
			["Jawab: 'Sate ayam bumbu kacang + lontong!'", 15, 1100, 2, "MasAgus", "#f5b041", "Mantap banget bang jadi pengen beli!"],
			["Jawab: 'Lagi gak laper bahas lain aja'", -5, 100, 0, "WargaKos", "#eb984e", "Oke bang ganti topik~"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton baru bilang dia terinspirasi mau mulai channel sendiri!",
		"opsi": [
			["Semangatin penuh: 'Mulai aja sekarang, aku dukung!'", 17, 1400, 3, "Dimas_21", "#58d68d", "Makasih bang Rudi! Bakal aku mulai besok!"],
			["Kasih tips: 'Kuncinya konsisten & nikmati prosesnya'", 14, 1000, 2, "Siti_99", "#5dade2", "Setuju banget bang!"],
			["Bilang: 'Saingan udah banyak, susah'", -12, 0, -2, "Dimas_21", "#ec7063", "Yah malah dipatahin semangatnya..."]
		]
	},
	{
		"tanya": "[SANTAI] Chat nanya: 'Bang suka warna apa buat lampu RGB kamar?'",
		"opsi": [
			["Jawab: 'Perpaduan biru cyan + pink ungu paling estetik!'", 16, 1200, 2, "DindaChan", "#af7ac5", "Iya bang vibes cyberpunk-nya dapet banget!"],
			["Jawab: 'Merah neon biar kelihatan keren & berani!'", 14, 1000, 2, "ProPlayer99", "#ec7063", "Keren banget neon merah di dindingnya!"],
			["Jawab: 'Lampu putih biasa aja udah cukup'", 7, 400, 0, "MasAgus", "#5dade2", "Biar terang ya bang wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton ajak main sambung kata cepat di Live Chat!",
		"opsi": [
			["Gas! Mulai dengan kata 'KOPI' dan baca cepat chat!", 17, 1300, 2, "Raka_ID", "#48c9b0", "PI-SANG! SANG-KAR! Seru banget bang!!"],
			["Ikut main 2 putaran singkat biar makin akrab", 13, 900, 2, "Nadia07", "#58d68d", "Haha asik banget main bareng chat!"],
			["Tolak: 'Ribet ah nanti chat-nya kecepetan'", -7, 0, 0, "BocilEpep", "#ec7063", "Yah padahal seru bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang pernah gak ketiduran pas lagi ngedit video?'",
		"opsi": [
			["Ketawa: 'Sering! Bangun-bangun pipi ada bekas keyboard!'", 17, 1400, 2, "WargaKos", "#f4d03f", "WKWKWK CAP KEYBOARD DI PIPI 😂😂"],
			["Jawab: 'Pernah, terus lupa di-save lagi!'", 15, 1100, 2, "BudiGaming", "#ec7063", "Aduh sakit banget itu lupa Ctrl+S!!"],
			["Jawab: 'Gak pernah, aku selalu fokus'", 8, 500, 1, "MasAgus", "#5dade2", "Profesional banget bang!"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang kalau disuruh pilih: Kaya tapi sibuk, atau Cukup tapi bebas?'",
		"opsi": [
			["Jawab bijak: 'Kaya dari hobi yang kita suka biar bahagia!'", 17, 1400, 2, "SultanSawer", "#f4d03f", "Jawaban paling keren bang Rudi! ✨"],
			["Jawab: 'Cukup tapi punya waktu buat keluarga & santai'", 15, 1100, 2, "Siti_99", "#58d68d", "Bener banget ketenangan itu mahal!"],
			["Jawab: 'Yang penting duit banyak titik!'", 9, 600, 1, "Raka_ID", "#f5b041", "Wkwk realistis banget bang 😂"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton minta kamu bacain pantun penutup buat mereka!",
		"opsi": [
			["Bikin pantun kocak: 'Ke pasar beli kedondong, jangan lupa subscribe dong!'", 17, 1400, 3, "KopiSusu", "#48c9b0", "CAKEPPP!! AUTO SUBSCRIBE BANG!! 😂"],
			["Bikin pantun ramah tentang persahabatan", 13, 900, 2, "Nadia07", "#af7ac5", "Cakep banget pantunnya bang Rudi!"],
			["Bilang: 'Gak bisa bikin pantun ah'", -6, 0, 0, "BocilEpep", "#ec7063", "Yah gak seru bang..."]
		]
	},
	{
		"tanya": "[SANTAI] Chat nanya: 'Bang nama kucing peliharaan impian abang siapa?'",
		"opsi": [
			["Jawab lucu: 'Mau kukasih nama Cendol atau Cilok!'", 16, 1200, 2, "DindaChan", "#af7ac5", "Wkwk gemes banget nama Cilok!! 🐱"],
			["Jawab: 'Namanya Pixel biar cocok sama dunia game!'", 15, 1100, 2, "BudiGaming", "#58d68d", "Keren banget nama Pixel!"],
			["Jawab: 'Belum kepikiran'", 4, 200, 0, "MasAgus", "#eb984e", "Nanti kalau punya kasih tau ya bang"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton nanya: 'Bang lebih suka belanja online atau langsung ke toko?'",
		"opsi": [
			["Jawab: 'Online! Tinggal klik sambil rebahan, paket datang!'", 15, 1100, 2, "WargaKos", "#58d68d", "Apalagi pas ada gratis ongkir bang!"],
			["Jawab: 'Ke toko langsung biar bisa lihat barangnya!'", 12, 800, 1, "Siti_99", "#5dade2", "Bener bang biar gak zonk ukurannya"],
			["Jawab: 'Gak pernah belanja'", 4, 200, 0, "Raka_ID", "#f5b041", "Hemat banget bang Rudi wkwk"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton bilang: 'Bang suara abang adem banget buat nemenin kerja!'",
		"opsi": [
			["Ucapin makasih tulus & semangatin kerjanya!", 16, 1300, 2, "KopiSusu", "#58d68d", "Makasih bang! Kerjaan jadi gak kerasa berat!"],
			["Bercanda: 'Siap jadi radio 24 jam buat kalian!'", 15, 1100, 2, "Nadia07", "#48c9b0", "Boleh banget bang Rudi FM!! 📻"],
			["Jawab datar: 'Oh makasih'", 4, 200, 0, "MasAgus", "#eb984e", "Hehe singkat banget bang"]
		]
	},
	{
		"tanya": "[SANTAI] Chat nanya: 'Bang barang paling berguna di kamar abang apa?'",
		"opsi": [
			["Jawab: 'PC buat berkarya & Kasur buat recharge stamina!'", 16, 1200, 2, "ProPlayer99", "#58d68d", "Kombo sempurna seorang streamer!"],
			["Jawab: 'Saklar lampu! Sekali klik kamar langsung jadi RGB!'", 15, 1100, 2, "DindaChan", "#af7ac5", "Bener banget langsung berubah vibes-nya! ✨"],
			["Jawab: 'Semuanya biasa aja'", -5, 100, 0, "BocilEpep", "#ec7063", "Padahal kamarnya keren banget bang!"]
		]
	},
	{
		"tanya": "[SANTAI] Penonton tanya: 'Bang kalau bikin collab impian pengen sama siapa?'",
		"opsi": [
			["Jawab: 'Sama penonton setia di sini buat mabar bareng!'", 18, 1500, 3, "BudiGaming", "#f4d03f", "WAAAH SIAP ANTRI MABAR BANG!! 🔥"],
			["Jawab: 'Sama streamer musik biar bisa konser bareng!'", 14, 1000, 2, "Nadia07", "#af7ac5", "Pasti bakal pecah banget tuh collab!"],
			["Jawab: 'Lebih enak solo terus aja'", 5, 300, 0, "MasAgus", "#5dade2", "Solo juga tetap seru kok bang!"]
		]
	}
]

# =====================================================================
# 3. KHUSUS STREAM: COVER MUSIK & GITAR (50 Skenario Unik)
# =====================================================================
const EVENT_MUSIK = [
	{
		"tanya": "[MUSIK] Penonton rame request lagu galau akustik buat malam hari!",
		"opsi": [
			["Mainkan penuh penghayatan dengan petikan lembut!", 17, 1400, 3, "DindaChan", "#af7ac5", "ADUH BAPER BANGET SUARANYA BANG 😭🎵"],
			["Mainkan versi agak ceria biar gak terlalu sedih", 12, 900, 2, "KopiSusu", "#48c9b0", "Enak banget aransemennya bang!"],
			["Tolak: 'Gak hafal lagunya ah'", -8, 0, -1, "Siti_99", "#ec7063", "Yah padahal lagi pengen denger itu..."]
		]
	},
	{
		"tanya": "[MUSIK] Di tengah lagu, kamu sempat lupa 1 kunci gitar!",
		"opsi": [
			["Improvisasi mulus sambil senyum santai!", 16, 1300, 2, "ProPlayer99", "#58d68d", "Wah gak kelihatan salah, keren banget!"],
			["Ketawa jujur: 'Waduh lupa chord guys, ulang ya!'", 14, 1000, 2, "Raka_ID", "#f5b041", "Haha santai bang justru natural banget!"],
			["Kesal & berhenti main gitarnya", -12, 0, -1, "MasAgus", "#ec7063", "Loh kok berhenti bang, lanjut aja..."]
		]
	},
	{
		"tanya": "[MUSIK] SultanSawer request lagu rock energik dengan solo gitar!",
		"opsi": [
			["GAS! Genjreng penuh semangat + gaya rockstar!", 19, 2200, 3, "SultanSawer", "#f4d03f", "[SAWERIA] GOKIL SOLO GITARNYA!! 🎸🔥"],
			["Mainkan versi akustik santai tapi tetap keren", 12, 1000, 2, "BudiGaming", "#58d68d", "Versi akustiknya adem banget bang!"],
			["Bilang: 'Susah banget, skip aja'", -7, 0, 0, "SultanSawer", "#eb984e", "Oke deh bang ganti lagu lain aja"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu ajarin 3 kunci gitar dasar buat pemula!",
		"opsi": [
			["Tunjukin pelan-pelan ke Facecam (G - C - D)!", 16, 1200, 3, "Nadia07", "#58d68d", "Jelas banget bang! Makasih ilmunya!"],
			["Sebutin kunci dasarnya sambil mainin contoh lagu", 12, 900, 2, "Dimas_21", "#5dade2", "Oh ternyata gampang ya chord-nya!"],
			["Bilang: 'Cari tutorial di tempat lain aja'", -13, 0, -2, "Nadia07", "#ec7063", "Duh pelit ilmu amat bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Suara gitarnya sedikit fals (kurang stem) pas baru mulai!",
		"opsi": [
			["Stem cepat sambil ngobrol lucu sama penonton", 13, 900, 2, "KopiSusu", "#48c9b0", "Kupingnya tajam banget langsung sadar!"],
			["Stem teliti dulu 10 detik biar hasil maksimal", 10, 700, 1, "MasAgus", "#5dade2", "Mantap bang kualitas nomor satu!"],
			["Biarin aja fals terus main", -14, 0, -2, "Raka_ID", "#ec7063", "Aduh ngilu bang nadanya fals wkwk"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton ajak nyanyi bareng bagian reff lagu legendaris Indonesia!",
		"opsi": [
			["Ajak semua chat ketik lirik & nyanyi kencang!", 18, 1500, 3, "WargaKos", "#f4d03f", "WOOOH KONSER ONLINE DI KAMAR!! 🎤🔥"],
			["Mainkan instrumennya pelan biar chat ikut nyanyi", 13, 1000, 2, "Siti_99", "#58d68d", "Seru banget kayak nongkrong bareng!"],
			["Nyanyi pelan banget tanpa semangat", -8, 0, -1, "BocilEpep", "#ec7063", "Kurang semangat nih bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton tantang kamu bikin lagu dadakan dari kata-kata di chat!",
		"opsi": [
			["Terima! Langsung bikin lagu kocak tentang mie & kopi!", 18, 1600, 3, "Raka_ID", "#f4d03f", "WKWKWK KREATIF PARAH BANG RUDI!! 😂🎸"],
			["Coba bikin 1 baris melodi singkat", 12, 900, 2, "DindaChan", "#af7ac5", "Haha lucu banget melodinya bang!"],
			["Tolak: 'Gak bisa bikin lagu dadakan'", -5, 100, 0, "BudiGaming", "#eb984e", "Oke bang cover lagu biasa aja"]
		]
	},
	{
		"tanya": "[MUSIK] Bagian nada tinggi (falseto) di reff lagu sudah dekat!",
		"opsi": [
			["Tarik napas & tembak nada tingginya dengan pede!", 17, 1500, 3, "Siti_99", "#f4d03f", "MERINDING!! NYAMPE BANGET NADANYA!!"],
			["Turunkan 1 oktaf biar tetap rapi & merdu", 12, 900, 2, "MasAgus", "#58d68d", "Cerdas bang tetap enak banget didenger"],
			["Suara pecah tapi malah nutup muka malu", 5, 400, 1, "Raka_ID", "#f5b041", "Wkwk gak papa bang justru lucu 😂"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton nanya: 'Bang gitar di dinding itu sering dipakai gak?'",
		"opsi": [
			["Ceritain kisah gitar pertamamu dengan seru!", 15, 1100, 2, "Dimas_21", "#58d68d", "Wah keren banget ceritanya bang!"],
			["Jawab: 'Itu gitar sakti buat konten spesial!'", 12, 900, 2, "KopiSusu", "#48c9b0", "Ditunggu banget konten gitar listriknya!"],
			["Jawab: 'Cuma pajangan doang'", -4, 100, 0, "BocilEpep", "#eb984e", "Kirain sering dipakai manggung bang"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request lagu soundtrack game terkenal versi akustik!",
		"opsi": [
			["Mainkan melodi klasiknya dengan penuh nostalgia!", 17, 1400, 3, "BudiGaming", "#58d68d", "NOSTALGIA PARAH!! MERINDING BANG!!"],
			["Coba mainkan bagian intronya saja", 11, 800, 1, "ProPlayer99", "#5dade2", "Lumayan mirip bang, keren!"],
			["Bilang: 'Gak pernah denger lagu game'", -7, 0, 0, "BudiGaming", "#ec7063", "Yah padahal lagu legendaris bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Suara petikanmu lagi super pas & penonton hening menikmati!",
		"opsi": [
			["Lanjutkan tempo pelan penuh perasaan sampai habis", 16, 1300, 2, "DindaChan", "#af7ac5", "Adem banget... kayak konser mini ✨"],
			["Tambahkan ketukan body gitar biar makin groovy!", 15, 1200, 2, "WargaKos", "#f5b041", "Wih jago fingerstyle juga bang Rudi!"],
			["Tiba-tiba berhenti buat cek HP", -13, 0, -2, "Siti_99", "#ec7063", "Yah lagi enak-enak malah berhenti..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta 1 lagu penutup yang bikin semangat!",
		"opsi": [
			["Mainkan lagu upbeat ceria sambil senyum lebar!", 16, 1300, 2, "Nadia07", "#58d68d", "Mood langsung naik 100% bang!! 🎵"],
			["Mainkan medley 2 lagu hits singkat!", 18, 1600, 3, "SultanSawer", "#f4d03f", "MEDLEY-NYA KEREN PARAH!! 🔥"],
			["Mainkan asal cepat biar cepet selesai", -10, 0, -1, "MasAgus", "#ec7063", "Kok buru-buru banget mainnya bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Pick gitar kamu tiba-tiba jatuh ke bawah meja pas lagi main!",
		"opsi": [
			["Langsung lanjut pakai jari (fingerstyle) tanpa berhenti!", 18, 1500, 3, "ProPlayer99", "#f4d03f", "SKILL DEWA!! GAK BERHENTI SAMA SEKALI!"],
			["Ketawa sambil ambil pick lalu lanjut lagi", 12, 800, 1, "Raka_ID", "#48c9b0", "Haha klasik banget pick ilang wkwk"],
			["Panik & berhenti main 10 detik", -8, 0, -1, "BocilEpep", "#ec7063", "Yah lagunya kepotong bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request lagu pop jadul era 2000-an Indonesia!",
		"opsi": [
			["Mainkan lagu band 2000-an penuh semangat!", 17, 1400, 3, "WargaKos", "#58d68d", "AUTO KARAOKE DI KAMAR BANG!! 🎤"],
			["Mainkan bagian reff-nya aja biar cepat", 11, 800, 1, "Siti_99", "#5dade2", "Lumayan ngobatin kangen bang!"],
			["Bilang: 'Lagu jadul ah gak kekinian'", -10, 0, -1, "MasAgus", "#ec7063", "Lagu 2000-an paling legend padahal bang!"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton nanya: 'Bang belajar main gitar otodidak atau les?'",
		"opsi": [
			["Cerita: 'Otodidak dari latihan tiap malam sampai jari kapalan!'", 16, 1200, 2, "Dimas_21", "#58d68d", "Keren banget usahanya bang! Jadi semangat!"],
			["Jawab singkat: 'Otodidak aja dari internet'", 10, 700, 1, "KopiSusu", "#5dade2", "Mantap bang yang penting niat!"],
			["Jawab sombong: 'Bakat dari lahir dong'", -7, 100, 0, "Raka_ID", "#eb984e", "Waduh sombong amat bang Rudi wkwk"]
		]
	},
	{
		"tanya": "[MUSIK] Ada penonton request lagu dangdut koplo versi akustik!",
		"opsi": [
			["GAS! Bikin versi akustik koplo yang asik banget!", 18, 1600, 3, "Raka_ID", "#f4d03f", "TARIK SIS SEMONGKO!! ASIK PARAH 😂🎸"],
			["Coba 1 bait pendek sambil senyum geli", 13, 900, 2, "BudiGaming", "#58d68d", "Haha ternyata enak juga versi akustik!"],
			["Tolak keras: 'Gak level ah!'", -14, 0, -2, "MasAgus", "#ec7063", "Jangan gitu bang semua genre keren kok!"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu mainkan 1 lagu dengan tempo 2x lebih cepat!",
		"opsi": [
			["Terima tantangan speedrun gitar! Genjreng super cepat!", 18, 1500, 3, "ProPlayer99", "#f4d03f", "TANGANNYA GAK KELIHATAN CEPET BANGET!! 🔥"],
			["Naikin tempo sedikit biar tetap rapi", 12, 900, 2, "Siti_99", "#58d68d", "Asik banget temponya jadi ceria!"],
			["Tolak: 'Nanti jariku kram'", -5, 100, 0, "BocilEpep", "#eb984e", "Yah gak berani speedrun nih bang wkwk"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton notice poster band di dindingmu:\n'Bang cover lagu band di poster itu dong!'",
		"opsi": [
			["Mainkan riff gitar ikonik dari band poster itu!", 17, 1400, 3, "KopiSusu", "#48c9b0", "GOKIL RIFF-NYA MIRIP BANGET ASLINYA!!"],
			["Cerita sedikit kenapa suka band itu lalu main pelan", 14, 1000, 2, "DindaChan", "#af7ac5", "Selera musik bang Rudi emang top!"],
			["Bilang: 'Cuma beli posternya biar keren'", -6, 100, 0, "Raka_ID", "#eb984e", "Wkwk ketahuan cuma gaya doang bang 😂"]
		]
	},
	{
		"tanya": "[MUSIK] Tenggorokanmu sedikit serak pas mau nyanyi lagu berikutnya!",
		"opsi": [
			["Minum air hangat dulu & lanjut main instrumental merdu", 14, 1000, 2, "Nadia07", "#58d68d", "Instrumental gitarnya aja udah enak banget!"],
			["Tetap nyanyi dengan suara serak rockstar!", 16, 1300, 2, "ProPlayer99", "#f4d03f", "Malah makin keren suara seraknya bang!!"],
			["Batuk kencang tepat di depan mic tanpa mute", -11, 0, -1, "BudiGaming", "#ec7063", "ADUH KAGET TELINGAKU BANG!!"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton ajak main tebak judul lagu: kamu main intro, chat yang nebak!",
		"opsi": [
			["GAS! Mainkan 3 intro lagu populer buat ditebak chat!", 18, 1600, 3, "Siti_99", "#f4d03f", "AKU TAU! ITU LAGU NOAH BANG!! SERU!!"],
			["Mainkan 1 intro lagu klasik buat pemanasan", 13, 900, 2, "WargaKos", "#58d68d", "Lagi dong bang seru tebak lagunya!"],
			["Tolak: 'Gak usah tebak-tebakan ah'", -7, 0, 0, "BocilEpep", "#ec7063", "Yah padahal biar interaktif bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request lagu barat akustik yang lagi viral di TikTok!",
		"opsi": [
			["Mainkan dengan gaya unikmu sendiri!", 16, 1300, 2, "DindaChan", "#af7ac5", "Lebih enak versi bang Rudi daripada aslinya!"],
			["Mainkan bagian chorus viralnya saja", 12, 900, 1, "Nadia07", "#58d68d", "Asik banget langsung kebayang videonya!"],
			["Bilang: 'Gak tau lagu viral'", -5, 100, 0, "BocilEpep", "#eb984e", "Waduh kudet nih bang Rudi wkwk"]
		]
	},
	{
		"tanya": "[MUSIK] Ada penonton minta lagu khusus buat pacarnya yang lagi nonton bareng!",
		"opsi": [
			["Mainkan lagu romantis + sebut nama pasangan mereka!", 18, 1600, 3, "Nadia07", "#f1948a", "SO SWEET BANGET!! Makasih bang Rudi ❤️"],
			["Mainkan lagu romantis dengan senyum hangat", 13, 1000, 2, "Siti_99", "#58d68d", "Langgeng terus ya buat yang request!"],
			["Bercanda sinis: 'Jangan bucin di sini!'", -8, 100, 0, "DindaChan", "#ec7063", "Yah bang Rudi galak sama orang bucin wkwk"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton nanya: 'Bang pernah bikin lagu ciptaan sendiri belum?'",
		"opsi": [
			["Bocorin sedikit melodi lagu ciptaanmu sendiri!", 18, 1500, 3, "SultanSawer", "#f4d03f", "RILIS DI SPOTIFY BANG!! ENAK BANGET!!"],
			["Jawab: 'Lagi proses nulis liriknya, doain ya!'", 13, 900, 2, "KopiSusu", "#48c9b0", "Ditunggu banget single pertamanya bang!"],
			["Jawab: 'Belum, susah bikin lagu'", 6, 300, 0, "MasAgus", "#5dade2", "Pelan-pelan pasti bisa bang!"]
		]
	},
	{
		"tanya": "[MUSIK] Capo gitar kamu gak ketemu padahal lagunya butuh nada tinggi!",
		"opsi": [
			["Main pakai kunci balok (barre chord) kayak pro!", 17, 1400, 2, "ProPlayer99", "#58d68d", "RESPECT!! Kunci balok tanpa capo!! 🎸"],
			["Transpose lagunya ke nada yang pas buat suaramu", 14, 1000, 2, "Dimas_21", "#5dade2", "Pinter banget ngakalinnya bang!"],
			["Batalin lagunya karena gak ada capo", -7, 0, 0, "BocilEpep", "#ec7063", "Yah batal deh lagunya..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu mainin lagu sedih tapi dengan ekspresi ketawa!",
		"opsi": [
			["Lakuin! Nyanyi lagu galau sambil cengengesan lucu!", 17, 1400, 2, "Raka_ID", "#f4d03f", "WKWKWK KONTRAS BANGET TAPI NGAKAK 😂"],
			["Senyum tipis aja biar tetap enak didenger", 12, 900, 1, "Siti_99", "#58d68d", "Haha lucu banget challenge-nya!"],
			["Tolak: 'Nanti rusak feel lagunya'", 5, 300, 0, "MasAgus", "#5dade2", "Bener juga sih bang biar tetap syahdu"]
		]
	},
	{
		"tanya": "[MUSIK] Ada penonton yang baru beli gitar nanya senar apa yang enak dipakai.",
		"opsi": [
			["Kasih rekomendasi senar ukuran 0.10 yang empuk buat pemula!", 16, 1200, 2, "Dimas_21", "#58d68d", "Makasih sarannya bang, langsung aku beli!"],
			["Jawab: 'Yang penting rutin latihan, senar apa aja bisa'", 12, 800, 1, "KopiSusu", "#48c9b0", "Bener banget bang skill di atas alat!"],
			["Jawab: 'Beli yang paling mahal aja'", -7, 0, -1, "WargaKos", "#ec7063", "Dompet anak kos menangis bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request lagu anime pembuka (OP) yang lagi hits!",
		"opsi": [
			["Mainkan dengan aransemen gitar super energik!", 18, 1500, 3, "DindaChan", "#af7ac5", "WIBU BERKUMPUL!! KEREN PARAH BANG!! 🔥"],
			["Mainkan versi slow akustik yang emosional", 15, 1100, 2, "BudiGaming", "#58d68d", "Merinding banget versi slow-nya!"],
			["Bilang: 'Gak nonton anime ah'", -6, 100, 0, "DindaChan", "#eb984e", "Oke deh bang lagu lain aja~"]
		]
	},
	{
		"tanya": "[MUSIK] Kamu mau ganti dari genjrengan ke petikan arpeggio yang rumit!",
		"opsi": [
			["Mainkan mulus tanpa satu pun nada meleset!", 17, 1500, 3, "ProPlayer99", "#f4d03f", "BERSIH BANGET PETIKANNYA BANG!! 👏"],
			["Mainkan pelan dulu baru dipercepat bertahap", 13, 1000, 2, "MasAgus", "#58d68d", "Transisinya halus banget!"],
			["Jari kesrimpet & nadanya jadi berantakan", -6, 200, 0, "Raka_ID", "#eb984e", "Wkwk gak papa bang coba lagi pelan-pelan"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu kasih efek gema (reverb) di mic biar kayak konser!",
		"opsi": [
			["Nyalain reverb! Suara langsung megah kayak di stadion!", 17, 1400, 3, "SultanSawer", "#f4d03f", "WOOOH KAYAK KONSER GBK BANG!! 🎤✨"],
			["Kasih reverb tipis aja biar tetap natural", 13, 900, 2, "KopiSusu", "#48c9b0", "Pas banget settingan audionya bang!"],
			["Salah pencet malah jadi suara robot chipmunk", 10, 700, 1, "Raka_ID", "#f5b041", "WKWKWK SUARA TUPAI BANG NGAKAK 😂"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request lagu daerah Indonesia versi modern!",
		"opsi": [
			["Mainkan lagu daerah dengan sentuhan akustik keren!", 18, 1500, 3, "Siti_99", "#58d68d", "KEREN BANGET BANGGA BUDAYA INDONESIA! 🇮🇩"],
			["Mainkan melodinya singkat sambil cerita maknanya", 14, 1000, 2, "Nadia07", "#5dade2", "Bagus banget bang jadi inget kampung!"],
			["Bilang: 'Gak hafal lagu daerah'", -6, 0, 0, "MasAgus", "#eb984e", "Nanti belajar 1 ya bang pasti keren!"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu mainin 1 lagu cuma pakai 1 senar saja!",
		"opsi": [
			["Terima tantangan! Main melodi 1 senar sampai selesai!", 17, 1400, 2, "BudiGaming", "#f4d03f", "GOKIL 1 SENAR AJA ENAK DIDENGER!!"],
			["Coba sebentar terus ketawa bareng penonton", 12, 800, 1, "Raka_ID", "#48c9b0", "Haha unik banget tantangannya!"],
			["Tolak: 'Gak mungkin ah'", -5, 100, 0, "BocilEpep", "#eb984e", "Dicoba dulu dong bang wkwk"]
		]
	},
	{
		"tanya": "[MUSIK] Ada penonton yang lagi susah tidur minta lagu pengantar tidur!",
		"opsi": [
			["Mainkan melodi fingerstyle super lembut & menenangkan", 17, 1400, 3, "WargaKos", "#af7ac5", "Adem banget... langsung ngantuk nih bang 😴"],
			["Nyanyi lagu akustik pelan dengan suara hangat", 14, 1000, 2, "Nadia07", "#58d68d", "Makasih bang udah bikin tenang!"],
			["Malah main lagu metal super kencang!", 6, 400, 0, "Raka_ID", "#f5b041", "WKWK MALAH MELEK SAMPAI PAGI BANG 😂"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton nanya: 'Bang berapa lama biasanya ngulik 1 lagu baru?'",
		"opsi": [
			["Jawab: 'Kalau lagi niat 15 menit udah bisa mainin!'", 14, 1000, 2, "Dimas_21", "#58d68d", "Cepet banget bang telinga musisi!"],
			["Jawab jujur: 'Tergantung susahnya, kadang 2 hari!'", 13, 900, 1, "MasAgus", "#5dade2", "Wajar bang yang penting hasilnya bagus"],
			["Jawab: 'Gak pernah ngulik, asal main aja'", -5, 100, 0, "Siti_99", "#eb984e", "Wkwk pantesan kadang improvisasi terus"]
		]
	},
	{
		"tanya": "[MUSIK] Chat lagi rame kirim emoji 🕯️🔥 kayak nonton konser live!",
		"opsi": [
			["Ajak semua penonton angkat flashlight HP masing-masing!", 18, 1600, 3, "DindaChan", "#f4d03f", "🕯️🕯️🕯️ BERASA KONSER BENERAN BANG!!"],
			["Ucapin makasih sambil mainin outro pelan", 14, 1000, 2, "Siti_99", "#58d68d", "Vibes konser kamarnya dapet banget!"],
			["Gak sadar lihat chat karena sibuk lihat senar", 5, 300, 0, "KopiSusu", "#5dade2", "Fokus banget bang Rudi mainnya!"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request lagu jazz/bossanova santai buat vibe kafe!",
		"opsi": [
			["Mainkan chord jazz 7th yang super classy!", 17, 1500, 3, "KopiSusu", "#48c9b0", "WUIH BERASA LAGI DI KAFE MAHAL BANG ☕🎵"],
			["Mainkan chord santai sederhana dengan tempo pelan", 12, 900, 1, "WargaKos", "#58d68d", "Enak banget buat nemenin malam!"],
			["Bilang: 'Chord jazz bikin jari keriting'", 9, 600, 1, "Dimas_21", "#f5b041", "Wkwk bener banget chord jazz susah 😂"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu nilai suara kamu sendiri dari 1 sampai 10!",
		"opsi": [
			["Jawab rendah hati: '7/10, masih terus belajar buat kalian!'", 16, 1200, 2, "Nadia07", "#58d68d", "10/10 kok di telinga kita bang!! ❤️"],
			["Bercanda: '100/10 kalau lagi mandi di kamar mandi!'", 15, 1100, 2, "Raka_ID", "#f4d03f", "WKWK akustik kamar mandi emang paling mantap 😂"],
			["Jawab: 'Suaraku jelek banget kok'", -5, 100, 0, "DindaChan", "#eb984e", "Jangan merendah gitu bang, bagus kok!"]
		]
	},
	{
		"tanya": "[MUSIK] Kamu mau coba mashup (gabungin) 2 lagu terkenal jadi satu!",
		"opsi": [
			["Eksekusi mashup dengan mulus & bikin penonton takjub!", 18, 1600, 3, "SultanSawer", "#f4d03f", "GOKIL NYAMBUNG BANGET MASHUP-NYA!! 🔥"],
			["Coba pelan-pelan di bagian transisinya", 13, 900, 2, "MasAgus", "#58d68d", "Keren idenya bang!"],
			["Kedua lagunya malah tabrakan temponya", -5, 200, 0, "Raka_ID", "#eb984e", "Wkwk agak nabrak dikit tapi kreatif bang!"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request kamu mainkan melodi lagu 'Happy Birthday' gaya rock!",
		"opsi": [
			["Mainkan versi rock ngebut yang keren banget!", 16, 1300, 2, "ProPlayer99", "#f4d03f", "WKWK ULANG TAHUN PALING METAL!! 🎸"],
			["Mainkan versi akustik manis aja", 12, 800, 1, "Siti_99", "#58d68d", "Tetap manis banget bang!"],
			["Skip gak usah dimainkan", -6, 0, 0, "BocilEpep", "#ec7063", "Yah padahal mau buat temenku ultah..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton nanya: 'Bang lagu apa yang pertama kali abang bisa mainin?'",
		"opsi": [
			["Langsung mainin lagu pertama itu sambil cerita nostalgia!", 16, 1300, 2, "BudiGaming", "#58d68d", "Lagu sejuta umat pemula gitar nih!!"],
			["Sebutin judulnya sambil senyum mengenang masa lalu", 12, 800, 1, "WargaKos", "#5dade2", "Sama bang aku juga belajar dari lagu itu!"],
			["Jawab: 'Lupa udah lama banget'", -4, 100, 0, "Dimas_21", "#eb984e", "Hehe udah pro banget soalnya ya bang"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton kasih tantangan: main gitar sambil mata tertutup 15 detik!",
		"opsi": [
			["Tutup mata & mainkan melodi tanpa salah sedikitpun!", 18, 1600, 3, "ProPlayer99", "#f4d03f", "MUSCLE MEMORY DEWA!! GOKIL BANG!! 👏"],
			["Coba 5 detik terus ketawa karena salah fret", 12, 900, 1, "Raka_ID", "#48c9b0", "Wkwk dikit lagi bener tuh bang 😂"],
			["Tolak: 'Gak bisa kalau merem'", -5, 100, 0, "BocilEpep", "#eb984e", "Yah gak berani nyoba nih bang"]
		]
	},
	{
		"tanya": "[MUSIK] Ada penonton yang lagi sedih minta lagu penyemangat!",
		"opsi": [
			["Mainkan lagu penuh harapan & bilang 'Semua akan baik-baik aja!'", 18, 1500, 3, "Nadia07", "#58d68d", "Makasih bang Rudi, hatiku langsung lega ❤️"],
			["Mainkan melodi ceria biar suasana jadi hangat", 14, 1000, 2, "DindaChan", "#af7ac5", "Musik emang obat hati terbaik!"],
			["Tetap lanjut main lagu galau banget", -6, 100, 0, "Siti_99", "#ec7063", "Loh malah makin sedih dong bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton request kamu humming (senandung) melodi lo-fi sambil petik gitar!",
		"opsi": [
			["Lakuin! Vibes-nya langsung super estetik & chill!", 17, 1400, 2, "KopiSusu", "#48c9b0", "Bisa jadi backsound belajar 10 jam nih! ✨"],
			["Petik gitarnya aja tanpa humming", 12, 800, 1, "WargaKos", "#58d68d", "Enak banget buat santai bang"],
			["Bilang: 'Gak cocok sama gayaku'", -5, 100, 0, "DindaChan", "#eb984e", "Oke bang lagu biasa aja"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton notice jari tanganmu gerak lincah banget di fretboard!",
		"opsi": [
			["Deketin sedikit ke Facecam & tunjukin teknik petikannya!", 16, 1300, 2, "Dimas_21", "#58d68d", "Wah keren banget teknik jarinya bang!"],
			["Bercanda: 'Rahasianya sering main game sama gitaran!'", 14, 1000, 2, "BudiGaming", "#f5b041", "Wkwk jari gamers emang lincah 😂"],
			["Bilang: 'Biasa aja kok'", 7, 400, 1, "MasAgus", "#5dade2", "Humble banget bang Rudi"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu cover lagu indie Indonesia yang lagi naik daun!",
		"opsi": [
			["Mainkan dengan penghayatan penuh & suara khasmu!", 17, 1400, 3, "DindaChan", "#af7ac5", "Cocok banget suara bang Rudi buat lagu indie!"],
			["Mainkan bagian reff favorit penonton", 13, 900, 2, "Siti_99", "#58d68d", "Enak banget didenger malem-malem!"],
			["Bilang: 'Gak terlalu suka lagu indie'", -6, 0, 0, "KopiSusu", "#ec7063", "Padahal cocok banget loh bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Tiba-tiba kamu dapat ide melodi baru yang super catchy pas lagi main!",
		"opsi": [
			["Ulangi melodinya & tanya chat bagus gak buat lagu baru!", 17, 1400, 3, "SultanSawer", "#f4d03f", "BAGUS PARAH!! REKAM BANG JANGAN LUPA!!"],
			["Simpan di catatan biar nanti diulik lagi", 13, 900, 2, "MasAgus", "#58d68d", "Siap ditunggu lagu originalnya!"],
			["Langsung lupa & ganti lagu lain", 4, 200, 0, "Raka_ID", "#eb984e", "Yah sayang banget tadi udah enak!"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta kamu mainin lagu cepat terus tiba-tiba pelan dramatis!",
		"opsi": [
			["Mainkan dinamika keras-pelan dengan super ekspresif!", 17, 1400, 2, "ProPlayer99", "#58d68d", "Feel musisinya dapet banget bang!! 🎸"],
			["Mainkan standar aja biar stabil temponya", 11, 800, 1, "Siti_99", "#5dade2", "Tetap rapi & enak kok bang!"],
			["Malah jadi berhenti total di tengah lagu", -7, 0, -1, "BocilEpep", "#ec7063", "Loh kok mati lagunya bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton tanya: 'Bang nanti mau bikin video cover full di RudiTube?'",
		"opsi": [
			["Janji: 'Pasti! Tulis request lagu kalian di chat!'", 17, 1400, 3, "Nadia07", "#f4d03f", "YEAY! Cover lagu akustik ya bang!!"],
			["Jawab: 'Kalau Subs naik, langsung aku bikinin!'", 15, 1100, 2, "BudiGaming", "#58d68d", "Siap bantu share ke temen-temen bang!"],
			["Jawab: 'Males ngedit videonya'", -8, 0, -1, "DindaChan", "#ec7063", "Yah padahal ditunggu banget..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta duet virtual: kamu gitaran, mereka nyanyi di rumah!",
		"opsi": [
			["Hitung 1-2-3 & mainkan iringan paling enak buat karaoke!", 18, 1500, 3, "WargaKos", "#48c9b0", "ASIKK AKU IKUT NYANYI DI KOSAN BANG!! 🎤"],
			["Mainkan pelan sambil sebutin lirik biar gak lupa", 14, 1000, 2, "Siti_99", "#58d68d", "Seru banget duet online bareng bang Rudi!"],
			["Bilang: 'Gak kedengeran kan suara kalian'", -7, 0, 0, "BocilEpep", "#ec7063", "Yang penting vibes-nya bang..."]
		]
	},
	{
		"tanya": "[MUSIK] Penonton kasih tepuk tangan meriah 👏👏👏 habis lagu panjang selesai!",
		"opsi": [
			["Bungkuk hormat ala musisi panggung di depan Facecam!", 17, 1400, 2, "SultanSawer", "#f4d03f", "BRAVO!! ENCORE!! LAGI BANG!! 👏👏"],
			["Senyum bangga & ucapin makasih banyak ke semua", 14, 1000, 2, "Nadia07", "#58d68d", "Keren banget penampilan malam ini!"],
			["Langsung letakin gitar tanpa bilang apa-apa", -6, 100, 0, "MasAgus", "#eb984e", "Selesai gitu aja bang? Haha"]
		]
	},
	{
		"tanya": "[MUSIK] Penonton minta 1 kunci penutup epik sebelum mengakhiri sesi musik!",
		"opsi": [
			["Genjreng chord terakhir pelan sampai suaranya memudar indah!", 16, 1300, 2, "DindaChan", "#af7ac5", "Ending paling indah... merinding ✨🎵"],
			["Tutup dengan solo gitar pendek yang keren!", 17, 1400, 2, "ProPlayer99", "#f4d03f", "OUTRO ROCKSTAR!! MANTAP BANG!! 🎸"],
			["Stop mendadak bunyi 'JENG!'", 8, 500, 1, "Raka_ID", "#f5b041", "Wkwk kaget endingnya ngegas 😂"]
		]
	}
]

# =====================================================================
# 4. PERTANYAAN RANDOM UMUM (50 Skenario Unik - Muncul Sesekali di Semua Stream)
# =====================================================================
const EVENT_UMUM = [
	{
		"tanya": "[RANDOM] Penonton toxic spam di chat:\n'Stream-nya bosenin banget bang!'",
		"opsi": [
			["Balas bercanda santai & ketawa", 11, 600, 1, "Siti_99", "#58d68d", "Sabar banget bang Rudi, love!"],
			["Tantang balik: 'Coba kasih ide biar makin rame!'", 15, 1100, 2, "ProPlayer99", "#f4d03f", "Skakmat! Keren cara nanggepinnya bang!"],
			["Marah-marah gak jelas ke kamera", -13, 0, -2, "BocilEpep", "#ec7063", "Waduh serem bang jangan emosi..."]
		]
	},
	{
		"tanya": "[RANDOM] SultanSawer masuk chat:\n'Bang, kalau aku sawer mau sebut namaku gak?'",
		"opsi": [
			["GAS! Sebut nama SultanSawer dengan gaya heboh!", 17, 2400, 2, "SultanSawer", "#f4d03f", "[SAWERIA] MANTAP BANG RUDI!! 💸"],
			["Ucapin makasih sopan & doain rezekinya lancar", 13, 1500, 2, "DindaChan", "#af7ac5", "Adem banget cara makasihnya bang~"],
			["Bilang: 'Gak usah sawer, nonton aja'", 5, 300, 1, "KopiSusu", "#58d68d", "Humble banget bang Rudi!"]
		]
	},
	{
		"tanya": "[RANDOM] Suara motor knalpot brong lewat keras di luar rumah!",
		"opsi": [
			["Ketawa: 'Backsound kearifan lokal guys!'", 14, 900, 2, "Raka_ID", "#48c9b0", "WKWKWK relate banget di Indo 😂"],
			["Mute mic 2 detik lalu lanjut profesional", 9, 600, 1, "MasAgus", "#5dade2", "Gercep banget mute-nya bang"],
			["Ngomel panjang lebar soal tetangga", -10, 0, -1, "KopiSusu", "#ec7063", "Aduh malah jadi curhat tetangga..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton salfok sama kamarmu:\n'Bang spill setup PC & lampu RGB-nya dong!'",
		"opsi": [
			["Ceritain detail setup & nyalain gaya pro!", 15, 1100, 2, "BudiGaming", "#58d68d", "Keren parah setup-nya! Auto subs!"],
			["Candaan: 'Rakitan modal nekat wkwk'", 12, 800, 1, "Raka_ID", "#f5b041", "Merendah untuk meroket nih bang 😂"],
			["Gak usah dibahas, lanjut aja", -8, 0, -1, "Siti_99", "#ec7063", "Yah pelit amat bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Koneksi internet sempat nge-lag 2 detik!",
		"opsi": [
			["Bikin candaan soal sinyal biar chat ketawa", 12, 800, 1, "KopiSusu", "#48c9b0", "Wkwk sinyal lokal penuh drama"],
			["Cepat cek router & minta maaf sopan", 9, 500, 1, "MasAgus", "#5dade2", "Aman bang udah lancar lagi kok!"],
			["Banting meja kesal ke kamera", -14, 0, -1, "DindaChan", "#ec7063", "Waduh kasihan mejanya bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Mic kamu tiba-tiba agak kegeser jadi suara mengecil!",
		"opsi": [
			["Bercanda ala penyiar radio sambil benerin mic", 15, 1000, 2, "KopiSusu", "#f5b041", "Wkwk cocok jadi penyiar radio bang!"],
			["Cepat benerin sambil cek sound 'Tes 1-2-3'", 10, 600, 1, "DindaChan", "#58d68d", "Nah udah jelas lagi bang!"],
			["Gak sadar & biarin aja kecil", -12, 0, -1, "Dimas_21", "#ec7063", "Gak kedengeran bang suaranya..."]
		]
	},
	{
		"tanya": "[RANDOM] Ada streamer kecil lain mampir ke chat:\n'Halo bang Rudi, semangat live-nya!'",
		"opsi": [
			["Sapa balik & promosiin channel-nya juga!", 16, 1100, 3, "BudiGaming", "#58d68d", "Respect banget saling support!!"],
			["Sapa ramah: 'Makasih bro, semangat juga!'", 10, 700, 1, "MasAgus", "#5dade2", "Positif banget komunitasnya!"],
			["Tuduh dia numpang promosi", -14, 0, -2, "ProPlayer99", "#ec7063", "Loh padahal cuma nyapa bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton baru tanya: 'Bang jadwal live-nya kapan aja sih?'",
		"opsi": [
			["Jelasin ramah + ajak nyalain lonceng!", 12, 700, 2, "Nadia07", "#58d68d", "Siap bang udah nyalain lonceng!"],
			["Jawab santai: 'Tiap hari kalau stamina penuh!'", 9, 500, 1, "WargaKos", "#f5b041", "Siap bang aku tungguin terus!"],
			["Bilang: 'Baca sendiri di deskripsi!'", -10, 0, -1, "Dimas_21", "#ec7063", "Galak amat bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Layar monitor kedua tiba-tiba muncul notifikasi pesan masuk!",
		"opsi": [
			["Candaan: 'Tenang guys, cuma tagihan listrik wkwk'", 14, 900, 2, "WargaKos", "#f5b041", "WKWKWK relate banget tagihan 😂"],
			["Langsung tutup notif & lanjut santai", 8, 500, 1, "Siti_99", "#58d68d", "Aman bang gak kelihatan kok"],
			["Panik & tutupin kamera pakai tangan", -6, 200, 0, "Raka_ID", "#eb984e", "Lah kok panik bang ada apa tuh wkwk"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton ramai minta kamu bikin nama panggilan buat fans!",
		"opsi": [
			["Resmikan nama keren: 'Pasukan RGB Rudi!'", 17, 1300, 3, "SultanSawer", "#f4d03f", "PASUKAN RGB HADIR!! 🔥🌈"],
			["Ajak penonton vote nama bareng di chat!", 14, 900, 2, "Nadia07", "#af7ac5", "Asik banget penonton ikut dilibatin!"],
			["Bilang: 'Gak perlu nama fans lah'", -10, 0, -1, "BocilEpep", "#ec7063", "Yah padahal pengen punya panggilan..."]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton ngasih ide konten seru buat live besok!",
		"opsi": [
			["Catat idenya & sebut nama dia di live!", 15, 1100, 2, "BudiGaming", "#58d68d", "YEAY ideku dipakai bang Rudi!!"],
			["Bilang: 'Menarik tuh, nanti aku coba ya!'", 9, 600, 1, "MasAgus", "#5dade2", "Ditunggu banget kontennya bang!"],
			["Bilang: 'Ah ide gitu udah pasaran'", -12, 0, -1, "BudiGaming", "#ec7063", "Yah padahal udah niat kasih ide..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton request: 'Bang coba senyum & gaya keren depan Facecam!'",
		"opsi": [
			["Langsung kasih gaya keren + senyum lebar!", 14, 1000, 2, "DindaChan", "#af7ac5", "Wih ganteng juga bang Rudi!! ✨"],
			["Lambaikan tangan ramah ke kamera", 9, 600, 1, "Siti_99", "#58d68d", "Ramah banget bang!"],
			["Tolak jutek: 'Gak mau ah'", -8, 0, 0, "BocilEpep", "#ec7063", "Yah gak asik bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton baru klik Subscribe & lonceng untuk pertama kalinya!",
		"opsi": [
			["Sambut heboh: 'Selamat datang di Pasukan RGB!'", 16, 1100, 2, "Nadia07", "#58d68d", "Makasih bang sambutannya hangat banget!"],
			["Ucapin makasih ramah sambil senyum", 11, 700, 1, "Siti_99", "#5dade2", "Ramah banget streamer ini!"],
			["Gak sadar & lewat aja", -6, 0, 0, "BocilEpep", "#ec7063", "Yah gak dibaca notif subs-nya..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton notice baju yang kamu pakai di Facecam!",
		"opsi": [
			["Pamer gaya: 'OOTD hari ini biar makin kece!'", 15, 1000, 2, "DindaChan", "#af7ac5", "Keren banget outfit-nya bang Rudi! 👕"],
			["Bilang: 'Besok aku ganti baju lagi dari lemari!'", 12, 800, 1, "WargaKos", "#58d68d", "Mantap bang gak bosen liatnya!"],
			["Jawab: 'Cuma baju biasa kok'", 5, 300, 0, "MasAgus", "#5dade2", "Tetap rapi kok bang!"]
		]
	},
	{
		"tanya": "[RANDOM] Tiba-tiba ada tukang bakso lewat bunyiin mangkok 'Ting-Ting-Ting'!",
		"opsi": [
			["Ketawa: 'Aduh godaan iman malem-malem guys!'", 16, 1200, 2, "Raka_ID", "#f4d03f", "WKWK AUTO LAPER SEMUA PENONTON 😂"],
			["Bercanda: 'Bentar guys aku mau beli bakso dulu' (gak jadi)", 13, 900, 1, "KopiSusu", "#48c9b0", "Haha titip satu mangkok bang!"],
			["Kesal karena berisik", -8, 0, -1, "MasAgus", "#ec7063", "Sabar bang orang lagi cari rezeki..."]
		]
	},
	{
		"tanya": "[RANDOM] Ada bot spam promosi link aneh di Live Chat!",
		"opsi": [
			["Langsung hapus & ban bot dengan cepat!", 13, 800, 1, "ProPlayer99", "#58d68d", "Gercep banget bang bersih-bersih chat!"],
			["Ingetin penonton jangan klik link aneh!", 15, 1000, 2, "Siti_99", "#5dade2", "Siap bang makasih udah ngingetin!"],
			["Biarin aja chat penuh spam bot", -12, 0, -2, "BudiGaming", "#ec7063", "Bang tolong hapus bot-nya ganggu banget!"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang kursi gaming pink-nya beli di mana, lucu banget!'",
		"opsi": [
			["Cerita: 'Biar cocok sama tema RGB pink-biru kamar!'", 15, 1100, 2, "DindaChan", "#af7ac5", "Estetik banget perpaduan warnanya! 💖"],
			["Putar kursinya sedikit buat pamer ke Facecam", 14, 900, 2, "Nadia07", "#58d68d", "Haha keren banget kursinya bang!"],
			["Bilang: 'Gak tau dikasih orang'", 4, 200, 0, "Raka_ID", "#eb984e", "Wah enak banget dikasih kursi gaming!"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton bilang: 'Bang kualitas gambar stream-nya jernih banget hari ini!'",
		"opsi": [
			["Ucapin makasih & bilang bakal terus upgrade gear!", 15, 1100, 2, "MasAgus", "#58d68d", "Dukung terus bang biar makin jernih!"],
			["Bercanda: 'Semua berkat lampu RGB +50 FPS!'", 16, 1200, 2, "ProPlayer99", "#f4d03f", "WKWK hukum alam: RGB = makin kencang 😂"],
			["Jawab: 'Ya jelas dong'", 5, 300, 0, "BocilEpep", "#5dade2", "Mantap bang pede banget!"]
		]
	},
	{
		"tanya": "[RANDOM] Kamu tiba-tiba bersin kencang di tengah live!",
		"opsi": [
			["Cepat pencet mute sebelum bersin, lalu senyum sopan!", 14, 900, 2, "Siti_99", "#58d68d", "Sopan banget bang! Sehat selalu ya!"],
			["Bersin lalu bilang: 'Alhamdulillah, ada yang kangen nih!'", 15, 1000, 2, "KopiSusu", "#48c9b0", "Wkwk sehat terus bang Rudi!"],
			["Bersin super kencang langsung ke mic!", -8, 100, 0, "Raka_ID", "#ec7063", "KAGET BANG HEADSETKU GETAR WKWK"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton dari luar kota bilang: 'Halo bang dari Makassar!'",
		"opsi": [
			["Sapa balik antusias & tanya siapa lagi dari kota lain!", 17, 1300, 2, "WargaKos", "#58d68d", "Jogja hadir! Bali hadir! Palembang hadir!"],
			["Sapa ramah: 'Halo Makassar, apa kabar di sana?'", 13, 900, 1, "Nadia07", "#5dade2", "Seneng banget disapa bang Rudi!"],
			["Cuekin gak dibaca", -9, 0, -1, "BudiGaming", "#ec7063", "Yah gak disapa bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton ngasih donasi kecil Rp 2.000 dengan pesan lucu!",
		"opsi": [
			["Baca pesannya dengan heboh & ucapin makasih tulus!", 18, 1500, 3, "KopiSusu", "#f4d03f", "Respect! Sekecil apapun tetap dihargai ❤️"],
			["Ucapin makasih & ketawa baca pesannya", 14, 1000, 2, "Siti_99", "#58d68d", "Pesan donasinya kocak banget wkwk"],
			["Bilang: 'Cuma 2 ribu doang?'", -16, 0, -3, "SultanSawer", "#ec7063", "Waduh gak sopan bang jangan gitu!"]
		]
	},
	{
		"tanya": "[RANDOM] Mouse kamu sempat agak macet karena mousepad geser!",
		"opsi": [
			["Rapikan mousepad sambil bercanda soal mouse licin", 12, 800, 1, "ProPlayer99", "#58d68d", "Haha klasik banget mousepad geser"],
			["Tetap tenang & perbaiki cepat dalam 1 detik", 10, 600, 1, "MasAgus", "#5dade2", "Cepat banget tangannya bang"],
			["Banting mouse ke meja kesal", -12, 0, -1, "DindaChan", "#ec7063", "Jangan dibanting bang nanti rusak!"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang berapa target Subscribers bulan ini?'",
		"opsi": [
			["Jawab optimis: 'Yang penting makin banyak temen baru!'", 16, 1200, 2, "Nadia07", "#58d68d", "Aamiin! Bakal naik terus bang!"],
			["Sebutin target angka + ajak penonton bantu share!", 15, 1100, 2, "BudiGaming", "#f4d03f", "Siap bang aku share ke grup WA!"],
			["Jawab: 'Gak punya target, terserah aja'", -5, 100, 0, "MasAgus", "#eb984e", "Harus punya target dong bang biar semangat"]
		]
	},
	{
		"tanya": "[RANDOM] Suara kipas PC kamu agak terdengar kencang di mic!",
		"opsi": [
			["Bercanda: 'PC-ku lagi siap-siap terbang ke bulan guys!'", 16, 1200, 2, "Raka_ID", "#48c9b0", "WKWK PC PESAWAT JET BANG 😂"],
			["Atur posisi mic agak jauh dari PC tower", 11, 700, 1, "Dimas_21", "#58d68d", "Nah udah sunyi lagi bang!"],
			["Cuekin sampai bunyi berdengung terus", -9, 0, -1, "Siti_99", "#ec7063", "Agak berisik nih bang suaranya..."]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton ngaku nonton stream kamu sambil makan mie instan!",
		"opsi": [
			["Bilang: 'Wah mantap! Selamat makan, awas tersedak ketawa!'", 15, 1100, 2, "WargaKos", "#58d68d", "Haha beneran hampir keselek bang!"],
			["Tanya: 'Mie rasa apa tuh? Soto atau goreng?'", 13, 900, 2, "KopiSusu", "#f5b041", "Mie goreng dobel telor bang!!"],
			["Bilang: 'Gak usah pamer makanan bikin laper'", 8, 500, 1, "Raka_ID", "#eb984e", "Wkwk bang Rudi ikutan laper nih"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton minta kamu kasih jempol 👍 ke kamera buat di-screenshot!",
		"opsi": [
			["Kasih gaya 2 jempol + senyum lebar 3 detik!", 16, 1200, 2, "DindaChan", "#af7ac5", "YEAY dapet screenshot-nya bang! 📸"],
			["Kasih 1 jempol cepat sambil lanjut konten", 11, 700, 1, "BudiGaming", "#58d68d", "Mantap bang!"],
			["Tolak: 'Gak usah screenshot ah malu'", -6, 0, 0, "Nadia07", "#ec7063", "Yah padahal mau buat kenang-kenangan..."]
		]
	},
	{
		"tanya": "[RANDOM] Lampu di luar jendela berkedip karena mulai hujan rintik-rintik.",
		"opsi": [
			["Bilang: 'Asik hujan! Makin syahdu buat live stream!'", 15, 1100, 2, "KopiSusu", "#48c9b0", "Vibes hujan + kamar RGB = sempurna! 🌧️"],
			["Ingetin penonton yang di jalan biar hati-hati", 16, 1200, 2, "Siti_99", "#58d68d", "Perhatian banget bang Rudi ❤️"],
			["Mengeluh soal hujan panjang lebar", -7, 0, -1, "MasAgus", "#ec7063", "Syukuri aja bang biar adem"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang kalau kamera mati sebentar kita masih nungguin kok!'",
		"opsi": [
			["Ucapin makasih karena punya penonton paling setia!", 16, 1200, 2, "Nadia07", "#58d68d", "Selalu setia nemenin bang Rudi!"],
			["Bilang: 'Aman kok gear-ku udah siap tempur!'", 12, 800, 1, "ProPlayer99", "#5dade2", "Mantap bang gas terus!"],
			["Jawab cuek: 'Ya bagus deh'", -7, 0, -1, "Siti_99", "#ec7063", "Cuek amat jawabannya bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang lebih suka live siang atau live malam?'",
		"opsi": [
			["Jawab: 'Malam! Lampu RGB kamar jadi makin menyala!'", 16, 1200, 2, "DindaChan", "#af7ac5", "Bener banget malam vibes-nya keren! 🌈"],
			["Jawab: 'Kapan aja asal penonton pada senggang!'", 14, 1000, 2, "WargaKos", "#58d68d", "Pengertian banget bang Rudi!"],
			["Jawab: 'Terserah aku dong'", -9, 0, -1, "BocilEpep", "#ec7063", "Waduh galak amat bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton ngasih saran biar suara game & suara mic makin seimbang.",
		"opsi": [
			["Langsung atur mixer audio & ucapin makasih!", 15, 1100, 2, "MasAgus", "#58d68d", "Nah sekarang pas banget bang audionya!"],
			["Tanya ke chat lain: 'Udah pas belum suaranya guys?'", 14, 1000, 2, "Dimas_21", "#5dade2", "Udah jernih dan pas banget bang!"],
			["Bilang: 'Headset kamu kali yang rusak'", -13, 0, -2, "MasAgus", "#ec7063", "Duh dikasih saran baik malah nyalahin..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang kok kacamata abang keren banget?'",
		"opsi": [
			["Bercanda: 'Ini kacamata +10 fokus biar gak salah baca chat!'", 15, 1100, 2, "Raka_ID", "#f4d03f", "WKWK kacamata ada stat RPG-nya 😂"],
			["Ucapin makasih sambil benerin kacamata ala anime!", 16, 1200, 2, "DindaChan", "#af7ac5", "Anjay gaya anime banget bang!! ✨"],
			["Jawab: 'Kacamata biasa aja'", 6, 300, 0, "Siti_99", "#5dade2", "Tetap cocok kok di muka bang Rudi!"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton setia bilang dia sudah nonton kamu dari hari pertama!",
		"opsi": [
			["Apresiasi banget! Sebut dia 'Penonton OG Pasukan RGB!'", 18, 1500, 3, "BudiGaming", "#f4d03f", "PROUD TO BE OG FAN BANG RUDI!! 🔥"],
			["Ucapin makasih tulus karena selalu support", 14, 1000, 2, "Nadia07", "#58d68d", "Terharu banget lihat bang Rudi berkembang!"],
			["Bilang: 'Oh ya? Gak inget tuh'", -11, 0, -1, "BudiGaming", "#ec7063", "Yah padahal selalu hadir tiap hari..."]
		]
	},
	{
		"tanya": "[RANDOM] Keyboard kamu bunyi 'klak-klak-klak' lumayan kencang di mic!",
		"opsi": [
			["Ketawa: 'Bonus ASMR keyboard mekanikal buat kalian!'", 16, 1200, 2, "KopiSusu", "#48c9b0", "Wkwk malah enak didenger bunyinya!"],
			["Kurangi sensitivitas mic biar gak terlalu berisik", 12, 800, 1, "MasAgus", "#58d68d", "Sip udah halus banget sekarang"],
			["Malah ngetik makin kencang sengaja", -7, 100, 0, "Siti_99", "#ec7063", "Berisik banget bang wkwk"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton tanya: 'Bang kalau lagi gak live biasanya ngapain?'",
		"opsi": [
			["Jawab: 'Cari ide konten baru & istirahat biar besok maksimal!'", 15, 1100, 2, "WargaKos", "#58d68d", "Dedikasi tinggi banget bang Rudi!"],
			["Jawab: 'Ganti-ganti baju & rapihin kamar!'", 13, 900, 1, "DindaChan", "#af7ac5", "Pantesan kamarnya rapi terus!"],
			["Jawab: 'Tidur seharian doang'", 8, 500, 1, "Raka_ID", "#f5b041", "Wkwk jujur banget bang 😂"]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton ngajak semua chat spam emoji 🔥 biar stream makin rame!",
		"opsi": [
			["Ikutan seru: 'AYO NYALAIN API DI CHAT GUYS!! 🔥'", 17, 1400, 2, "ProPlayer99", "#f4d03f", "🔥🔥🔥🔥🔥 RAME BANGET CHAT-NYA!!"],
			["Senyum senang lihat chat rame banget", 13, 900, 2, "Nadia07", "#58d68d", "Vibes chat hari ini asik banget!"],
			["Larang: 'Jangan spam emoji!'", -8, 0, -1, "BocilEpep", "#ec7063", "Yah kaku amat bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang monitor dua itu gunanya buat apa aja?'",
		"opsi": [
			["Jelasin: 'Kanan buat konten, kiri khusus buat baca chat kalian!'", 16, 1200, 2, "Dimas_21", "#58d68d", "Wah pantesan cepat banget baca chat!"],
			["Bercanda: 'Satu buat kerja, satu buat lihat saldo!'", 14, 1000, 2, "Raka_ID", "#f5b041", "Wkwk mantau donasi terus nih bang 😂"],
			["Jawab: 'Biar kelihatan keren aja'", 8, 500, 1, "KopiSusu", "#48c9b0", "Jujur tapi emang keren sih bang!"]
		]
	},
	{
		"tanya": "[RANDOM] Tiba-tiba ada penonton ngaku baru nemu channel-mu dari rekomendasi!",
		"opsi": [
			["Perkenalkan diri dengan ramah & ajak gabung!", 16, 1200, 3, "Siti_99", "#58d68d", "Wah algoritmanya bagus nih, auto subs!"],
			["Sapa santai: 'Halo! Semoga betah ya di sini!'", 13, 900, 2, "WargaKos", "#5dade2", "Betah banget bang, suasananya seru!"],
			["Cuekin gak disapa", -8, 0, -1, "Nadia07", "#ec7063", "Sayang banget penonton baru gak disapa..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang udah pernah dapat iklan / sponsor belum?'",
		"opsi": [
			["Jawab: 'Belum, tapi kalau channel makin gede pasti datang!'", 15, 1100, 2, "SultanSawer", "#f4d03f", "Pasti segera masuk sponsor bang! Semangat!"],
			["Bercanda: 'Sponsor utamaku sementara kopi sachet wkwk'", 16, 1200, 2, "KopiSusu", "#48c9b0", "WKWK sponsor kopi sachet sejuta umat 😂"],
			["Jawab: 'Gak butuh sponsor'", 5, 300, 0, "MasAgus", "#5dade2", "Independen banget bang Rudi!"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton bilang: 'Bang jangan lupa peregangan biar punggung gak pegal!'",
		"opsi": [
			["Langsung peregangan bahu & ajak chat ikut peregangan!", 15, 1100, 2, "Siti_99", "#58d68d", "Mantap bang posture check! 👍"],
			["Ucapin makasih karena diingetin", 11, 700, 1, "DindaChan", "#af7ac5", "Jaga kesehatan selalu ya bang!"],
			["Jawab: 'Punggungku masih kuat kok'", 6, 300, 0, "Raka_ID", "#f5b041", "Awas nanti encok bang wkwk"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton notice kalender 2027 di dindingmu!",
		"opsi": [
			["Bilang: 'Biar selalu ingat tanggal & gak lupa hari libur!'", 14, 1000, 2, "WargaKos", "#58d68d", "Rapi banget bang hidupnya terjadwal!"],
			["Bercanda: 'Buat nandain tanggal gajian & tanggal tua!'", 16, 1200, 2, "Raka_ID", "#f4d03f", "WKWK tanggal tua wajib diwaspadai 😂"],
			["Jawab: 'Cuma tempelan biasa'", 4, 200, 0, "MasAgus", "#eb984e", "Keren kok bang kalendernya"]
		]
	},
	{
		"tanya": "[RANDOM] Chat tiba-tiba jadi sepi 5 detik karena penonton pada fokus nonton!",
		"opsi": [
			["Pancing obrolan seru: 'Yang masih melek ketik HADIR!'", 16, 1200, 2, "BudiGaming", "#58d68d", "HADIR BANG!! Lagi fokus nonton nih!"],
			["Lanjutkan konten dengan energi penuh biar makin seru", 13, 900, 1, "ProPlayer99", "#5dade2", "Seru banget sampai lupa ngetik chat!"],
			["Ikutan diam bengong lihat layar", -10, 0, -1, "BocilEpep", "#ec7063", "Lah kok jadi hening semua bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton tanya: 'Bang kalau stream mati lampu tiba-tiba gimana?'",
		"opsi": [
			["Bercanda: 'Ya udah langsung pindah ke kasur tidur wkwk'", 16, 1200, 2, "Raka_ID", "#48c9b0", "WKWK solusi paling bijak bang 😂"],
			["Jawab: 'Doain aja listrik aman lancar jaya!'", 12, 800, 1, "Siti_99", "#58d68d", "Aamiin semoga lancar terus!"],
			["Jawab: 'Pasti kesel banget lah'", 5, 300, 0, "MasAgus", "#5dade2", "Iya sih bikin kaget kalau mati lampu"]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton minta kamu kasih rating 1-10 buat suasana live hari ini!",
		"opsi": [
			["Jawab: '10/10 karena penonton hari ini paling asik!'", 17, 1400, 2, "Nadia07", "#f4d03f", "AWW 10/10 JUGA BUAT BANG RUDI!! ❤️"],
			["Jawab: '9/10, biar besok bisa lebih keren lagi!'", 14, 1000, 2, "MasAgus", "#58d68d", "Mantap selalu mau berkembang!"],
			["Jawab: '5/10 biasa aja'", -9, 0, -1, "DindaChan", "#ec7063", "Yah kok cuma 5 sih bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang berapa lama sih biasanya durasi live abang?'",
		"opsi": [
			["Jawab: 'Sekitar 5 sampai 7 menit full seru tanpa jeda!'", 14, 1000, 2, "BudiGaming", "#58d68d", "Pas banget durasinya padat & seru!"],
			["Jawab: 'Sampai penonton puas dan stamina cukup!'", 15, 1100, 2, "KopiSusu", "#48c9b0", "Mantap bang gas terus!"],
			["Jawab: 'Sebentar aja biar cepat'", -7, 0, -1, "BocilEpep", "#ec7063", "Yah jangan cepet-cepet dong bang..."]
		]
	},
	{
		"tanya": "[RANDOM] Penonton notice ada tanaman hijau kecil di rak kamar!",
		"opsi": [
			["Bilang: 'Biar ada yang hijau-hijau biar mata segar!'", 14, 1000, 2, "Siti_99", "#58d68d", "Bener bang mata butuh lihat yang hijau! 🪴"],
			["Bercanda: 'Itu tanaman plastik jadi gak pernah layu wkwk'", 15, 1100, 2, "Raka_ID", "#f5b041", "WKWK anti ribet siram-siram 😂"],
			["Jawab: 'Gak tau nemu di mana'", 4, 200, 0, "WargaKos", "#eb984e", "Lucu kok bang tanamannya"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton bilang: 'Bang makasih ya udah bikin hariku lebih ceria!'",
		"opsi": [
			["Balas tulus: 'Sama-sama! Kehadiran kalian juga bikin aku semangat!'", 18, 1500, 3, "Nadia07", "#f4d03f", "Streamer paling baik sedunia!! 😭❤️"],
			["Senyum hangat & kasih tanda hati ke kamera", 15, 1100, 2, "DindaChan", "#af7ac5", "Sehat terus bang Rudi!"],
			["Jawab: 'Iya sama-sama'", 6, 300, 0, "MasAgus", "#5dade2", "Singkat tapi tulus ya bang haha"]
		]
	},
	{
		"tanya": "[RANDOM] Ada penonton ngasih tantangan: jangan bilang kata 'guys' selama 1 menit!",
		"opsi": [
			["Terima! Ganti panggil penonton jadi 'Kawan-kawan RGB!'", 16, 1200, 2, "KopiSusu", "#48c9b0", "Haha keren panggilannya 'Kawan RGB'!"],
			["Terima tapi 3 detik kemudian langsung keceplosan 'guys'!", 15, 1100, 2, "Raka_ID", "#f4d03f", "WKWKWK 3 DETIK LANGSUNG GAGAL 😂"],
			["Tolak: 'Susah banget udah kebiasaan'", 6, 400, 0, "BudiGaming", "#5dade2", "Emang refleks streamer itu kata 'guys' wkwk"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton nanya: 'Bang upgrade gear selanjutnya mau beli apa?'",
		"opsi": [
			["Jawab: 'Mau upgrade Mic & Webcam 4K biar makin HD!'", 15, 1100, 2, "ProPlayer99", "#58d68d", "Mantap! Nanti makin jernih streamnya!"],
			["Jawab: 'Internet Fiber dulu biar anti nge-lag!'", 14, 1000, 2, "Dimas_21", "#5dade2", "Bener bang internet nomor 1!"],
			["Jawab: 'Belum tau uangnya belum cukup'", 9, 600, 1, "WargaKos", "#f5b041", "Semangat nabungnya bang!"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton bilang: 'Bang gak kerasa udah seru banget dari tadi!'",
		"opsi": [
			["Bilang: 'Waktu emang cepet banget kalau lagi bareng kalian!'", 16, 1300, 2, "Siti_99", "#58d68d", "Setuju banget gak kerasa waktu jalan!"],
			["Ajak penonton tetap stay sampai akhir stream!", 14, 1000, 2, "SultanSawer", "#f4d03f", "Siap stay sampai closing bang! 🔥"],
			["Jawab: 'Iya nih udah mulai capek'", -6, 100, 0, "Nadia07", "#eb984e", "Jangan lupa istirahat habis ini ya bang"]
		]
	},
	{
		"tanya": "[RANDOM] Penonton minta kamu tutup sesi nanti dengan salam khas!",
		"opsi": [
			["Siapin salam khas: 'Stay RGB, Stay Keren, Sampai Jumpa!'", 17, 1400, 3, "BudiGaming", "#f4d03f", "STAY RGB STAY KEREN!! ICONIC BANGET!! 🔥"],
			["Lambaikan tangan & bilang 'Makasih semua udah hadir!'", 14, 1000, 2, "DindaChan", "#af7ac5", "Ditunggu live besok ya bang Rudi! ❤️"],
			["Bilang: 'Gak perlu salam khas ah'", -5, 100, 0, "BocilEpep", "#eb984e", "Padahal keren kalau punya tagline bang"]
		]
	}
]
