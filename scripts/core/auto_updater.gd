extends Node

# ==========================================================
# AUTO-UPDATER (.PCK IN-APP PATCH) - Become a Streamer
# Memuat patch.pck otomatis saat startup & cek update dari GitHub Releases!
# ==========================================================

const VERSION_URL = "https://github.com/Upinnnn/game-streamer/releases/download/latest-patch/version.json"
const PATCH_PCK_PATH = "user://patch.pck"
const PATCH_TMP_PATH = "user://patch_tmp.pck"
const PATCH_VER_PATH = "user://patch_version.txt"

var local_version: int = 1
var remote_version: int = 0
var remote_pck_url: String = ""
var remote_notes: String = ""
var remote_size_mb: float = 0.0

var http_check: HTTPRequest
var http_dl: HTTPRequest
var sedang_download: bool = false
var _cek_manual: bool = false

# UI Popup Update (CanvasLayer paling atas)
var ui_layer: CanvasLayer
var panel_bg: ColorRect
var card_upd: PanelContainer
var lbl_title: Label
var lbl_info: Label
var bar_dl: ProgressBar
var lbl_prog: Label
var btn_download: Button
var btn_nanti: Button

func _enter_tree():
	# 1. Muat patch.pck SEBELUM scene utama (warung_3d.tscn) di-instantiate!
	if not OS.has_feature("web") and FileAccess.file_exists(PATCH_PCK_PATH):
		var ok = ProjectSettings.load_resource_pack(PATCH_PCK_PATH, true)
		if ok:
			print("[AutoUpdater] Patch .pck berhasil dimuat dari ", PATCH_PCK_PATH)
	local_version = _baca_versi_lokal()

func _ready():
	if OS.has_feature("web"):
		return # Versi Web otomatis update saat refresh browser
	http_check = HTTPRequest.new()
	http_check.timeout = 10.0
	http_check.max_redirects = 8
	http_check.request_completed.connect(_on_check_completed)
	add_child(http_check)

	http_dl = HTTPRequest.new()
	http_dl.timeout = 120.0
	http_dl.max_redirects = 8
	http_dl.use_threads = true
	http_dl.request_completed.connect(_on_dl_completed)
	add_child(http_dl)

	_buat_ui_updater()

	# Otomatis cek update di background (hanya di build export Android/PC, bukan saat edit di Godot Editor)
	if not OS.has_feature("editor"):
		await get_tree().create_timer(3.0).timeout
		cek_update(false)

func _baca_versi_lokal() -> int:
	var v_baked := 1
	if FileAccess.file_exists("res://patch_version.json"):
		var f = FileAccess.open("res://patch_version.json", FileAccess.READ)
		if f != null:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				v_baked = int(parsed.get("version", 1))
	var v_user := 0
	if FileAccess.file_exists(PATCH_VER_PATH):
		var fu = FileAccess.open(PATCH_VER_PATH, FileAccess.READ)
		if fu != null:
			v_user = int(fu.get_as_text().strip_edges())
			fu.close()
	return max(v_baked, v_user)

