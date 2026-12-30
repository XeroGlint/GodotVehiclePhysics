extends SceneTree

var failures: int = 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	_test_normalized_slip_ratio()
	_test_low_speed_stability_and_grip_cap()
	_test_surface_profile_lookup()
	_test_differential_torque_bias()
	_test_pacejka_and_load_sensitivity()
	_test_component_damage_and_repair()
	_test_torque_vectoring_bias()
	_test_vehicle_presets()
	_test_damage_visual_deformation()
	_test_wheel_rotational_dynamics()
	if failures == 0:
		print("GVPT headless validation: all checks passed.")
	else:
		push_error("GVPT headless validation: %d check(s) failed." % failures)
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: " + message)
	else:
		failures += 1
		push_error("FAIL: " + message)

func _make_wheel() -> GVPTWheelConfig:
	var wheel := GVPTWheelConfig.new()
	wheel.name = &"TestWheel"
	wheel.radius = 0.5
	wheel.grip_multiplier = 1.0
	wheel.lateral_grip_multiplier = 1.0
	wheel.can_steer = false
	return wheel

func _test_normalized_slip_ratio() -> void:
	var vehicle := GVPTVehicle.new()
	vehicle.tire_config = GVPTTireConfig.new()
	vehicle.tire_config.model = GVPTTireConfig.Model.LINEAR
	vehicle.damage_state = GVPTDamageState.new()
	vehicle.lateral_stiffness = 9000.0
	vehicle.longitudinal_slip_stiffness = 18000.0
	vehicle.minimum_slip_speed_reference = 2.0
	var result: Dictionary = vehicle._calculate_tire_force(
		Transform3D.IDENTITY,
		Vector3(0.0, 0.0, -5.0),
		Vector3.UP,
		Vector3.UP,
		_make_wheel(),
		4000.0,
		12.0,
		1.0,
		1.0
	)
	_check(is_equal_approx(float(result["longitudinal_slip_ratio"]), 1.0 / 6.0), "normalized slip ratio uses wheel and contact speed")
	_check(is_equal_approx(float(result["longitudinal_force"]), 3000.0), "linear slip force is calculated before the grip cap")
	vehicle.free()

func _test_low_speed_stability_and_grip_cap() -> void:
	var vehicle := GVPTVehicle.new()
	vehicle.tire_config = GVPTTireConfig.new()
	vehicle.tire_config.model = GVPTTireConfig.Model.LINEAR
	vehicle.damage_state = GVPTDamageState.new()
	vehicle.longitudinal_slip_stiffness = 18000.0
	vehicle.minimum_slip_speed_reference = 2.0
	var result: Dictionary = vehicle._calculate_tire_force(
		Transform3D.IDENTITY,
		Vector3.ZERO,
		Vector3.UP,
		Vector3.UP,
		_make_wheel(),
		1000.0,
		1.0,
		1.0,
		1.0
	)
	var force: Vector3 = result["force"]
	_check(is_equal_approx(float(result["longitudinal_slip_ratio"]), 0.25), "minimum slip reference stabilizes launch-speed division")
	_check(force.length() <= 1000.001, "combined tire force respects the friction-circle grip limit")
	vehicle.free()

func _test_surface_profile_lookup() -> void:
	var vehicle := GVPTVehicle.new()
	var collider := StaticBody3D.new()
	collider.set_meta(&"gvpt_surface_id", &"ice")
	var ice := GVPTSurfaceProfile.new()
	ice.surface_id = &"ice"
	ice.longitudinal_grip_multiplier = 0.12
	ice.lateral_grip_multiplier = 0.1
	vehicle.surface_profiles = [ice]
	var surface: Dictionary = vehicle._get_surface_grip(collider)
	_check(StringName(surface["surface_id"]) == &"ice", "surface metadata selects the matching profile")
	_check(is_equal_approx(float(surface["longitudinal"]), 0.12), "surface profile returns longitudinal grip")
	collider.free()
	vehicle.free()

func _test_differential_torque_bias() -> void:
	var vehicle := GVPTVehicle.new()
	var left_wheel := _make_wheel()
	var right_wheel := _make_wheel()
	left_wheel.drive_weight = 1.0
	right_wheel.drive_weight = 1.0
	left_wheel.drive_group = &"rear"
	right_wheel.drive_group = &"rear"
	vehicle.wheel_configs = [left_wheel, right_wheel]
	vehicle.wheel_angular_velocities = [10.0, 2.0]
	var differential := GVPTDifferentialConfig.new()
	differential.mode = GVPTDifferentialConfig.DifferentialMode.OPEN
	vehicle.rear_differential = differential
	var open_torques: Array[float] = vehicle._calculate_drive_torque_distribution(100.0)
	_check(is_equal_approx(open_torques[0], 50.0) and is_equal_approx(open_torques[1], 50.0), "open differential distributes equal weighted axle torque")
	differential.mode = GVPTDifferentialConfig.DifferentialMode.LIMITED_SLIP
	differential.locking_strength = 1.0
	differential.maximum_torque_bias_ratio = 1.5
	differential.preload_torque_nm = 40.0
	var limited_slip_torques: Array[float] = vehicle._calculate_drive_torque_distribution(100.0)
	_check(limited_slip_torques[1] > limited_slip_torques[0], "limited-slip approximation biases torque toward slower wheel")
	_check(limited_slip_torques[1] / limited_slip_torques[0] <= 1.5001, "differential respects configured torque-bias ratio")
	_check(is_equal_approx(limited_slip_torques[0] + limited_slip_torques[1], 100.0), "differential bias conserves total axle torque")
	vehicle.free()

