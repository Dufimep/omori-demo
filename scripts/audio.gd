extends Node

var music_player: AudioStreamPlayer
var _music_tween: Tween
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0

const SFX := {
	"move": preload("res://assets/audio/sfx/ui_move.ogg"),
	"confirm": preload("res://assets/audio/sfx/ui_confirm.ogg"),
	"step": preload("res://assets/audio/sfx/step.ogg"),
	"hit": preload("res://assets/audio/sfx/hit.ogg"),
	"heal": preload("res://assets/audio/sfx/heal.wav"),
	"emotion": preload("res://assets/audio/sfx/emotion.wav"),
	"door": preload("res://assets/audio/sfx/door.ogg"),
	"battle_start": preload("res://assets/audio/sfx/battle_start.ogg"),
	"victory": preload("res://assets/audio/sfx/victory.ogg"),
	"defeat": preload("res://assets/audio/sfx/defeat.ogg"),
}

const MUSIC := {
	"dream": preload("res://assets/audio/music/theme_dream.ogg"),
	"plain": preload("res://assets/audio/music/theme_plain.ogg"),
	"battle": preload("res://assets/audio/music/theme_lost_village.ogg"),
}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -8.0
	add_child(music_player)
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -5.0
		add_child(p)
		_sfx_players.append(p)

func play_music(key: String, fade := 0.8) -> void:
	if not MUSIC.has(key):
		return
	var stream: AudioStream = MUSIC[key]
	if music_player.stream == stream and music_player.playing:
		return
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	music_player.stop()
	music_player.stream = stream
	music_player.volume_db = -40.0
	music_player.play()
	_music_tween = create_tween()
	_music_tween.tween_property(music_player, "volume_db", -8.0, fade)

func stop_music(fade := 0.6) -> void:
	if not music_player.playing:
		return
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.tween_property(music_player, "volume_db", -40.0, fade)
	_music_tween.tween_callback(music_player.stop)

func sfx(key: String, pitch := 1.0) -> void:
	if not SFX.has(key):
		return
	var p := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	p.stream = SFX[key]
	p.pitch_scale = pitch
	p.play()
