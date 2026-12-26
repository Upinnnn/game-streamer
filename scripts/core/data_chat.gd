extends Object

# ==========================================================
# DATA LIVE CHAT PENONTON (120+ Komen Lucu, Serius, Hujatan
# + 35 Skenario Interaksi Penonton Saling Balas @Mention!)
# ==========================================================

# Format: [Username, HexWarna, Pesan]
const KOMEN_LUCU = [
	["BudiGaming", "#58d68d", "Hadir bang Rudiii! Baru kelar nyuci piring nih wkwk"],
	["BocilEpep", "#5dade2", "Bang mabar dong, aku udah rank grandmaster nih (boong deng)"],
	["Raka_ID", "#48c9b0", "WKWKWK mukanya serius amat kayak lagi ngerjain skripsi"],
	["WargaKos", "#a3e4d7", "Nonton live sambil makan mie rebus pake nasi, nikmat tiada tara"],
	["KucingOren", "#f39c12", "Meow meow bang (aku kucing yang pencet keyboard majikan)"],
	["OmTelolet", "#e67e22", "Bentar bang mau beli gorengan dulu, jangan di-pause livenya ya"],
	["MamatKnalpot", "#eb984e", "Halo ges, tadi yang lewat depan rumah bang Rudi itu motor saya wkwk"],
	["TukangBakso", "#f5b041", "Permisi bang, bakso urat 2 mangkok tanpa seledri udah di depan ya"],
	["WibuNolep", "#af7ac5", "Bang Rudi kalau lepas kacamata mirip karakter anime tapi lupa judulnya 😂"],
	["PakRT_Official", "#85c1e9", "Assalamualaikum warga, jangan lupa besok kerja bakti jam 7 pagi ya"],
	["Dimas_21", "#f9e79f", "Wifi tetangga lagi kenceng nih, bisa nonton 1080p tanpa buffer!"],
	["Siti_99", "#f1948a", "Salfok sama kursi pink-nya, manly banget bang wkwkwk"],
	["KopiSusu", "#eb984e", "Gelas kopi ke-3 malam ini, jantung udah nge-beat 180 BPM"],
	["AnakSenja", "#c39bd3", "Kamarnya estetik banget, cocok buat meratapi nasib sambil minum kopi"],
	["Surya12", "#76d7c4", "Baru buka stream langsung ketawa liat ekspresi bang Rudi 😂"],
	["TanteLala", "#f1948a", "Eh ini anak tetangga sebelah bukan sih? Kok gantengan di kamera ya"],
	["CiciCantik", "#f8c471", "Bang itu gitar di tembok cuma pajangan apa beneran bisa dipake? wkwk"],
	["Rizky_Ganteng", "#5dade2", "Absen yang nonton sambil rebahan terus ketimpa HP di muka ☝️"],
	["Vina_Vlogs", "#ec7063", "Tadi niatnya mau tidur jam 9, eh malah nyangkut di live bang Rudi"],
	["Nadia07", "#f1948a", "Kacamata bang Rudi anti radiasi apa anti kenyataan hidup bang? 😂"],
	["MasAgus", "#58d68d", "Istri nyuruh tidur tapi live bang Rudi terlalu seru buat ditinggal"],
	["DindaChan", "#af7ac5", "Lucu banget tiap bang Rudi ngetik kenceng kayak lagi hacking NASA"],
	["SultanSawer", "#f4d03f", "Dompet udah siap nih, tinggal nunggu momen ngakak buat nyawer!"],
	["BangJago_01", "#e74c3c", "Kalah menang gak penting, yang penting gaya dulu depan kamera!"],
	["MbakYanti", "#f5b041", "Ini kalau aku ketawa kenceng, anak kos sebelah dikira kesurupan nanti"],
	["WargaKos", "#a3e4d7", "Tanggal tua tapi hiburan tetap bintang lima di channel bang Rudi"],
	["BocilEpep", "#5dade2", "Bang besok bikin tutorial cara jadi kaya tanpa kerja dong wkwk"],
	["Raka_ID", "#48c9b0", "WKWKWK ada nyamuk lewat tuh di facecam, geplak bang!"],
	["KucingOren", "#f39c12", "Hati-hati bang kabel PC-nya jangan sampe digigit kucing"],
	["TukangBakso", "#f5b041", "Lagi jualan sepi malah ikut nonton live di gerobak wkwk"],
	["Dimas_21", "#f9e79f", "Gue kira tadi videonya nge-freeze, ternyata bang Rudi emang diem mikir"],
	["KopiSusu", "#eb984e", "Baterai HP tinggal 4% tapi tetep nekat nonton sampe mati lampu"],
	["PakRT_Official", "#85c1e9", "Itu lampu RGB kalau terang banget nanti dikira disko sama warga bang"],
	["Surya12", "#76d7c4", "Ngakak banget chat-nya pada absurd semua malam ini 😂"],
	["OmTelolet", "#e67e22", "Nonton live bang Rudi bikin lupa kalau besok hari Senin"],
	["WibuNolep", "#af7ac5", "Kasurnya rapi banget bang, gak kayak kasur gue udah kayak kapal pecah"],
	["CiciCantik", "#f8c471", "Sumpah ini stream paling santai tapi paling bikin ketawa"],
	["Rizky_Ganteng", "#5dade2", "Bang kalau lagi ngantuk cuci muka pake es batu biar seger wkwk"],
	["Vina_Vlogs", "#ec7063", "Udah subscribe dari jaman masih 0 subs nih, saksi sejarah!"],
	["BudiGaming", "#58d68d", "Jangan lupa minum air putih ges, jangan kopi mulu nanti asam lambung"],
	["MamatKnalpot", "#eb984e", "Sumpah mic-nya jernih banget, suara detak jantung aja kayaknya masuk"],
	["TanteLala", "#f1948a", "Poster band di temboknya keren-keren, selera musiknya tua ya bang 😂"],
	["AnakSenja", "#c39bd3", "Cahaya neon ungu di kamar bikin aura streamer pro-nya keluar banget"],
	["Siti_99", "#f5b041", "Komenku lewat cepet banget woy udah rame aja nih chat!"],
	["Nadia07", "#f1948a", "Semangat terus bang Rudi, nanti kalau udah 100K subs jangan lupa kita!"]
]

