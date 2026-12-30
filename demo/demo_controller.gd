extends Node3D
## W/S = throttle/brake, A/D = steering, Space = handbrake.
## E/Q = shift up/down, R = reverse, N = neutral.
var vehicle: GVPTVehicle
@onready var camera: Camera3D = $Camera3D

var telemetry_label: Label
var telemetry_recorder: GVPTTelemetryRecorder
var debug_visualizer: GVPTDebugVisualizer
var wheel_visuals: Array[Node3D] = []

func _enter_tree() -> void:
	vehicle = get_node("Vehicle") as GVPTVehicle
	var demo_preset := GVPTSportsRwdPreset.new()
	demo_preset.apply_to(vehicle)
	_create_wheel_visuals()

func _ready() -> void:
	_setup_surface_profiles()
	_create_surface_test_patches()
	_create_damage_visuals()
	_create_telemetry_overlay()
	telemetry_recorder = GVPTTelemetryRecorder.new()
	telemetry_recorder.name = "TelemetryRecorder"
	add_child(telemetry_recorder)
	telemetry_recorder.attach(vehicle)
	debug_visualizer = GVPTDebugVisualizer.new()
	debug_visualizer.name = "PhysicsDebugVisualizer"
	add_child(debug_visualizer)
	debug_visualizer.attach(vehicle)
	vehicle.powertrain_telemetry_updated.connect(_on_powertrain_telemetry_updated)