func _test_pacejka_and_load_sensitivity() -> void:
	var tire := GVPTTireConfig.new()
	tire.model = GVPTTireConfig.Model.PACEJKA_APPROXIMATION
	var moderate_slip: float = absf(tire.evaluate_longitudinal(0.1))
	var high_slip: float = absf(tire.evaluate_longitudinal(0.5))
	_check(moderate_slip > 0.0 and high_slip > 0.0, "Pacejka approximation produces longitudinal force")
	_check(tire.get_load_grip_multiplier(8000.0) < tire.get_load_grip_multiplier(4000.0), "load sensitivity reduces grip at higher vertical load")
	_check(tire.evaluate_lateral(0.1) < 0.0, "lateral tire response opposes positive slip angle")

func _test_component_damage_and_repair() -> void:
	var damage := GVPTDamageState.new()
	var health_after_damage: float = damage.apply_damage(GVPTDamageState.Component.ENGINE, 0.3)
	_check(is_equal_approx(health_after_damage, 0.7), "component damage reduces engine health")
	var health_after_repair: float = damage.apply_damage(GVPTDamageState.Component.ENGINE, -0.2)
	_check(is_equal_approx(health_after_repair, 0.7), "negative damage cannot repair a component")
	damage.engine_health = clampf(damage.engine_health + 0.2, 0.0, 1.0)
	_check(is_equal_approx(damage.get_component_health(GVPTDamageState.Component.ENGINE), 0.9), "component health can be restored")

func _test_torque_vectoring_bias() -> void:
	var vehicle := GVPTVehicle.new()
	var left_wheel := _make_wheel()
	var right_wheel := _make_wheel()
	left_wheel.mount_position.x = -0.8
	right_wheel.mount_position.x = 0.8
	left_wheel.drive_weight = 1.0
	right_wheel.drive_weight = 1.0
	left_wheel.drive_group = &"rear"
	right_wheel.drive_group = &"rear"
	vehicle.wheel_configs = [left_wheel, right_wheel]
	vehicle.wheel_angular_velocities = [0.0, 0.0]
	vehicle.steering_input = 1.0
	vehicle.torque_vectoring_config = GVPTTorqueVectoringConfig.new()
	vehicle.torque_vectoring_config.enabled = true
	vehicle.torque_vectoring_config.strength = 1.0
	vehicle.torque_vectoring_config.maximum_bias_ratio = 1.5
	var torques: Array[float] = vehicle._calculate_drive_torque_distribution(100.0)
	_check(torques[0] > torques[1], "right-hand cornering biases torque toward the outside left wheel")
	_check(is_equal_approx(torques[0] + torques[1], 100.0), "torque vectoring preserves total axle torque")
	vehicle.free()

func _test_vehicle_presets() -> void:
	var vehicle := GVPTVehicle.new()
	var compact := GVPTCompactFwdPreset.new()
	compact.apply_to(vehicle)
	_check(vehicle.wheel_configs.size() == 4, "compact preset builds a four-wheel layout")
	_check(vehicle.wheel_configs[0].drive_weight > 0.0 and vehicle.wheel_configs[2].drive_weight == 0.0, "compact preset configures front-wheel drive")
	var sports := GVPTSportsRwdPreset.new()
	sports.apply_to(vehicle)
	_check(vehicle.wheel_configs[0].drive_weight == 0.0 and vehicle.wheel_configs[2].drive_weight > 0.0, "sports preset configures rear-wheel drive")
	_check(vehicle.vehicle_modules.size() == 1, "sports preset attaches its aerodynamic module")
	var rally := GVPTRallyAwdPreset.new()
	rally.apply_to(vehicle)
	_check(vehicle.wheel_configs[0].drive_weight > 0.0 and vehicle.wheel_configs[2].drive_weight > 0.0, "rally preset configures all-wheel drive")
	_check(vehicle.front_differential != null and vehicle.rear_differential != null, "rally preset configures front and rear differentials")
	vehicle.free()

func _test_damage_visual_deformation() -> void:
	var vehicle := GVPTVehicle.new()
	vehicle.damage_state = GVPTDamageState.new()
	var visual := Node3D.new()
	visual.name = "DamageTarget"
	vehicle.add_child(visual)
	var controller := GVPTDamageVisualController.new()
	var binding := GVPTDamageVisualBinding.new()
	binding.component = GVPTDamageState.Component.BODY
	binding.target_path = NodePath("DamageTarget")
	binding.deformation_scale = Vector3(0.5, 0.0, 0.0)
	controller.bindings = [binding]
	vehicle.add_child(controller)
	controller.attach(vehicle)
	controller._apply_binding_visual(binding, 0.5)
	_check(is_equal_approx(visual.scale.x, 0.75), "body damage applies proportional visual deformation")
	vehicle.free()

func _test_wheel_rotational_dynamics() -> void:
	var vehicle := GVPTVehicle.new()
	var wheel := _make_wheel()
	wheel.rotational_inertia = 1.2
	vehicle.wheel_angular_velocities = [0.0]
	vehicle._step_wheel_rotation(0, 0.1, 100.0, 0.0, 0.0, wheel, 0.0)
	_check(is_equal_approx(vehicle.wheel_angular_velocities[0], 100.0 * 0.1 / 1.2), "airborne wheel accelerates from drive torque")
	vehicle.wheel_angular_velocities[0] = 0.0
	vehicle._step_wheel_rotation(0, 0.1, 0.0, -1000.0, 1.0, wheel, 5.0)
	_check(is_equal_approx(vehicle.wheel_angular_velocities[0], 0.0), "brake torque at standstill does not reverse the wheel")
	vehicle.free()
