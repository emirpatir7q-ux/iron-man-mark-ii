extends CharacterBody3D

@export var move_speed: float = 20.0
@export var vertical_speed: float = 12.0
@export var stabilizer_drag: float = 6.5

@onready var third_person_cam: Camera3D = $ThirdPersonCam
@onready var first_person_cam: Camera3D = $FirstPersonCam
@onready var armor_root: Node3D = $ArmorModel
@onready var repulsor: Node3D = $ArmorModel/RightRepulsor
@onready var jarvis: Node = $"../JarvisAudio"
@onready var hud: Control = $"../HUD/HolographicHUD"

var is_flying: bool = false
var is_first_person: bool = false
var reactor_power: float = 100.0
var armor_condition: float = 100.0
var armor_temp_c: float = 21.0
var frost_level: float = 0.0
var altitude_m: float = 0.0
var move_input: Vector2 = Vector2.ZERO
var vertical_input: float = 0.0

var _armor_materials: Array[StandardMaterial3D] = []
var _last_alert: String = ""

func _ready() -> void:
	_collect_armor_materials(armor_root)
	_apply_camera_mode()
	_announce("Mark II armor systems online. Workshop diagnostics nominal.", true)

func _collect_armor_materials(node: Node) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			var mat = child.get_active_material(0)
			if mat is StandardMaterial3D:
				_armor_materials.append(mat)
		_collect_armor_materials(child)

func _physics_process(delta: float) -> void:
	altitude_m = max(0.0, global_position.y)
	_update_icing_system(delta)
	_update_armor_frost_visuals()

	var kb_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var final_dir: Vector2 = move_input if move_input.length() > 0.05 else kb_dir

	var kb_vert: float = 0.0
	if Input.is_action_pressed("ui_accept"): kb_vert += 1.0
	if Input.is_action_pressed("ui_cancel"): kb_vert -= 1.0
	var final_vert: float = vertical_input if abs(vertical_input) > 0.05 else kb_vert

	var frost_penalty: float = clampf(1.0 - (frost_level / 150.0), 0.28, 1.0)
	var current_speed: float = move_speed * frost_penalty

	if is_flying:
		var direction: Vector3 = (transform.basis * Vector3(final_dir.x, 0, final_dir.y)).normalized()
		if direction.length() > 0.0:
			velocity.x = direction.x * current_speed
			velocity.z = direction.z * current_speed
		else:
			velocity.x = move_toward(velocity.x, 0.0, stabilizer_drag * delta * 3.0)
			velocity.z = move_toward(velocity.z, 0.0, stabilizer_drag * delta * 3.0)

		if abs(final_vert) > 0.05:
			velocity.y = final_vert * vertical_speed * frost_penalty
		else:
			velocity.y = move_toward(velocity.y, 0.0, stabilizer_drag * delta * 3.0)
	else:
		if not is_on_floor():
			velocity.y -= 9.8 * delta
		velocity.x = move_toward(velocity.x, 0.0, stabilizer_drag * delta * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, stabilizer_drag * delta * 2.0)

	move_and_slide()

	if hud:
		hud.update_telemetry({
			"altitude": altitude_m,
			"speed": velocity.length(),
			"temp": armor_temp_c,
			"frost": frost_level,
			"reactor": reactor_power,
			"condition": armor_condition,
			"flying": is_flying,
			"first_person": is_first_person
		})

func _update_icing_system(delta: float) -> void:
	var ambient_temp: float = 22.0 - (altitude_m * 0.45)
	armor_temp_c = lerpf(armor_temp_c, ambient_temp, delta * 0.35)

	if armor_temp_c < -8.0 and altitude_m > 55.0:
		frost_level = clampf(frost_level + (abs(armor_temp_c) * 0.09 * delta), 0.0, 100.0)
		if frost_level > 30.0 and _last_alert != "icing_warn":
			_last_alert = "icing_warn"
			_announce("Warning: Frost accumulation detected. Recommend lowering altitude.")
		elif frost_level > 75.0 and _last_alert != "icing_crit":
			_last_alert = "icing_crit"
			_announce("Critical icing alert! Flight systems compromised. Initiate emergency descent.", true)
	else:
		frost_level = clampf(frost_level - (7.0 * delta), 0.0, 100.0)
		if frost_level < 5.0 and _last_alert != "nominal" and altitude_m < 35.0:
			_last_alert = "nominal"
			_announce("Armor temperature nominal. Flight systems fully restored.")

func _update_armor_frost_visuals() -> void:
	var f_ratio: float = clampf(frost_level / 100.0, 0.0, 1.0)
	var silver := Color(0.76, 0.79, 0.84)
	var icy := Color(0.84, 0.94, 1.0)
	for mat in _armor_materials:
		mat.albedo_color = silver.lerp(icy, f_ratio)
		mat.metallic = lerpf(0.92, 0.25, f_ratio)
		mat.roughness = lerpf(0.18, 0.72, f_ratio)

func _apply_camera_mode() -> void:
	if first_person_cam and third_person_cam:
		first_person_cam.current = is_first_person
		third_person_cam.current = not is_first_person
		armor_root.visible = not is_first_person

func toggle_flight() -> void:
	is_flying = not is_flying
	_announce("Flight mode engaged." if is_flying else "Hover thrusters disengaged.")

func toggle_camera() -> void:
	is_first_person = not is_first_person
	_apply_camera_mode()
	_announce("Helmet HUD view active." if is_first_person else "External tactical camera active.")

func fire_repulsor() -> void:
	if repulsor and repulsor.fire():
		reactor_power = max(10.0, reactor_power - 2.0)
		_announce("Repulsor discharged.")

func trigger_deice_and_repair() -> void:
	if altitude_m < 8.0:
		frost_level = 0.0
		armor_temp_c = 22.0
		armor_condition = 100.0
		reactor_power = 100.0
		_announce("Workshop de-icing and full armor maintenance complete.", true)
	else:
		_announce("Return to the workshop platform to initiate maintenance.", true)

func _announce(text: String, priority: bool = false) -> void:
	if hud:
		hud.set_jarvis_message(text)
	if jarvis:
		jarvis.speak(text, priority)
