extends CanvasLayer
## Lokalisasi Bahasa Indonesia untuk Until Then, by Bohan.
##
## Dimuat oleh gamenya sendiri lewat override.cfg. Tidak ada file game yang diubah di disk:
##   1. teks Indonesia dimuat dari lokalisasi-bohan.pck di sebelah skrip ini;
##   2. "Bahasa Indonesia" ditambahkan ke Settings - Language;
##   3. tahan F9 atau tombol samping mouse (belakang) = lihat teks Inggris aslinya, lepas = Indonesia lagi.
## Teks Inggris tidak ikut dibagikan: dibaca dari game milik pemain.

const LOCALE := "id"
const NAMA_BAHASA := "Bahasa Indonesia (lokalisasi by Bohan)"
const SALAM := "cuma fans gamenya ajah hehe, selamat menikmati\nyoutube.com/@bohanyt\nfan translation tidak resmi"
const PAKET := "lokalisasi-bohan/lokalisasi-bohan.pck"
const TEKS_UI := "res://assets/locales/ui-runtime-id.json"
const DIR_CERITA := "res://assets/story"
const TOMBOL := KEY_F9
const TOMBOL_MOUSE := MOUSE_BUTTON_XBUTTON1
const KEPALA_INKB := 10
const MAKS_RIWAYAT := 40
const MAKS_DICARI := 14

var _aktif := false
var _terjemahan: Translation = null
var _halaman: Array = []      # SettingsPage yang sudah dipasangi pilihan bahasa

var _DialogueText: GDScript
var _riwayat: Array = []      # {rel, teks, t}, terbaru di akhir
var _rel_cache := {}
var _peta_cache := {}         # rel -> {teks id: teks en}
var _ditahan := false
var _ditukar: Array = []      # {label, id, en}: teks label sebelum dan selama ditukar
var _coba_lagi := 0
var _tanda: Label
var _re_tag := RegEx.create_from_string("\\[[^\\]]*\\]")


# Semua autoload dibuat dulu (_init) sebelum satu pun _ready() jalan, jadi di sini teksnya sudah siap
# sebelum Game membaca pengaturan bahasa dan Store membaca database.
func _init() -> void:
	var pck := OS.get_executable_path().get_base_dir().path_join(PAKET)
	if not ProjectSettings.load_resource_pack(pck, true):
		push_error("Lokalisasi Bohan: %s tidak bisa dibuka. Ekstrak ulang ZIP-nya." % pck)
		return
	_aktif = true
	# Pemasang lama (v0.5) sudah mendaftarkan bahasanya sendiri di file game.
	if not Constants.LOCALES.has(LOCALE):
		_terjemahan = load("res://IndonesianTranslationLoader.gd").load_translation(TEKS_UI)
		if _terjemahan != null:
			TranslationServer.add_translation(_terjemahan)
	Engine.set_meta("lokalisasi_bohan", self)
	_pasang_kait_cerita()
	print("Lokalisasi Bohan aktif")


func _ready() -> void:
	layer = 127
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not _aktif:
		set_process(false)
		set_process_input(false)
		return
	_DialogueText = load("res://data/DialogueText.gd")
	if _terjemahan != null:
		# Terjemahan ini objek skrip: harus dilepas sebelum engine mematikan GDScript, kalau tidak crash saat keluar.
		get_tree().root.tree_exiting.connect(_lepas_terjemahan, CONNECT_ONE_SHOT)
	get_tree().node_added.connect(_node_baru)
	for n in _semua_node():
		_node_baru(n)

	_tanda = Label.new()
	_tanda.text = "ENGLISH"
	_tanda.position = Vector2(18, 12)
	_tanda.add_theme_font_size_override("font_size", 18)
	_tanda.add_theme_color_override("font_color", Color.WHITE)
	_tanda.add_theme_color_override("font_outline_color", Color.BLACK)
	_tanda.add_theme_constant_override("outline_size", 6)
	_tanda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tanda.visible = false
	add_child(_tanda)


func _lepas_terjemahan() -> void:
	TranslationServer.remove_translation(_terjemahan)
	_terjemahan = null


# ------------------------------------------------------------- pilihan bahasa di Settings

func _node_baru(n: Node) -> void:
	var s = n.get_script()
	if s == null:
		return
	if s.resource_path.ends_with("/SplashScreen.gd"):
		n.ready.connect(_kartu_pembuka.bind(n), CONNECT_ONE_SHOT)
		return
	if Constants.LOCALES.has(LOCALE) or not s.resource_path.ends_with("/SettingsPage.gd") or n in _halaman:
		return
	_halaman.append(n)
	if n.is_node_ready():
		_sambung_halaman(n)
	else:
		n.ready.connect(_sambung_halaman.bind(n), CONNECT_ONE_SHOT)