const KOMEN_SERIUS = [
	["ProPlayer99", "#85c1e9", "Kualitas bitrate-nya stabil banget malam ini, enak ditonton."],
	["MasAgus", "#58d68d", "Salut sama konsistensinya bang, tiap malam selalu nemenin penonton."],
	["DindaChan", "#af7ac5", "Pencahayaan kamar pas lampu utama mati tuh beneran bikin fokus ke monitor."],
	["WargaKos", "#a3e4d7", "Makasih bang udah live, abis lembur kerja rasanya langsung rileks."],
	["Dimas_21", "#f9e79f", "Saran aja bang, nanti klip momen serunya dipotong buat upload di TikTak."],
	["SultanSawer", "#f4d03f", "Kalau kualitas audio & interaksi dijaga terus, channel ini bakal cepet gede."],
	["Siti_99", "#f5b041", "Suka banget sama cara bang Rudi nanggepin chat, ramah dan gak sombong."],
	["KopiSusu", "#eb984e", "Audio BGM-nya pas banget volumenya, gak nabrak suara vokal."],
	["Vina_Vlogs", "#ec7063", "Sebagai sesama kreator pemula, aku terinspirasi banget liat perjuangan bang Rudi."],
	["ProPlayer99", "#85c1e9", "Setup dual monitor emang paling bener sih buat pantau OBS sama live chat."],
	["MbakYanti", "#f5b041", "Beneran deh, komunitas di sini jauh lebih positif dibanding channel sebelah."],
	["Rizky_Ganteng", "#5dade2", "Kalau udah ada rezeki nanti upgrade webcam biar makin tajam detailnya bang."],
	["BudiGaming", "#58d68d", "Yang penting jaga kesehatan juga bang, jangan sampe begadang lewat jam 4."],
	["Nadia07", "#f1948a", "Setiap hari pasti mampir sini dulu sebelum tidur, udah jadi rutinitas."],
	["AnakSenja", "#c39bd3", "Vibes kamarnya cozy banget, berasa ikut nongkrong bareng di situ."],
	["Surya12", "#76d7c4", "Proses gak akan mengkhianati hasil bang, pelan-pelan pasti naik subs-nya!"],
	["CiciCantik", "#f8c471", "Suka sama warna RGB ungu-birunya, kelihatan niat banget nata dekorasi."],
	["MasAgus", "#58d68d", "Nanti kalau subs udah tembus 100 bikin acara syukuran live spesial ya bang!"],
	["TanteLala", "#f1948a", "Bagus nak, daripada main gak jelas mending produktif jadi konten kreator."],
	["Raka_ID", "#48c9b0", "Jujur ini salah satu live paling nyaman buat nemenin nugas kuliah."],
	["Dimas_21", "#f9e79f", "Konsisten di jam 7 malam itu strategi bagus, algoritma bakal cepet baca jadwal."],
	["DindaChan", "#af7ac5", "Jangan terlalu dengerin komen toxic bang, fokus aja ke yang support."],
	["ProPlayer99", "#85c1e9", "Komposisi facecam di pojok kanan bawah udah pas banget, gak nutupin layar."],
	["WargaKos", "#a3e4d7", "Semoga tahun 2027 ini jadi tahun keemasan buat channel Rudi Live!"],
	["KopiSusu", "#eb984e", "Enak nih buat nemenin kerja shift malam di kantor."],
	["Vina_Vlogs", "#ec7063", "Tone suara bang Rudi tuh cocok banget buat konten santai maupun cerita."],
	["Siti_99", "#f5b041", "Seneng liat perkembangan channel ini dari hari pertama sampai sekarang."],
	["SultanSawer", "#f4d03f", "Tetap rendah hati ya bang kalau nanti udah jadi streamer papan atas."],
	["BudiGaming", "#58d68d", "Jangan lupa istirahat cukup biar besok staminanya penuh lagi."],
	["MbakYanti", "#f5b041", "Salam dari Bandung bang, selalu hadir tiap malam!"],
	["Surya12", "#76d7c4", "Salam dari Surabaya! Semangat terus ngejar target subscriber-nya."],
	["Rizky_Ganteng", "#5dade2", "Salam dari Makassar bang, live-nya lancar jaya di sini!"],
	["Nadia07", "#f1948a", "Kalau ada sponsor masuk jangan lupa dicek dulu yang terpercaya ya bang."],
	["AnakSenja", "#c39bd3", "Kadang yang dicari penonton bukan cuma jago main, tapi kehangatan obrolannya."],
	["PakRT_Official", "#85c1e9", "Mantap anak muda kreatif, semoga bisa jadi inspirasi warga sekitar!"]
]

