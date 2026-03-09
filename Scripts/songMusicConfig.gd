extends Node

@export_range (0.0, 100.0) var volume_percent: float = 50.0
@export var pause_song_music: bool = false

@export var music_song: AudioStreamPlayer2D

@export var mudeMusic: CheckBox
@export var volMusic: HSlider

var last_volume_before_mute: float = 50.0

func _ready() -> void:
	volMusic.value = volume_percent
	mudeMusic.button_pressed = volume_percent == 0.0

	volMusic.value_changed.connect(on_volume_slider_changed)
	mudeMusic.toggled.connect(on_mute_toggled)

	update_music_volume()

	# Só toca se não estiver em mute
	if not pause_song_music:
		music_song.play()

func percent_to_db(percent: float) -> float:
	if percent <= 0.0:
		return -80.0
	return log(percent / 100.0) * 15.0

func update_music_volume() -> void:
	var db = percent_to_db(volume_percent)
	music_song.volume_db = db
	pause_song_music = volume_percent == 0.0 or mudeMusic.button_pressed

func on_volume_slider_changed(value: float) -> void:
	volume_percent = value
	mudeMusic.button_pressed = volume_percent == 0.0
	update_music_volume()

	# Não parar a música ao ajustar volume — só se estiver em mute
	if not pause_song_music and not music_song.playing:
		music_song.play()

func on_mute_toggled(button_pressed: bool) -> void:
	if button_pressed:
		last_volume_before_mute = volume_percent
		volume_percent = 0.0
		music_song.stop()
	else:
		volume_percent = max(last_volume_before_mute, 10.0)
		music_song.play()

	volMusic.value = volume_percent
	update_music_volume()
