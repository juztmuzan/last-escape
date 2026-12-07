extends Control

# Layar cerita bergaya game retro: gambar per slide di dalam bingkai,
# teks diketik di kotak bawah dengan bunyi blip, dan fade antar slide.
# Script ini dipakai semua layar cerita (intro, cerita antar level).
# Teks, gambar, dan scene tujuan diatur lewat Inspector di tiap scene.
@export var slides: Array[String] = [
	"Di sebuah pulau yang dahulu indah, hiduplah seorang pemuda yang menjalani kehidupan sederhana. Hutan lebat, pepohonan hijau, dan sungai jernih membuat pulau itu nyaman dihuni.",
	"Namun, kebakaran hutan secara besar-besaran mulai menghancurkan semuanya. Asap tebal menyelimuti langit, udara tercemar, membuat pulau tersebut kini tak layak lagi untuk dihuni.",
	"Pemuda itu harus segera pergi sebelum seluruh wilayah terbakar oleh api. Satu-satunya jalan keluar adalah dengan memasuki portal misterius di ujung pulau.",
	"Namun api ternyata telah membakar portal. Ia pun harus mencari cara agar portal tersebut tak lagi terbakar oleh api.",
	"Satu satunya hal yang bisa ia lakukan adalah mencari air untuk memadamkan api tersebut.",
	"Tetapi hal ini tidaklah semudah itu, karena akan selalu ada rintangan yang akan dihadapinya sepanjang perjalanan yang di tempuhnya."
]

# Satu gambar untuk tiap slide (urutannya sama dengan slides)
@export var gambar_slide: Array[Texture2D] = []

# Scene yang dibuka setelah slide terakhir atau saat tombol Lewati ditekan
@export_file("*.tscn") var next_scene: String = "res://scene/last_escape.tscn"

# Kecepatan ketik (huruf per detik) dan jeda sebelum pindah slide sendiri
@export var huruf_per_detik: float = 30.0
@export var jeda_otomatis: float = 3.5

const LAMA_FADE := 0.35
const WARNA_TITIK_AKTIF := Color(1, 1, 1)
const WARNA_TITIK := Color(0.3, 0.3, 0.35)

@onready var gambar: TextureRect = $Bingkai/Gambar
@onready var teks: Label = $KotakTeks/Teks
@onready var tanda_lanjut: Polygon2D = $KotakTeks/TandaLanjut
@onready var titik: HBoxContainer = $Titik
@onready var fade: ColorRect = $Fade
@onready var blip: AudioStreamPlayer = $Blip

var slide_index: int = -1
var huruf_tampil: float = 0.0
var sedang_mengetik: bool = false
var waktu_tunggu: float = 0.0
var sedang_fade: bool = false
var selesai: bool = false

func _ready() -> void:
	$btn_lewat.pressed.connect(_selesai)
	for i in slides.size():
		var t := ColorRect.new()
		t.custom_minimum_size = Vector2(10, 10)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		titik.add_child(t)
	fade.color.a = 1.0
	_slide_berikutnya()

func _process(delta: float) -> void:
	# Segitiga "lanjut" berkedip saat teks sudah tampil semua
	tanda_lanjut.visible = not sedang_mengetik and not sedang_fade and fmod(waktu_tunggu, 0.8) < 0.5
	if sedang_fade or selesai:
		return
	if sedang_mengetik:
		var sebelum := int(huruf_tampil)
		huruf_tampil += huruf_per_detik * delta
		var sekarang := int(huruf_tampil)
		teks.visible_characters = sekarang
		if sekarang != sebelum and sekarang % 2 == 0 and sekarang <= teks.text.length() and teks.text[sekarang - 1] != " ":
			blip.pitch_scale = randf_range(0.95, 1.05)
			blip.play()
		if sekarang >= teks.text.length():
			_teks_penuh()
	else:
		waktu_tunggu += delta
		if waktu_tunggu >= jeda_otomatis:
			_slide_berikutnya()

func _unhandled_input(event: InputEvent) -> void:
	var tekan_klik: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or tekan_klik:
		get_viewport().set_input_as_handled()
		_lanjut()

# E / Spasi / Enter / klik: tampilkan teks penuh dulu, tekan lagi untuk slide berikutnya
func _lanjut() -> void:
	if sedang_fade or selesai:
		return
	if sedang_mengetik:
		_teks_penuh()
	else:
		_slide_berikutnya()

func _teks_penuh() -> void:
	sedang_mengetik = false
	teks.visible_characters = -1
	waktu_tunggu = 0.0

func _slide_berikutnya() -> void:
	sedang_fade = true
	if slide_index >= 0:
		await _fade_ke(1.0)
	if selesai:
		return
	slide_index += 1
	if slide_index >= slides.size():
		_ganti_scene()
		return
	teks.text = slides[slide_index]
	teks.visible_characters = 0
	huruf_tampil = 0.0
	sedang_mengetik = true
	waktu_tunggu = 0.0
	if gambar_slide.size() > 0:
		gambar.texture = gambar_slide[min(slide_index, gambar_slide.size() - 1)]
	for i in titik.get_child_count():
		(titik.get_child(i) as ColorRect).color = WARNA_TITIK_AKTIF if i == slide_index else WARNA_TITIK
	await _fade_ke(0.0)
	sedang_fade = false

func _fade_ke(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "color:a", alpha, LAMA_FADE)
	await tween.finished

# Tombol Lewati: langsung ke scene tujuan (dengan fade)
func _selesai() -> void:
	if selesai:
		return
	selesai = true
	sedang_fade = true
	await _fade_ke(1.0)
	get_tree().change_scene_to_file(next_scene)

func _ganti_scene() -> void:
	selesai = true
	get_tree().change_scene_to_file(next_scene)
