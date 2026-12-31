extends CanvasLayer

@export var player_path: NodePath
var player: Node = null

func _ready() -> void:
	if player_path:
		player = get_node_or_null(player_path)

func _on_flight_pressed() -> void:
	if player: player.toggle_flight()

func _on_cam_pressed() -> void:
	if player: player.toggle_camera()

func _on_repulsor_pressed() -> void:
	if player: player.fire_repulsor()

func _on_repair_pressed() -> void:
	if player: player.trigger_deice_and_repair()

func _on_ascend_down() -> void:
	if player: player.vertical_input = 1.0

func _on_ascend_up() -> void:
	if player: player.vertical_input = 0.0

func _on_descend_down() -> void:
	if player: player.vertical_input = -1.0

func _on_descend_up() -> void:
	if player: player.vertical_input = 0.0

func _on_fwd_down() -> void:
	if player: player.move_input = Vector2(0, -1)

func _on_back_down() -> void:
	if player: player.move_input = Vector2(0, 1)

func _on_left_down() -> void:
	if player: player.move_input = Vector2(-1, 0)

func _on_right_down() -> void:
	if player: player.move_input = Vector2(1, 0)

func _on_move_up() -> void:
	if player: player.move_input = Vector2.ZERO
