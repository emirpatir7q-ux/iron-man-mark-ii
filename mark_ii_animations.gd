extends Node
class_name MarkIIAnimations

# Modular animation hooks for helmet open/close, flight posture, and repulsor recoil
static func animate_helmet(helmet_node: Node3D, open: bool, tween: Tween) -> void:
	if not helmet_node or not tween:
		return
	var target_rot_x: float = -0.75 if open else 0.0
	tween.tween_property(helmet_node, "rotation:x", target_rot_x, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func animate_flight_posture(armor_root: Node3D, flying: bool, tween: Tween) -> void:
	if not armor_root or not tween:
		return
	var target_tilt: float = -0.18 if flying else 0.0
	tween.tween_property(armor_root, "rotation:x", target_tilt, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
