extends Node

@export var voice_rate: float = 1.0
@export var voice_pitch: float = 0.92
@export var volume: int = 85

var _voices: PackedStringArray = []
var _selected_voice_id: String = ""
var _last_spoken: String = ""
var _cooldown: float = 0.0

func _ready() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		_voices = DisplayServer.tts_get_voices_for_language("en")
		if _voices.size() > 0:
			_selected_voice_id = _voices[0]

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta

func speak(message: String, priority: bool = false) -> void:
	if message.is_empty():
		return
	if not priority and message == _last_spoken and _cooldown > 0.0:
		return

	_last_spoken = message
	_cooldown = 4.0

	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		if priority:
			DisplayServer.tts_stop()
		DisplayServer.tts_speak(message, _selected_voice_id, volume, voice_pitch, voice_rate)
	else:
		print("[JARVIS VOICE]: ", message)