func _process(_delta: float) -> void:
	vehicle.throttle_input = 1.0 if Input.is_key_pressed(KEY_W) else 0.0
	vehicle.brake_input = 1.0 if Input.is_key_pressed(KEY_S) else 0.0
	vehicle.steering_input = (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
	vehicle.handbrake_input = 1.0 if Input.is_key_pressed(KEY_SPACE) else 0.0
	vehicle.clutch_pedal_input = 1.0 if Input.is_key_pressed(KEY_C) else 0.0
	_update_wheel_visuals(_delta)
	var camera_target: Vector3 = vehicle.global_position + Vector3(0.0, 5.0, 10.0)
	camera.global_position = camera.global_position.lerp(camera_target, 1.0 - exp(-4.0 * _delta))
	camera.look_at(vehicle.global_position + Vector3(0.0, 1.0, -4.0), Vector3.UP)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_E:
			vehicle.shift_up()
		KEY_Q:
			vehicle.shift_down()
		KEY_R:
			vehicle.select_reverse()
		KEY_N:
			vehicle.select_neutral()
		KEY_F1:
			vehicle.stability_config.abs_enabled = not vehicle.stability_config.abs_enabled
		KEY_F2:
			vehicle.stability_config.traction_control_enabled = not vehicle.stability_config.traction_control_enabled
		KEY_F3:
			vehicle.stability_config.stability_control_enabled = not vehicle.stability_config.stability_control_enabled
		KEY_F7:
			vehicle.torque_vectoring_config.enabled = not vehicle.torque_vectoring_config.enabled
		KEY_F8:
			vehicle.transmission_config.automatic = not vehicle.transmission_config.automatic
			vehicle.transmission_config.torque_converter_enabled = vehicle.transmission_config.automatic
		KEY_F4:
			telemetry_recorder.start_recording()
		KEY_F5:
			telemetry_recorder.stop_recording()
		KEY_F6:
			debug_visualizer.visible = not debug_visualizer.visible
		KEY_1:
			vehicle.apply_component_damage(GVPTDamageState.Component.ENGINE, 0.25)
		KEY_2:
			vehicle.apply_component_damage(GVPTDamageState.Component.SUSPENSION, 0.25)
		KEY_3:
			vehicle.apply_component_damage(GVPTDamageState.Component.STEERING, 0.25)
		KEY_4:
			vehicle.apply_component_damage(GVPTDamageState.Component.BRAKES, 0.25)
		KEY_5:
			vehicle.apply_component_damage(GVPTDamageState.Component.TIRES, 0.25)
		KEY_6:
			vehicle.apply_component_damage(GVPTDamageState.Component.BODY, 0.25)
		KEY_H:
			vehicle.repair_component(GVPTDamageState.Component.ENGINE, 1.0)
			vehicle.repair_component(GVPTDamageState.Component.TRANSMISSION, 1.0)
			vehicle.repair_component(GVPTDamageState.Component.SUSPENSION, 1.0)
			vehicle.repair_component(GVPTDamageState.Component.STEERING, 1.0)
			vehicle.repair_component(GVPTDamageState.Component.BRAKES, 1.0)
			vehicle.repair_component(GVPTDamageState.Component.TIRES, 1.0)
			vehicle.repair_component(GVPTDamageState.Component.BODY, 1.0)

func _setup_surface_profiles() -> void:
	var asphalt: GVPTSurfaceProfile = GVPTSurfaceProfile.new()
	asphalt.surface_id = &"asphalt"
	asphalt.longitudinal_grip_multiplier = 1.0
	asphalt.lateral_grip_multiplier = 1.0

	var gravel: GVPTSurfaceProfile = GVPTSurfaceProfile.new()
	gravel.surface_id = &"gravel"
	gravel.longitudinal_grip_multiplier = 0.65
	gravel.lateral_grip_multiplier = 0.7

	var ice: GVPTSurfaceProfile = GVPTSurfaceProfile.new()
	ice.surface_id = &"ice"
	ice.longitudinal_grip_multiplier = 0.12
	ice.lateral_grip_multiplier = 0.1

	vehicle.surface_profiles = [asphalt, gravel, ice]
	vehicle.rear_differential = GVPTDifferentialConfig.new()
	vehicle.rear_differential.mode = GVPTDifferentialConfig.DifferentialMode.LIMITED_SLIP
	vehicle.rear_differential.locking_strength = 0.35
	vehicle.torque_vectoring_config.enabled = true
	vehicle.torque_vectoring_config.strength = 0.2
	vehicle.transmission_config.torque_converter_enabled = true
	vehicle.engine_config.turbo_enabled = true
	vehicle.engine_config.turbo_max_torque_bonus = 0.35
	vehicle.collision_damage_enabled = true
	vehicle.collision_damage_threshold_mps = 8.0
	vehicle.collision_damage_per_mps = 0.04
	vehicle.front_axle.anti_roll_stiffness = 4500.0
	vehicle.rear_axle.anti_roll_stiffness = 3500.0
	vehicle.stability_config.abs_enabled = true
	vehicle.stability_config.traction_control_enabled = true
	vehicle.stability_config.stability_control_enabled = true
	$Ground.set_meta(&"gvpt_surface_id", &"asphalt")

func _create_wheel_visuals() -> void:
	wheel_visuals.clear()
	for wheel: GVPTWheelConfig in vehicle.wheel_configs:
		var wheel_root := Node3D.new()
		wheel_root.name = "%s_Visual" % String(wheel.name)
		wheel_root.position = wheel.mount_position + Vector3.DOWN * wheel.suspension_rest_length
		vehicle.add_child(wheel_root)

		var tire_mesh := MeshInstance3D.new()
		var tire_cylinder := CylinderMesh.new()
		tire_cylinder.top_radius = wheel.radius
		tire_cylinder.bottom_radius = wheel.radius
		tire_cylinder.height = 0.24
		tire_cylinder.radial_segments = 24
		tire_mesh.mesh = tire_cylinder
		tire_mesh.rotation.z = PI * 0.5
		var tire_material := StandardMaterial3D.new()
		tire_material.albedo_color = Color(0.035, 0.04, 0.045)
		tire_material.roughness = 0.92
		tire_mesh.material_override = tire_material
		wheel_root.add_child(tire_mesh)

		var rim_mesh := MeshInstance3D.new()
		var rim_cylinder := CylinderMesh.new()
		rim_cylinder.top_radius = wheel.radius * 0.52
		rim_cylinder.bottom_radius = wheel.radius * 0.52
		rim_cylinder.height = 0.245
		rim_cylinder.radial_segments = 20
		rim_mesh.mesh = rim_cylinder
		rim_mesh.rotation.z = PI * 0.5
		var rim_material := StandardMaterial3D.new()
		rim_material.albedo_color = Color(0.38, 0.4, 0.43)
		rim_material.metallic = 0.85
		rim_material.roughness = 0.28
		rim_mesh.material_override = rim_material
		wheel_root.add_child(rim_mesh)
		wheel_visuals.append(wheel_root)

func _update_wheel_visuals(delta: float) -> void:
	for index: int in range(mini(wheel_visuals.size(), vehicle.wheel_configs.size())):
		var wheel: GVPTWheelConfig = vehicle.wheel_configs[index]
		var visual: Node3D = wheel_visuals[index]
		var suspension_length: float = wheel.suspension_rest_length + wheel.suspension_travel
		var angular_velocity: float = 0.0
		if index < vehicle.wheel_telemetry.size():
			var telemetry: Dictionary = vehicle.wheel_telemetry[index]
			suspension_length = float(telemetry.get("suspension_length", suspension_length))
			angular_velocity = float(telemetry.get("wheel_angular_velocity", 0.0))
		visual.position = wheel.mount_position + Vector3.DOWN * suspension_length
		visual.rotation.y = deg_to_rad(-vehicle.steering_input * vehicle.max_steering_angle_degrees) if wheel.can_steer else 0.0
		visual.rotate_object_local(Vector3.RIGHT, angular_velocity * delta)

func _create_damage_visuals() -> void:
	var bumper := Node3D.new()
	bumper.name = "FrontBumper"
	bumper.position = Vector3(0.0, -0.05, -1.8)
	vehicle.add_child(bumper)
	var bumper_mesh := MeshInstance3D.new()
	var bumper_box := BoxMesh.new()
	bumper_box.size = Vector3(1.7, 0.22, 0.28)
	bumper_mesh.mesh = bumper_box
	var bumper_material := StandardMaterial3D.new()
	bumper_material.albedo_color = Color(0.12, 0.13, 0.15)
	bumper_material.metallic = 0.7
	bumper_material.roughness = 0.45
	bumper_mesh.material_override = bumper_material
	bumper.add_child(bumper_mesh)

	var damage_visuals := GVPTDamageVisualController.new()
	damage_visuals.name = "DamageVisualController"
	var chassis_binding := GVPTDamageVisualBinding.new()
	chassis_binding.component = GVPTDamageState.Component.BODY
	chassis_binding.target_path = NodePath("ChassisVisual")
	chassis_binding.deformation_scale = Vector3(0.1, 0.025, 0.08)
	chassis_binding.deformation_rotation_degrees = Vector3(0.0, 0.0, 2.0)
	var bumper_binding := GVPTDamageVisualBinding.new()
	bumper_binding.component = GVPTDamageState.Component.BODY
	bumper_binding.target_path = NodePath("FrontBumper")
	bumper_binding.deformation_scale = Vector3(0.05, 0.0, 0.0)
	bumper_binding.detach_on_destroy = true
	bumper_binding.detach_health_threshold = 0.1
	bumper_binding.detach_impulse = Vector3(0.0, 1.5, -3.0)
	damage_visuals.bindings = [chassis_binding, bumper_binding]
	vehicle.add_child(damage_visuals)
	damage_visuals.attach(vehicle)

func _create_surface_test_patches() -> void:
	# Drive forward (-Z) to cross the three tagged test surfaces.
	_create_surface_patch(&"gravel", Vector3(0.0, 0.05, -12.0), Vector3(14.0, 0.1, 8.0), Color(0.35, 0.29, 0.2))
	_create_surface_patch(&"ice", Vector3(0.0, 0.05, -24.0), Vector3(14.0, 0.1, 8.0), Color(0.55, 0.75, 0.86))
	_create_surface_patch(&"asphalt", Vector3(0.0, 0.05, -36.0), Vector3(14.0, 0.1, 8.0), Color(0.18, 0.19, 0.2))

func _create_surface_patch(surface_id: StringName, patch_position: Vector3, patch_size: Vector3, patch_color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = "%s_Surface" % String(surface_id).capitalize()
	body.position = patch_position
	body.set_meta(&"gvpt_surface_id", surface_id)
	add_child(body)

	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = patch_size
	collision.shape = box_shape
	body.add_child(collision)

	var visual := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = patch_size
	visual.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = patch_color
	material.roughness = 0.9
	visual.material_override = material
	body.add_child(visual)

func _create_telemetry_overlay() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "TelemetryOverlay"
	add_child(canvas)

	telemetry_label = Label.new()
	telemetry_label.position = Vector2(16.0, 16.0)
	telemetry_label.add_theme_font_size_override("font_size", 16)
	telemetry_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	canvas.add_child(telemetry_label)

func _on_powertrain_telemetry_updated(powertrain: Dictionary) -> void:
	var speed_kmh: float = float(powertrain.get("vehicle_speed_mps", 0.0)) * 3.6
	var gear_text: String = "R" if vehicle.current_gear == 0 else ("N" if vehicle.current_gear == 1 else str(vehicle.current_gear - 1))
	var lines: PackedStringArray = [
		"GVPT DEBUG TELEMETRY",
		"Speed: %.1f km/h    Engine: %.0f RPM    Gear: %s%s" % [
			speed_kmh,
			float(powertrain.get("engine_rpm", 0.0)),
			gear_text,
			" (SHIFTING)" if bool(powertrain.get("shifting", false)) else ""
		],
		"Temperature: %.1f C | Turbo spool: %.0f%%" % [float(powertrain.get("engine_temperature_c", 0.0)), float(powertrain.get("turbo_spool", 0.0)) * 100.0],
		"Wheel telemetry:"
	]
	for wheel_data: Dictionary in vehicle.wheel_telemetry:
		var wheel_name: String = str(wheel_data.get("wheel_name", "Wheel"))
		var contact_text: String = "grounded" if bool(wheel_data.get("grounded", false)) else "airborne"
		var slip_ratio: float = float(wheel_data.get("longitudinal_slip_ratio", 0.0))
		var surface_id: String = str(wheel_data.get("surface_id", "—"))
		lines.append("%s: %s | slip %+.2f | %s" % [wheel_name, contact_text, slip_ratio, surface_id])
	lines.append("")
	lines.append("F1 ABS: %s | F2 TCS: %s | F3 ESC: %s | F7 TV: %s" % [
		"ON" if vehicle.stability_config.abs_enabled else "OFF",
		"ON" if vehicle.stability_config.traction_control_enabled else "OFF",
		"ON" if vehicle.stability_config.stability_control_enabled else "OFF",
		"ON" if vehicle.torque_vectoring_config.enabled else "OFF"
	])
	lines.append("F4 CSV start | F5 stop | F6 force debug | F7 torque vectoring | F8 auto/manual | C clutch | 1-6 damage | H repair | W/S throttle/brake | A/D steer | Space handbrake | E/Q shift | R reverse | N neutral")
	telemetry_label.text = "\n".join(lines)