## Salam penggemar di bawah logo terakhir pada layar pembuka. Logonya sendiri tidak diubah.
func _kartu_pembuka(layar: Node) -> void:
	var salam := Label.new()
	salam.text = SALAM
	salam.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	salam.add_theme_font_size_override("font_size", 20)
	salam.set_anchors_preset(Control.PRESET_CENTER)
	salam.grow_horizontal = Control.GROW_DIRECTION_BOTH
	salam.offset_top = 130
	layar.content.add_child(salam)
	while is_instance_valid(layar) and is_instance_valid(layar.logo):
		salam.visible = layar.logo.visible and layar.logo.texture == layar.textures[-1]
		await get_tree().process_frame
	if is_instance_valid(salam):
		salam.queue_free()


func _sambung_halaman(hal: Node) -> void:
	var opsi: OptionButton = hal.language_option
	if opsi.item_selected.is_connected(hal._set_language):
		opsi.item_selected.disconnect(hal._set_language)
	opsi.item_selected.connect(_bahasa_dipilih.bind(hal))


func _bahasa_dipilih(i: int, hal: Node) -> void:
	if i < Constants.LOCALES.size():
		hal._set_language(i)
	elif not hal._updating:
		Game.config.locale = LOCALE
		hal._push_warning("SETTINGS_MUST_RESTART", true)


## Halaman Settings mengisi ulang daftarnya tiap kali dibuka, jadi pilihan kita ditambahkan lagi sesudahnya.
func _lengkapi_daftar() -> void:
	var asli := Constants.LOCALES.size()
	for i in range(_halaman.size() - 1, -1, -1):
		var hal = _halaman[i]
		if not is_instance_valid(hal):
			_halaman.remove_at(i)
			continue
		if not hal.is_node_ready():
			continue
		var opsi: OptionButton = hal.language_option
		if opsi.item_count == asli:
			opsi.add_item(NAMA_BAHASA)
			if Game.config.locale == LOCALE:
				opsi.selected = asli


# ------------------------------------------------------------- tahan = lihat Inggris

## Menambah pencatat ke Substory.gd di memori, supaya kita tahu baris mana yang sedang tampil.
## Kalau game-nya berubah dan titik kaitnya tidak ada, fitur ini mati sendiri dan game tetap normal.
func _pasang_kait_cerita() -> void:
	var s: GDScript = load("res://data/story/Substory.gd")
	if s == null or s.source_code.is_empty():
		return
	var src := s.source_code
	var nl := "\r\n" if src.contains("\r\n") else "\n"
	var a := "\t\tvar raw = _runner.advance().strip_edges()" + nl
	var c := "\tget: return _runner.get_choices()" + nl
	if src.count(a) != 1 or src.count(c) != 1:
		return
	var m := "Engine.get_meta(\"lokalisasi_bohan\")"
	s.source_code = src.replace(a, a + "\t\t" + m + ".catat_baris(id, raw)" + nl) \
		.replace(c, "\tget: return " + m + ".catat_pilihan(id, _runner.get_choices())" + nl)
	if s.reload() != OK:
		s.source_code = src
		s.reload()


func catat_baris(sid: String, teks: String) -> void:
	if Game.config.locale != LOCALE:
		return
	var rel := _rel(sid)
	if rel == "":
		return
	var kini := Time.get_ticks_msec()
	# pilihan jawaban dibaca gamenya berkali-kali: cukup dicatat sekali
	for i in range(_riwayat.size() - 1, maxi(-1, _riwayat.size() - 8), -1):
		if _riwayat[i]["rel"] == rel and _riwayat[i]["teks"] == teks and kini - _riwayat[i]["t"] < 5000:
			return
	_riwayat.append({"rel": rel, "teks": teks, "t": kini})
	if _riwayat.size() > MAKS_RIWAYAT:
		_riwayat.pop_front()


func catat_pilihan(sid: String, pilihan: Array) -> Array:
	for p in pilihan:
		if p is String:
			catat_baris(sid, p)
	return pilihan


func _rel(sid: String) -> String:
	if not _rel_cache.has(sid):
		var rel := _cari_rel(sid)
		if rel == "" and sid.contains("."):
			rel = _cari_rel(sid.substr(0, sid.rfind(".")) + ".$")  # lihat Story.short_from_id
		_rel_cache[sid] = rel
	return _rel_cache[sid]


func _cari_rel(sid: String) -> String:
	for rel in Story._get_possible_inkb_rel_paths(sid):
		if FileAccess.file_exists("%s/locales/%s/%s" % [DIR_CERITA, LOCALE, rel]):
			return rel
	return ""


## Teks di file cerita Inggris dan Indonesia berurutan sama, jadi pasangannya cukup dicari lewat nomor urut.
func _inggris(rel: String, teks: String) -> String:
	if not _peta_cache.has(rel):
		var peta := {}
		var id := _baca_teks("%s/locales/%s/%s" % [DIR_CERITA, LOCALE, rel])
		var en := _baca_teks("%s/%s" % [DIR_CERITA, rel])
		if id.size() == en.size():
			for i in id.size():
				var k := id[i].strip_edges()
				if not peta.has(k):
					peta[k] = en[i].strip_edges()
		_peta_cache[rel] = peta
	return _peta_cache[rel].get(teks.strip_edges(), "")


