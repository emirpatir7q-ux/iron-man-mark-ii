extends Control

var telemetry: Dictionary = {
	"altitude": 0.0,
	"speed": 0.0,
	"temp": 20.0,
	"frost": 0.0,
	"reactor": 100.0,
	"condition": 100.0,
	"flying": false,
	"first_person": false
}
var jarvis_text: String = "MARK II ONLINE"
var scan_angle: float = 0.0
var pulse_time: float = 0.0

const HOLO_BLUE := Color(0.18, 0.78, 1.0, 0.85)
const HOLO_CYAN := Color(0.45, 0.95, 1.0, 0.65)
const HOLO_WARN := Color(1.0, 0.32, 0.22, 0.9)
const HOLO_ICE  := Color(0.65, 0.92, 1.0, 0.92)

func _process(delta: float) -> void:
	scan_angle += delta * (1.2 if telemetry["flying"] else 0.45)
	pulse_time += delta
	queue_redraw()

func update_telemetry(data: Dictionary) -> void:
	telemetry = data

func set_jarvis_message(msg: String) -> void:
	jarvis_text = msg

func _draw() -> void:
	var center := size * 0.5
	var frost: float = telemetry.get("frost", 0.0)
	var is_icing: bool = frost > 25.0
	var primary: Color = HOLO_WARN if frost > 70.0 else (HOLO_ICE if is_icing else HOLO_BLUE)

	var base_r: float = min(size.x, size.y) * 0.14
	draw_arc(center, base_r, scan_angle, scan_angle + PI * 0.7, 32, primary, 2.0)
	draw_arc(center, base_r, scan_angle + PI, scan_angle + PI * 1.7, 32, primary, 2.0)
	draw_arc(center, base_r * 1.25, -scan_angle * 0.7, -scan_angle * 0.7 + PI * 0.45, 24, HOLO_CYAN, 1.5)
	draw_arc(center, base_r * 1.25, -scan_angle * 0.7 + PI, -scan_angle * 0.7 + PI * 1.45, 24, HOLO_CYAN, 1.5)

	draw_line(center + Vector2(-22, 0), center + Vector2(-8, 0), primary, 2.0)
	draw_line(center + Vector2(8, 0), center + Vector2(22, 0), primary, 2.0)
	draw_line(center + Vector2(0, -22), center + Vector2(0, -8), primary, 2.0)
	draw_line(center + Vector2(0, 8), center + Vector2(0, 22), primary, 2.0)

	if telemetry.get("first_person", false):
		draw_arc(center, min(size.x, size.y) * 0.46, 0.0, TAU, 64, Color(primary.r, primary.g, primary.b, 0.25), 3.0)

	var left_pos := Vector2(size.x * 0.14, center.y)
	var r_power: float = clampf(telemetry.get("reactor", 100.0) / 100.0, 0.0, 1.0)
	draw_arc(left_pos, 58.0, 0.0, TAU, 36, Color(primary.r, primary.g, primary.b, 0.2), 6.0)
	draw_arc(left_pos, 58.0, -PI * 0.5, -PI * 0.5 + (TAU * r_power), 36, primary, 6.0)
	_draw_hud_text(left_pos + Vector2(-28, 6), "ARC %d%%" % int(r_power * 100.0), primary)

	var right_pos := Vector2(size.x * 0.86, center.y)
	var f_ratio: float = clampf(frost / 100.0, 0.0, 1.0)
	draw_arc(right_pos, 58.0, 0.0, TAU, 36, Color(HOLO_BLUE.r, HOLO_BLUE.g, HOLO_BLUE.b, 0.2), 6.0)
	draw_arc(right_pos, 58.0, -PI * 0.5, -PI * 0.5 + (TAU * f_ratio), 36, HOLO_WARN if f_ratio > 0.7 else HOLO_ICE, 6.0)
	_draw_hud_text(right_pos + Vector2(-26, 6), "ICE %d%%" % int(frost), primary)

	_draw_hud_text(Vector2(28, 40), "ALT  %.1f M" % telemetry.get("altitude", 0.0), primary)
	_draw_hud_text(Vector2(28, 66), "SPD  %.1f M/S" % telemetry.get("speed", 0.0), primary)
	_draw_hud_text(Vector2(size.x - 190, 40), "TEMP %.1f C" % telemetry.get("temp", 20.0), primary)
	_draw_hud_text(Vector2(size.x - 190, 66), "INTG %d%%" % int(telemetry.get("condition", 100.0)), primary)

	var pulse := 0.75 + 0.25 * sin(pulse_time * 4.0)
	var banner_rect := Rect2(center.x - 240, 18, 480, 34)
	draw_rect(banner_rect, Color(0.02, 0.1, 0.2, 0.55), true)
	draw_rect(banner_rect, Color(primary.r, primary.g, primary.b, pulse), false, 1.5)
	_draw_hud_text(Vector2(center.x - 220, 41), "JARVIS: " + jarvis_text.to_upper(), primary)

	if frost > 15.0:
		var ice_alpha: float = clampf((frost - 15.0) / 100.0, 0.0, 0.45)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.75, 0.93, 1.0, ice_alpha), false, 18.0)

func _draw_hud_text(pos: Vector2, text: String, col: Color) -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)