const KOMEN_HUJATAN = [
	["HatersAbadi", "#e74c3c", "Apaan sih live garing banget, gak ada serunya sama sekali."],
	["NetizenMahaBenar", "#ec7063", "Baru liat streamer sekaku ini, kayak robot lagi baca teks."],
	["AkunKloningan", "#e74c3c", "Sepi amat penontonnya, mending tutup channel aja bang wkwk."],
	["BangJago_01", "#c0392b", "Main gitu doang nenek gue sambil merem juga bisa kali."],
	["HatersAbadi", "#e74c3c", "Suara mic-nya kayak kaleng rombeng, modal dikit napa."],
	["NetizenMahaBenar", "#ec7063", "Kursi pink, lampu kelap-kelip, dikira keren kali ya? Norak ah."],
	["AkunKloningan", "#e74c3c", "Ngapain sih pada nonton ini, buang-buang kuota doang!"],
	["BangJago_01", "#c0392b", "Skill pas-pasan kok berani-beraninya bikin live stream, malu woy!"],
	["HatersAbadi", "#e74c3c", "Udah 10 menit nonton gak ada faedahnya blas, skip!"],
	["NetizenMahaBenar", "#ec7063", "Gayanya doang sok pro streamer, subs aja masih dikit banget."],
	["AkunKloningan", "#e74c3c", "Bosen banget sumpah, ngantuk liatnya... Zzz..."],
	["HatersAbadi", "#e74c3c", "Gak kreatif ah kontennya gitu-gitu doang tiap hari."],
	["BangJago_01", "#c0392b", "Cemen banget sih reaksinya, kelihatan banget dibuat-buat."],
	["NetizenMahaBenar", "#ec7063", "Mending kerja kantoran aja bang daripada ngarepin saweran di sini."],
	["AkunKloningan", "#e74c3c", "Halah paling penontonnya bot semua ini mah wkwk."],
	["HatersAbadi", "#e74c3c", "Kacamata doang gaya, mainnya tetep aja cupu."],
	["NetizenMahaBenar", "#ec7063", "Kamarnya berantakan banget konsepnya, gak nyambung semua warnanya."],
	["BangJago_01", "#c0392b", "Yah payah banget, gue bisa 10x lebih jago dari ini!"],
	["AkunKloningan", "#e74c3c", "Streamer karbitan, ikut-ikutan tren doang paling besok pensiun."],
	["HatersAbadi", "#e74c3c", "Ngomongnya belibet, belajar public speaking dulu sana!"],
	["NetizenMahaBenar", "#ec7063", "Ini beneran ada yang mau nyawer? Aneh banget selera orang sekarang."],
	["AkunKloningan", "#e74c3c", "Layar patah-patah, internet gratisan dari warkop ya bang?"],
	["BangJago_01", "#c0392b", "Gak usah sok asik deh, garing tau gak!"],
	["HatersAbadi", "#e74c3c", "Live cuma nyari duit gampang doang, modal duduk doang."],
	["NetizenMahaBenar", "#ec7063", "Baju itu-itu terus, gak punya baju lain apa di lemari?"],
	["AkunKloningan", "#e74c3c", "Unsubscribe ah, gak jelas arah kontennya mau kemana."],
	["HatersAbadi", "#e74c3c", "Lama-lama makin membosankan, gak ada peningkatan."],
	["BangJago_01", "#c0392b", "Cupu! Udah dibilangin tetep aja salah mulu."],
	["NetizenMahaBenar", "#ec7063", "Kualitas kamera burik banget, kayak kamera HP tahun 2010."],
	["AkunKloningan", "#e74c3c", "Wkwk kasihan banget berusaha keras tapi tetep sepi."]
]

