extends Node

@export_range (0.0, 100.0) var volume_percent: float = 50.0
@export var pause_song_effect: bool = false

@export var attack_song: AudioStreamPlayer2D
@export var heal_song: AudioStreamPlayer2D
@export var walk_song: AudioStreamPlayer2D
@export var death_song: AudioStreamPlayer2D
@export var idle_song: AudioStreamPlayer2D

@export var mudeEffects: CheckBox
@export var volEffects: HSlider

var last_volume_before_mute: float = 50.0

func _ready() -> void:
	volEffects.value = volume_percent
	mudeEffects.button_pressed = volume_percent == 0.0

	volEffects.value_changed.connect(on_volume_slider_changed)
	mudeEffects.toggled.connect(on_mute_toggled)

	update_song_volumes()

func percent_to_db(percent: float) -> float:
	return lerp(-80.0, 0.0, percent / 100.0)

func update_song_volumes() -> void:
	var db = percent_to_db(volume_percent)
	for song in [attack_song, heal_song, walk_song, death_song, idle_song]:
		if song:
			song.volume_db = db
	pause_song_effect = volume_percent == 0.0

func on_volume_slider_changed(value: float) -> void:
	volume_percent = value
	mudeEffects.button_pressed = volume_percent == 0.0
	update_song_volumes()

func on_mute_toggled(button_pressed: bool) -> void:
	if button_pressed:
		last_volume_before_mute = volume_percent
		volume_percent = 0.0
	else:
		volume_percent = max(last_volume_before_mute, 10.0) # evita voltar com volume 0
	volEffects.value = volume_percent
	update_song_volumes()