func _baca_teks(path: String) -> PackedStringArray:
	var hasil := PackedStringArray()
	if not FileAccess.file_exists(path):
		return hasil
	var b := FileAccess.get_file_as_bytes(path)
	var p := KEPALA_INKB
	while p < b.size() and (b[p] != 0 or hasil.is_empty()):
		var akhir := b.find(0, p)
		if akhir <= p:
			break
		hasil.append(b.slice(p, akhir).get_string_from_utf8())
		p = akhir + 1
	return hasil


func _input(ev: InputEvent) -> void:
	var tekan: bool = (ev is InputEventKey and ev.keycode == TOMBOL) \
		or (ev is InputEventMouseButton and ev.button_index == TOMBOL_MOUSE)
	if not tekan or Game.config.locale != LOCALE:
		return
	if ev.pressed and not _ditahan:
		_ditahan = true
		_coba_lagi = 0
		_tampilkan_inggris()
	get_viewport().set_input_as_handled()


func _process(_dt: float) -> void:
	_lengkapi_daftar()
	if not _ditahan:
		return
	if not (Input.is_key_pressed(TOMBOL) or Input.is_mouse_button_pressed(TOMBOL_MOUSE)):
		_ditahan = false
		for t in _ditukar:
			if is_instance_valid(t["label"]) and t["label"].text == t["en"]:
				t["label"].text = t["id"]
		_ditukar.clear()
		_tanda.visible = false
		return
	# Game mungkin masih "mengetik" baris itu sepanjang versi Indonesianya: jaga versi Inggris tetap penuh.
	for t in _ditukar:
		var l = t["label"]
		if is_instance_valid(l) and l is RichTextLabel and l.text == t["en"] and l.visible_characters != -1:
			l.visible_characters = -1
	# Baris baru muncul selagi tombol ditahan: tukar juga, setelah labelnya sempat terisi.
	var kini := Time.get_ticks_msec()
	if kini >= _coba_lagi and not _riwayat.is_empty():
		var umur: int = kini - _riwayat[-1]["t"]
		if umur > 100 and umur < 1500:
			_coba_lagi = kini + 200
			_tampilkan_inggris()


func _tampilkan_inggris() -> void:
	var di_layar := {}
	for l in _semua_label():
		di_layar[_rapi(l.text)] = true
	for i in range(_riwayat.size() - 1, maxi(-1, _riwayat.size() - 1 - MAKS_DICARI), -1):
		var teks: String = _riwayat[i]["teks"]
		if not _bentuk(teks).any(func(v): return _rapi(v) != "" and di_layar.has(_rapi(v))):
			continue
		var en := _inggris(_riwayat[i]["rel"], teks)
		if en != "" and en != teks:
			_ganti_di_layar(teks, en)
	_tanda.visible = not _ditukar.is_empty()


func _ganti_di_layar(lama: String, baru: String) -> void:
	var dari := _bentuk(lama)
	var ke := _bentuk(baru)
	var dari_rapi := dari.map(_rapi)
	for l in _semua_label():
		var i := dari_rapi.find(_rapi(l.text))
		if i < 0:
			continue
		var asli: String = l.text
		# label bisa membungkus teksnya, mis. [center]...[/center]: bungkusnya dipertahankan
		l.text = asli.replace(dari[i], ke[i]) if asli.contains(dari[i]) else ke[i]
		if l is RichTextLabel:
			l.visible_characters = -1
		_ditukar.append({"label": l, "id": asli, "en": l.text})


## Bentuk-bentuk sebuah baris cerita di layar: gelembung bicara, narasi, chat.
func _bentuk(s: String) -> Array:
	var isi := s
	var r = Constants.REGEX_DIALOGUE.search(s)
	if r != null and "text" in r.names:
		isi = r.strings[r.names["text"]]
	elif s.begins_with("$"):
		var narasi := _isi_narasi(s)
		if narasi != "":
			isi = narasi
	return [_DialogueText.new(isi).final_text, _DialogueText.new(s).final_text, isi, s]


func _isi_narasi(s: String) -> String:
	if not s.contains("thought"):
		return ""
	var a := s.find("\"")
	var b := s.rfind("\"")
	return s.substr(a + 1, b - a - 1) if a >= 0 and b > a else ""


func _rapi(s: String) -> String:
	return _re_tag.sub(s, "", true).strip_edges().to_lower()


func _semua_label() -> Array:
	return _semua_node().filter(func(n):
		return (n is Label or n is RichTextLabel) and n != _tanda and _terlihat(n) and _rapi(n.text) != "")


func _terlihat(l: CanvasItem) -> bool:
	if not l.is_visible_in_tree() or l.self_modulate.a < 0.01:
		return false
	var item := l
	while item != null:
		if item.modulate.a < 0.01:
			return false
		item = item.get_parent_item()
	return true


func _semua_node() -> Array:
	var hasil: Array = [get_tree().root]
	var i := 0
	while i < hasil.size():
		hasil.append_array(hasil[i].get_children())
		i += 1
	return hasil