func _simpan_versi_lokal(v: int):
	var f = FileAccess.open(PATCH_VER_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(str(v))
		f.close()

func cek_update(manual: bool = false):
	if OS.has_feature("web") or sedang_download or http_check == null:
		return
	_cek_manual = manual
	var err = http_check.request(VERSION_URL + "?t=" + str(int(Time.get_unix_time_from_system())))
	if err != OK and manual:
		_tampil_popup("Cek Update", "Gagal menghubungi server update. Cek koneksi internet kamu.", false)

func _on_check_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		if _cek_manual:
			_tampil_popup("Cek Update", "Tidak dapat mengecek update (Offline / server sibuk).", false)
		return
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	remote_version = int(parsed.get("version", 0))
	remote_pck_url = str(parsed.get("pck_url", ""))
	remote_notes = str(parsed.get("notes", "Pembaruan fitur & optimasi terbaru"))
	remote_size_mb = float(parsed.get("size_mb", 0.0))

	if remote_version > local_version and remote_pck_url != "":
		var sz_txt = (" (%.1f MB)" % remote_size_mb) if remote_size_mb > 0.1 else ""
		var msg = "Versi baru v" + str(remote_version) + sz_txt + " siap diunduh!\n" \
			+ "(Versi saat ini: v" + str(local_version) + ")\n\n" \
			+ "Catatan:\n" + remote_notes + "\n\n" \
			+ "Update langsung di dalam game — tidak perlu uninstall & save game tetap aman!"
		_tampil_popup("🚀 UPDATE BARU TERSEDIA!", msg, true)
	elif _cek_manual:
		_tampil_popup("✅ Game Sudah Terbaru", "Kamu sudah memakai versi terbaru (v" + str(local_version) + ").", false)

func _mulai_download_patch():
	if sedang_download or remote_pck_url == "":
		return
	sedang_download = true
	btn_download.disabled = true
	btn_nanti.disabled = true
	bar_dl.visible = true
	lbl_prog.visible = true
	bar_dl.value = 0.0
	lbl_prog.text = "Menghubungkan ke server..."
	http_dl.download_file = PATCH_TMP_PATH
	var err = http_dl.request(remote_pck_url)
	if err != OK:
		sedang_download = false
		btn_download.disabled = false
		btn_nanti.disabled = false
		lbl_prog.text = "Gagal memulai download (kode " + str(err) + ")."

func _process(_delta):
	if not sedang_download or http_dl == null:
		return
	var dl_bytes = http_dl.get_downloaded_bytes()
	var tot_bytes = http_dl.get_body_size()
	var dl_mb = float(dl_bytes) / 1048576.0
	if tot_bytes > 0:
		var tot_mb = float(tot_bytes) / 1048576.0
		var pct = clamp(float(dl_bytes) / float(tot_bytes) * 100.0, 0.0, 100.0)
		bar_dl.value = pct
		lbl_prog.text = "Mengunduh update... %.0f%% (%.1f / %.1f MB)" % [pct, dl_mb, tot_mb]
	else:
		lbl_prog.text = "Mengunduh update... %.1f MB" % dl_mb

func _on_dl_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray):
	sedang_download = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or not FileAccess.file_exists(PATCH_TMP_PATH):
		btn_download.disabled = false
		btn_nanti.disabled = false
		lbl_prog.text = "❌ Download gagal (HTTP " + str(response_code) + "). Coba lagi nanti."
		return

	var fchk = FileAccess.open(PATCH_TMP_PATH, FileAccess.READ)
	var fsize = fchk.get_length() if fchk != null else 0
	if fchk != null:
		fchk.close()
	if fsize < 100000:
		btn_download.disabled = false
		btn_nanti.disabled = false
		lbl_prog.text = "❌ File update tidak valid. Coba lagi nanti."
		return

	# Ganti patch lama dengan patch baru secara aman
	var dir = DirAccess.open("user://")
	if dir != null:
		if dir.file_exists("patch.pck"):
			dir.remove("patch.pck")
		dir.rename("patch_tmp.pck", "patch.pck")
	_simpan_versi_lokal(remote_version)
	local_version = remote_version

	bar_dl.value = 100.0
	lbl_prog.text = "✅ Update v" + str(remote_version) + " selesai! Memuat ulang game..."
	ProjectSettings.load_resource_pack(PATCH_PCK_PATH, true)
	await get_tree().create_timer(1.0).timeout
	panel_bg.visible = false
	get_tree().reload_current_scene()

func _st(bg: Color, _border: Color = Color(0.08, 0.08, 0.10, 1.0), rad: int = 12, bw: int = 3, px: int = 16, py: int = 12) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color(0.08, 0.08, 0.10, 1.0)
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	if bw > 0:
		s.shadow_color = Color(0.08, 0.08, 0.10, 1.0)
		s.shadow_size = 1
		s.shadow_offset = Vector2(4, 4)
	s.content_margin_left = px; s.content_margin_right = px
	s.content_margin_top = py; s.content_margin_bottom = py
	return s