# ==========================================================
# 35 INTERAKSI PENONTON SALING BALAS KOMEN (@MENTION!)
# Setiap thread terdiri dari 2-4 pesan beruntun antar penonton
# ==========================================================
const INTERAKSI_BALASAN = [
	# 1. Haters vs Fans + Moderator
	[
		["HatersAbadi", "#e74c3c", "Apaan sih stream garing banget, mending tidur!"],
		["Siti_99", "#f5b041", "@HatersAbadi lah kalau gak suka tinggal keluar ngab, ribet amat 😂"],
		["[MOD] ModeratorGalak", "#2ecc71", "@HatersAbadi peringatan 1 ya bang, jaga ketikan di live chat!"],
		["Raka_ID", "#48c9b0", "@ModeratorGalak sikat mod jangan kasih kendor wkwk 🔥"]
	],
	# 2. Salfok Kursi Pink
	[
		["BocilEpep", "#5dade2", "Eh kursi gaming bang Rudi kok warna pink sih?"],
		["WargaKos", "#a3e4d7", "@BocilEpep itu edisi terbatas bro, yang penting nyaman duduknya wkwk"],
		["DindaChan", "#af7ac5", "@BocilEpep @WargaKos lucu tau warnanya, masuk banget sama lampu RGB-nya!"]
	],
	# 3. Debat Mie Instan
	[
		["KopiSusu", "#eb984e", "Laper banget jam segini, enaknya bikin mie goreng apa mie kuah ya?"],
		["Dimas_21", "#f9e79f", "@KopiSusu mie kuah pake telor setengah mateng + cabe rawit bro, juara!"],
		["WargaKos", "#a3e4d7", "@Dimas_21 @KopiSusu sekte mie goreng double + nasi hadir! ☝️"],
		["Siti_99", "#f1948a", "@WargaKos jangan bikin ngiler woy aku lagi diet 😭"]
	],
	# 4. Roasting Haters yang Bilang Bot
	[
		["AkunKloningan", "#e74c3c", "Halah paling penontonnya bot semua ini mah wkwk"],
		["MasAgus", "#58d68d", "@AkunKloningan beep boop saya bot dari Bekasi pak, salam kenal 😂"],
		["BudiGaming", "#58d68d", "@AkunKloningan kalau bot bisa ngetik gini udah canggih banget dong bro"],
		["ProPlayer99", "#85c1e9", "@AkunKloningan iri bilang bos, jangan nyampah di sini."]
	],
	# 5. Obrolan Setup RGB
	[
		["ProPlayer99", "#85c1e9", "Lampu neon gelombang merah di tembok itu bikin vibes studionya dapet banget."],
		["AnakSenja", "#c39bd3", "@ProPlayer99 bener bro, apalagi pas lampu utama dimatiin langsung estetik!"],
		["CiciCantik", "#f8c471", "@ProPlayer99 @AnakSenja aku jadi pengen pasang LED strip juga di kamar 😍"]
	],
	# 6. Tukang Bakso vs Pak RT
	[
		["TukangBakso", "#f5b041", "Yang mau pesen bakso malem-malem merapat, lagi mangkal depan gang!"],
		["PakRT_Official", "#85c1e9", "@TukangBakso sisain 2 bungkus ya mas, saya otw ke depan sekarang!"],
		["OmTelolet", "#e67e22", "@PakRT_Official titip satu pak RT, nanti saya ganti besok wkwk"]
	],
	# 7. Netizen Julid soal Baju
	[
		["NetizenMahaBenar", "#ec7063", "Baju kemeja putih mulu, gak punya baju lain apa?"],
		["Nadia07", "#f1948a", "@NetizenMahaBenar kan bang Rudi punya lemari baju, suka-suka dia lah mau pake apa 😒"],
		["Vina_Vlogs", "#ec7063", "@NetizenMahaBenar justru rapi kali, gak kayak kamu julid doang kerjaannya."]
	],
	# 8. Curhat Lembur Kerja
	[
		["MasAgus", "#58d68d", "Baru pulang lembur jam segini, untung bang Rudi lagi live."],
		["MbakYanti", "#f5b041", "@MasAgus semangat pak kerjanya, jangan lupa makan malam dulu!"],
		["WargaKos", "#a3e4d7", "@MasAgus sama bang, kaum pejuang rupiah ngumpul semua di sini 💪"]
	],
	# 9. Kucing Oren Ngetik
	[
		["KucingOren", "#f39c12", "dfghjkl; meoww bang ikan pindang mana?"],
		["DindaChan", "#af7ac5", "@KucingOren ya ampun gemes banget ada majikan ikut nonton live 😂"],
		["Raka_ID", "#48c9b0", "@KucingOren awas nanti keyboardnya dicakar wkwk"]
	],
	# 10. BangJago Tantang Penonton
	[
		["BangJago_01", "#c0392b", "Gampang banget itu mah, gue main 1 tangan juga menang!"],
		["ProPlayer99", "#85c1e9", "@BangJago_01 banyak omong lu bang, buktiin dong bikin channel sendiri."],
		["SultanSawer", "#f4d03f", "@BangJago_01 biasanya yang paling berisik di chat itu yang paling cepet kalah 😂"],
		["Surya12", "#76d7c4", "@SultanSawer WKWKWK kena mental langsung dia bang!"]
	],
	# 11. Absen Kota Penonton
	[
		["Surya12", "#76d7c4", "Ada yang dari Surabaya gak di chat ini?"],
		["Rizky_Ganteng", "#5dade2", "@Surya12 bukan Surabaya bro, Makassar hadir!"],
		["MbakYanti", "#f5b041", "@Surya12 @Rizky_Ganteng Bandung merapat juga nih! 🖐️"],
		["BudiGaming", "#58d68d", "Gokil penonton bang Rudi udah se-Indonesia nih!"]
	],
	# 12. Bahas Jadwal Tidur
	[
		["Vina_Vlogs", "#ec7063", "Kalian besok gak pada kuliah/kerja apa kok masih melek?"],
		["Dimas_21", "#f9e79f", "@Vina_Vlogs kuliah jam 7 pagi tapi mata gak bisa diajak kompromi wkwk"],
		["WibuNolep", "#af7ac5", "@Dimas_21 @Vina_Vlogs tidur itu untuk orang lemah (padahal besok kesiangan 😂)"]
	],
	# 13. Motor Knalpot Brong
	[
		["MamatKnalpot", "#eb984e", "Halo ges maaf ya kalau motor saya tadi kedengeran sampe mic bang Rudi"],
		["PakRT_Official", "#85c1e9", "@MamatKnalpot nah ini pelakunya! Besok ganti knalpot standar ya mas!"],
		["Raka_ID", "#48c9b0", "@MamatKnalpot @PakRT_Official WKWKWK langsung diciduk Pak RT di live chat! 😂"]
	],
	# 14. Tips Audio & Mic
	[
		["Dimas_21", "#f9e79f", "Suara mic bang Rudi makin enak didenger ya sekarang."],
		["ProPlayer99", "#85c1e9", "@Dimas_21 iya noise gate-nya udah pas, gak ada suara kipas angin masuk."],
		["KopiSusu", "#eb984e", "@ProPlayer99 berasa dengerin podcast mahal bro!"]
	],
	# 15. Haters Kena Timeout
	[
		["HatersAbadi", "#e74c3c", "Streamer gak bermutu! Bubar aja bubar!"],
		["[MOD] ModeratorGalak", "#2ecc71", "@HatersAbadi udah diperingatin masih toxic, timeout 5 menit ya! 🔨"],
		["Siti_99", "#f5b041", "@ModeratorGalak makasih mod udah bersihin sampah chat ❤️"],
		["Nadia07", "#f1948a", "Adem lagi deh chat-nya sekarang~"]
	],
	# 16. Salfok Poster Band
	[
		["AnakSenja", "#c39bd3", "Poster band di atas kasur itu keren banget sih, estetik retro!"],
		["TanteLala", "#f1948a", "@AnakSenja itu jaman tante masih muda sering dengerin band-band gitu lho"],
		["CiciCantik", "#f8c471", "@TanteLala wah tante ketahuan nih angkatannya wkwk 🤭"]
	],
	# 17. Wifi Tetangga Putus
	[
		["BocilEpep", "#5dade2", "Woy kok buram ya videonya di HP ku??"],
		["BudiGaming", "#58d68d", "@BocilEpep itu sinyal lu kali cil, di gue 1080p lancar jaya."],
		["OmTelolet", "#e67e22", "@BocilEpep geser dikit deketin tembok rumah tetangga biar dapet sinyal wifi wkwk"]
	],
	# 18. Sultan Mau Nyawer
	[
		["SultanSawer", "#f4d03f", "Malam ini vibes-nya asik banget, siap-siap hujan saweran nih!"],
		["WargaKos", "#a3e4d7", "@SultanSawer panutan kita semua! Tolong bagi recehannya buat beli galon bang 😂"],
		["Raka_ID", "#48c9b0", "@SultanSawer ampun suhu, izinkan aku menyembah saldo rekeningmu 🙏"]
	],
	# 19. Debat Kopi vs Teh
	[
		["KopiSusu", "#eb984e", "Nonton live paling bener emang ditemenin kopi susu gula aren!"],
		["DindaChan", "#af7ac5", "@KopiSusu tim es teh manis gak sih? Gak bikin deg-degan malem-malem."],
		["MasAgus", "#58d68d", "@KopiSusu @DindaChan air putih hangat aja ges, inget umur wkwk"]
	],
	# 20. Netizen Bandingin Sama Streamer Besar
	[
		["NetizenMahaBenar", "#ec7063", "Jauh banget kualitasnya sama streamer yang udah 1 juta subs."],
		["Vina_Vlogs", "#ec7063", "@NetizenMahaBenar ya jelas lah, semua streamer gede juga mulainya dari bawah kali!"],
		["Surya12", "#76d7c4", "@NetizenMahaBenar logika dipakai dikit ngab, jangan cuma bisa nyinyir."]
	],
	# 21. Salfok Gitar di Dinding
	[
		["CiciCantik", "#f8c471", "Itu gitar listrik di tembok merk apa ya? Keren warnanya!"],
		["AnakSenja", "#c39bd3", "@CiciCantik kayaknya custom klasik deh, pas banget digantung deket neon."],
		["Nadia07", "#f1948a", "@CiciCantik nanti tunggu bang Rudi live Cover Musik, pasti keren suaranya!"]
	],
	# 22. Penonton Ketiduran
	[
		["WibuNolep", "#af7ac5", "Mata udah 5 watt nih, tapi tanggung banget mau keluar..."],
		["MbakYanti", "#f5b041", "@WibuNolep tidur aja dek, jangan dipaksain nanti sakit."],
		["BocilEpep", "#5dade2", "@WibuNolep lemah! Aku aja masih kuat sampe jam 2 pagi (besok bolos)"]
	],
	# 23. Ngobrolin Kalender 2027
	[
		["PakRT_Official", "#85c1e9", "Wah cepet banget ya udah tahun 2027 aja sekarang."],
		["TanteLala", "#f1948a", "@PakRT_Official iya pak, perasaan baru kemarin tahun baru 2026."],
		["MasAgus", "#58d68d", "@PakRT_Official @TanteLala semoga tahun 2027 rezeki kita semua lancar, aamiin!"]
	],
	# 24. Haters Nyinyir Kacamata
	[
		["AkunKloningan", "#e74c3c", "Kacamatanya kegedean woy, nutupin setengah muka!"],
		["DindaChan", "#af7ac5", "@AkunKloningan eh justru itu ciri khas bang Rudi! Keren tau frame emasnya!"],
		["Siti_99", "#f5b041", "@AkunKloningan sirik aja gak kebeli kacamata kece 😂"]
	],
	# 25. Penonton Baru Masuk
	[
		["Rizky_Ganteng", "#5dade2", "Halo semua baru nemu channel ini di beranda, biasanya live jam berapa?"],
		["BudiGaming", "#58d68d", "@Rizky_Ganteng selamat datang bro! Biasanya bang Rudi live jam 7 malam sampe jam 2 pagi!"],
		["Nadia07", "#f1948a", "@Rizky_Ganteng jangan lupa subscribe ya, komunitasnya seru banget di sini!"]
	],
	# 26. Curhat Baterai HP
	[
		["OmTelolet", "#e67e22", "Aduh charger HP rusak, baterai tinggal 6% lagi 😭"],
		["Dimas_21", "#f9e79f", "@OmTelolet turunin brightness paling gelap bro, lumayan nambah 15 menit wkwk"],
		["Raka_ID", "#48c9b0", "@OmTelolet pinjem powerbank tetangga gih buruan 😂"]
	],
	# 27. BangJago Ngaku Pro
	[
		["BangJago_01", "#c0392b", "Gue dulu hampir masuk tim esports pro, cuma males latihan aja."],
		["WargaKos", "#a3e4d7", "@BangJago_01 iya bang percaya, aku juga hampir jadi astronot cuma takut ketinggian 😂"],
		["ProPlayer99", "#85c1e9", "@BangJago_01 @WargaKos WKWKWK ngakak parah balesannya!"]
	],
	# 28. Rekomendasi Makanan GoMakan
	[
		["Siti_99", "#f5b041", "Lagi pengen pesan GoMakan tapi bingung mau pesen apa malem-malem."],
		["TukangBakso", "#f5b041", "@Siti_99 pesen nasi goreng spesial atau kopi susu aja kak, mantap!"],
		["KopiSusu", "#eb984e", "@Siti_99 setuju, nasi goreng pake telor dadar gak pernah salah!"]
	],
	# 29. Pujian Buat Moderator
	[
		["Vina_Vlogs", "#ec7063", "Suka banget mod di sini gercep banget kalau ada akun spam."],
		["[MOD] ModeratorGalak", "#2ecc71", "@Vina_Vlogs siap kak, demi kenyamanan semua Pasukan RGB! 🛡️"],
		["SultanSawer", "#f4d03f", "@ModeratorGalak mantap mod, nanti aku kasih bonus kopi!"]
	],
	# 30. Diskusi Baju Nikahan
	[
		["TanteLala", "#f1948a", "Eh kapan-kapan bang Rudi live pake jas rapih dong biar kayak host TV!"],
		["CiciCantik", "#f8c471", "@TanteLala setuju tante! Pasti kelihatan ganteng & berwibawa banget!"],
		["Raka_ID", "#48c9b0", "@TanteLala @CiciCantik live pake baju nikahan terus tamunya kita semua wkwk"]
	],
	# 31. Haters Bilang Sepi
	[
		["HatersAbadi", "#e74c3c", "Cuma segini doang yang nonton? Kalah sama live jualan baju wkwk"],
		["Surya12", "#76d7c4", "@HatersAbadi yang penting penontonnya setia dan asik, bukan cuma numpang lewat."],
		["MasAgus", "#58d68d", "@HatersAbadi semua hal besar dimulai dari langkah kecil bro, belajar hargai proses."]
	],
	# 32. Salfok Lampu RGB
	[
		["BocilEpep", "#5dade2", "Kalau lampu RGB nyala terus tagihan listriknya gak bengkak ya?"],
		["ProPlayer99", "#85c1e9", "@BocilEpep lampu LED strip itu irit banget watt-nya cil, gak boros kok."],
		["WargaKos", "#a3e4d7", "@BocilEpep yang bikin boros mah AC sama PC nyala 24 jam wkwk"]
	],
	# 33. Penonton Saling Sapa
	[
		["Nadia07", "#f1948a", "Eh @DindaChan udah lama gak kelihatan di chat! Kemana aja?"],
		["DindaChan", "#af7ac5", "@Nadia07 halo Nad!! Kemarin sibuk ujian kampus, sekarang udah bebas! 🎉"],
		["Siti_99", "#f5b041", "@DindaChan @Nadia07 welcome back Dinda! Ayo ramein chat lagi!"]
	],
	# 34. Obrolan TikTak FYP
	[
		["Rizky_Ganteng", "#5dade2", "Aku tau channel ini gara-gara klip bang Rudi lewat di FYP TikTak tadi sore!"],
		["BudiGaming", "#58d68d", "@Rizky_Ganteng wah beneran FYP?! Mantap banget berarti algoritma mulai sayang nih!"],
		["Vina_Vlogs", "#ec7063", "@Rizky_Ganteng welcome to Pasukan RGB bro! 🔥"]
	],
	# 35. Semangat Bareng Sebelum Tutup
	[
		["MbakYanti", "#f5b041", "Seneng banget malam ini chat-nya rame & saling nyapa kayak keluarga."],
		["WargaKos", "#a3e4d7", "@MbakYanti bener kak, berasa punya temen begadang se-Indonesia!"],
		["BudiGaming", "#58d68d", "@MbakYanti @WargaKos gas terus Pasukan RGB, jangan kasih kendor! 🚀"]
	]
]
