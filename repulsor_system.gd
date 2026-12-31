extends Node3D

@onready var beam_mesh: MeshInstance3D = $BeamMesh
@onready var flash_light: OmniLight3D = $FlashLight

var _active_timer: float = 0.0
var _cooldown: float = 0.0

func _ready() -> void:
	beam_mesh.visible = false
	flash_light.visible = false

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
	if _active_timer > 0.0:
		_active_timer -= delta
		if _active_timer <= 0.0:
			beam_mesh.visible = false
			flash_light.visible = false

func fire() -> bool:
	if _cooldown > 0.0:
		return false
	_active_timer = 0.18
	_cooldown = 0.45
	beam_mesh.visible = true
	flash_light.visible = true
	return true