func _buat_ui_updater():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 95
	add_child(ui_layer)

	panel_bg = ColorRect.new()
	panel_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_bg.color = Color(0.02, 0.03, 0.06, 0.72)
	panel_bg.visible = false
	ui_layer.add_child(panel_bg)

	card_upd = PanelContainer.new()
	card_upd.anchor_left = 0.5; card_upd.anchor_right = 0.5
	card_upd.anchor_top = 0.5; card_upd.anchor_bottom = 0.5
	card_upd.offset_left = -220; card_upd.offset_right = 220
	card_upd.offset_top = -150; card_upd.offset_bottom = 150
	card_upd.add_theme_stylebox_override("panel", _st(Color(1.0, 0.992, 0.949, 1.0), Color(0.08, 0.08, 0.10, 1.0), 18, 3, 22, 18))
	panel_bg.add_child(card_upd)

	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card_upd.add_child(v)

	lbl_title = Label.new()
	lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_title.add_theme_font_size_override("font_size", 18)
	lbl_title.add_theme_color_override("font_color", Color(0.92, 0.34, 0.05))
	v.add_child(lbl_title)

	lbl_info = Label.new()
	lbl_info.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_info.add_theme_font_size_override("font_size", 13)
	lbl_info.add_theme_color_override("font_color", Color(0.10, 0.10, 0.14))
	v.add_child(lbl_info)

	bar_dl = ProgressBar.new()
	bar_dl.custom_minimum_size = Vector2(0, 14)
	bar_dl.max_value = 100.0
	bar_dl.show_percentage = false
	bar_dl.visible = false
	bar_dl.add_theme_stylebox_override("background", _st(Color(0.90, 0.91, 0.93, 1.0), Color(0.08, 0.08, 0.10, 1.0), 7, 2, 0, 0))
	bar_dl.add_theme_stylebox_override("fill", _st(Color(0.29, 0.87, 0.50, 1.0), Color(0.08, 0.08, 0.10, 1.0), 7, 1, 0, 0))
	v.add_child(bar_dl)

	lbl_prog = Label.new()
	lbl_prog.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_prog.add_theme_font_size_override("font_size", 12)
	lbl_prog.add_theme_color_override("font_color", Color(0.08, 0.42, 0.22))
	lbl_prog.visible = false
	v.add_child(lbl_prog)

	var h = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)

	btn_download = Button.new()
	btn_download.text = " ⬇ Update Sekarang "
	btn_download.custom_minimum_size = Vector2(170, 40)
	btn_download.add_theme_stylebox_override("normal", _st(Color(0.29, 0.87, 0.50, 1.0), Color(0.08, 0.08, 0.10, 1.0), 10, 3, 12, 6))
	btn_download.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	btn_download.pressed.connect(_mulai_download_patch)
	h.add_child(btn_download)

	btn_nanti = Button.new()
	btn_nanti.text = " Nanti Saja "
	btn_nanti.custom_minimum_size = Vector2(120, 40)
	btn_nanti.add_theme_stylebox_override("normal", _st(Color(1.0, 0.85, 0.24, 1.0), Color(0.08, 0.08, 0.10, 1.0), 10, 3, 12, 6))
	btn_nanti.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
	btn_nanti.pressed.connect(func():
		if not sedang_download:
			panel_bg.visible = false
	)
	h.add_child(btn_nanti)

func _tampil_popup(judul: String, isi: String, ada_update: bool):
	if panel_bg == null:
		return
	lbl_title.text = judul
	lbl_info.text = isi
	bar_dl.visible = false
	lbl_prog.visible = false
	btn_download.visible = ada_update
	btn_download.disabled = false
	btn_nanti.disabled = false
	btn_nanti.text = " Nanti Saja " if ada_update else " Tutup "
	panel_bg.visible = true
