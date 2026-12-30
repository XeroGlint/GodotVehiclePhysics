class_name GVPTVehicle
extends RigidBody3D
## Modular raycast vehicle chassis with configurable tire, suspension, drivetrain, and assist approximations.
## Simulation runs in _integrate_forces; built-in gravity remains enabled.

signal suspension_telemetry_updated(telemetry: Array[Dictionary])
signal powertrain_telemetry_updated(telemetry: Dictionary)
signal component_damaged(component: int, remaining_health: float)

@export var wheel_configs: Array[GVPTWheelConfig] = []
@export var engine_config: GVPTEngineConfig
@export var transmission_config: GVPTTransmissionConfig
@export var front_differential: GVPTDifferentialConfig
@export var rear_differential: GVPTDifferentialConfig
@export var surface_profiles: Array[GVPTSurfaceProfile] = []
@export var tire_config: GVPTTireConfig
@export var stability_config: GVPTStabilityConfig
@export var damage_state: GVPTDamageState
@export var front_axle: GVPTAxleConfig
@export var rear_axle: GVPTAxleConfig
@export var vehicle_modules: Array[GVPTVehicleModule] = []
@export var torque_vectoring_config: GVPTTorqueVectoringConfig

@export_group("Collision damage")
@export var collision_damage_enabled: bool = false:
	set(value):
		collision_damage_enabled = value
		if is_inside_tree():
			_configure_collision_damage_monitor()
@export_range(1.0, 50.0, 0.5) var collision_damage_threshold_mps: float = 12.0
@export_range(0.0, 0.2, 0.001) var collision_damage_per_mps: float = 0.02
@export_range(0.0, 10.0, 0.1) var collision_damage_cooldown: float = 1.0

@export_group("Suspension")
@export_flags_3d_physics var suspension_collision_mask: int = 1
@export var suspension_enabled: bool = true

@export_group("Tire forces")
@export var tire_forces_enabled: bool = true
@export_range(100.0, 30000.0, 100.0) var lateral_stiffness: float = 9000.0
## Longitudinal force response in newtons per unit of normalized slip ratio.
@export_range(1000.0, 100000.0, 500.0) var longitudinal_slip_stiffness: float = 18000.0
## Prevents unstable slip-ratio division near standstill (m/s).
@export_range(0.1, 10.0, 0.1) var minimum_slip_speed_reference: float = 2.0
@export_range(0.0, 60.0, 1.0) var max_steering_angle_degrees: float = 32.0

@export_group("Controls")
@export_range(-1.0, 1.0, 0.01) var steering_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var throttle_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var brake_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var handbrake_input: float = 0.0
## 0 = clutch engaged, 1 = clutch pedal fully depressed.
@export_range(0.0, 1.0, 0.01) var clutch_pedal_input: float = 0.0

var engine_rpm: float = 850.0
var engine_temperature_c: float = 25.0
var turbo_spool: float = 0.0
var current_gear: int = 2
var current_engine_torque_nm: float = 0.0
var current_wheel_torque_nm: float = 0.0
var shift_timer: float = 0.0
var powertrain_telemetry: Dictionary = {}
var wheel_telemetry: Array[Dictionary] = []
## Signed wheel angular speed in radians per second, indexed like wheel_configs.
var wheel_angular_velocities: Array[float] = []
var tire_force_history: Array[Vector3] = []
var _effective_steering_input: float = 0.0
var _collision_damage_cooldown_timer: float = 0.0

func _ready() -> void:
	if engine_config == null:
		engine_config = GVPTEngineConfig.new()
	if transmission_config == null:
		transmission_config = GVPTTransmissionConfig.new()
	engine_rpm = engine_config.idle_rpm
	engine_temperature_c = engine_config.ambient_temperature_c
	current_gear = 2 if transmission_config.gear_ratios.size() > 2 else 1
	wheel_angular_velocities.resize(wheel_configs.size())
	tire_force_history.resize(wheel_configs.size())
	for index: int in range(wheel_angular_velocities.size()):
		wheel_angular_velocities[index] = 0.0
	if tire_config == null:
		tire_config = GVPTTireConfig.new()
	if stability_config == null:
		stability_config = GVPTStabilityConfig.new()
	if damage_state == null:
		damage_state = GVPTDamageState.new()
	if front_axle == null:
		front_axle = GVPTAxleConfig.new()
		front_axle.axle_group = &"front"
	if rear_axle == null:
		rear_axle = GVPTAxleConfig.new()
		rear_axle.axle_group = &"rear"
	if torque_vectoring_config == null:
		torque_vectoring_config = GVPTTorqueVectoringConfig.new()
	_configure_collision_damage_monitor()
	_validate_configuration()

func _validate_configuration() -> void:
	if transmission_config.gear_ratios.size() < 3:
		push_warning("GVPT: transmission should define reverse, neutral, and at least one forward gear.")
	if not transmission_config.gear_ratios.is_empty() and transmission_config.gear_ratios[0] >= 0.0:
		push_warning("GVPT: gear_ratios[0] is expected to be negative for reverse.")
	if transmission_config.gear_ratios.size() > 1 and absf(transmission_config.gear_ratios[1]) > 0.001:
		push_warning("GVPT: gear_ratios[1] is expected to be zero for neutral.")
	if engine_config.redline_rpm <= engine_config.idle_rpm:
		push_warning("GVPT: engine redline_rpm must be greater than idle_rpm.")
	if wheel_configs.is_empty():
		push_warning("GVPT: no wheel_configs are assigned; the vehicle will not generate wheel forces.")
	for wheel: GVPTWheelConfig in wheel_configs:
		if wheel == null:
			push_warning("GVPT: wheel_configs contains an empty entry.")
		elif wheel.radius <= 0.0:
			push_warning("GVPT: wheel '%s' has a non-positive radius." % wheel.name)

func shift_up() -> void:
	if transmission_config == null or current_gear >= transmission_config.gear_ratios.size() - 1:
		return
	if current_gear == 1:
		current_gear = 2
	elif current_gear >= 2:
		current_gear += 1
	_start_gear_shift()

func shift_down() -> void:
	if transmission_config == null:
		return
	if current_gear > 2:
		current_gear -= 1
	elif current_gear == 2:
		current_gear = 1
	_start_gear_shift()

func select_reverse() -> void:
	if transmission_config == null or transmission_config.gear_ratios.is_empty():
		return
	current_gear = 0
	_start_gear_shift()

func select_neutral() -> void:
	if transmission_config == null or transmission_config.gear_ratios.size() < 2:
		return
	current_gear = 1
	_start_gear_shift()

func _start_gear_shift() -> void:
	if transmission_config != null:
		shift_timer = maxf(transmission_config.shift_duration, 0.0)

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	# Exported properties can also be assigned by scripts, so clamp them at runtime.
	steering_input = clampf(steering_input, -1.0, 1.0)
	throttle_input = clampf(throttle_input, 0.0, 1.0)
	brake_input = clampf(brake_input, 0.0, 1.0)
	handbrake_input = clampf(handbrake_input, 0.0, 1.0)
	clutch_pedal_input = clampf(clutch_pedal_input, 0.0, 1.0)

	# Keep per-wheel state aligned if wheel resources are changed at runtime.
	if wheel_angular_velocities.size() != wheel_configs.size():
		wheel_angular_velocities.resize(wheel_configs.size())
	if tire_force_history.size() != wheel_configs.size():
		tire_force_history.resize(wheel_configs.size())
	wheel_telemetry.clear()
	_collision_damage_cooldown_timer = maxf(_collision_damage_cooldown_timer - state.step, 0.0)
	var body_transform: Transform3D = state.transform
	_update_powertrain(state.step, body_transform, state.linear_velocity)
	_effective_steering_input = steering_input * damage_state.steering_health
	if stability_config.stability_control_enabled:
		var esc_correction: float = state.angular_velocity.y * stability_config.esc_yaw_rate_gain
		if absf(esc_correction) >= stability_config.esc_activation_threshold:
			_effective_steering_input = clampf(_effective_steering_input - esc_correction * stability_config.esc_strength, -1.0, 1.0)
	for module: GVPTVehicleModule in vehicle_modules:
		if module != null and module.enabled:
			module.physics_step(self, state)
	if not suspension_enabled:
		suspension_telemetry_updated.emit(wheel_telemetry)
		powertrain_telemetry_updated.emit(powertrain_telemetry)
		return

	var suspension_up: Vector3 = body_transform.basis.y.normalized()
	var space_state: PhysicsDirectSpaceState3D = state.get_space_state()
	var drive_torques: Array[float] = _calculate_drive_torque_distribution(current_wheel_torque_nm)

	for wheel_index: int in range(wheel_configs.size()):
		var wheel_config: GVPTWheelConfig = wheel_configs[wheel_index]
		if wheel_config == null or wheel_config.radius <= 0.0:
			continue

		var wheel_drive_torque: float = drive_torques[wheel_index]

		var brake_amount: float = brake_input * wheel_config.brake_weight * damage_state.brakes_health
		if not wheel_config.can_steer:
			brake_amount = maxf(brake_amount, handbrake_input * wheel_config.brake_weight * damage_state.brakes_health)

		var mount_world: Vector3 = body_transform * wheel_config.mount_position
		var ray_length: float = wheel_config.suspension_rest_length + wheel_config.suspension_travel + wheel_config.radius
		var ray_end: Vector3 = mount_world - suspension_up * ray_length
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(mount_world, ray_end, suspension_collision_mask, [get_rid()])
		query.collide_with_areas = false
		query.collide_with_bodies = true
		var hit: Dictionary = space_state.intersect_ray(query)
		if hit.is_empty():
			tire_force_history[wheel_index] = Vector3.ZERO
			_step_wheel_rotation(wheel_index, state.step, wheel_drive_torque, 0.0, brake_amount, wheel_config, 0.0)
			wheel_telemetry.append(_make_airborne_telemetry(wheel_config, wheel_index))
			continue

		var contact_position: Vector3 = hit["position"]
		var contact_normal: Vector3 = hit["normal"].normalized()
		var suspension_length: float = mount_world.distance_to(contact_position) - wheel_config.radius
		var minimum_length: float = wheel_config.suspension_rest_length - wheel_config.suspension_travel
		var maximum_length: float = wheel_config.suspension_rest_length + wheel_config.suspension_travel
		suspension_length = clampf(suspension_length, minimum_length, maximum_length)
		var compression: float = maxf(wheel_config.suspension_rest_length - suspension_length, 0.0)
		var spring_force: float = wheel_config.spring_rate * compression

		# The direct-state API expects a world-space offset from the body origin.
		var contact_offset: Vector3 = contact_position - body_transform.origin
		var contact_velocity: Vector3 = state.get_velocity_at_local_position(contact_offset)
		var compression_velocity: float = -contact_velocity.dot(suspension_up)
		var damping_rate: float = wheel_config.compression_damping if compression_velocity >= 0.0 else wheel_config.rebound_damping
		var damper_force: float = damping_rate * compression_velocity
		var total_suspension_force: float = maxf(spring_force + damper_force, 0.0) * damage_state.suspension_health
		state.apply_force(suspension_up * total_suspension_force, contact_offset)

		var surface_data: Dictionary = _get_surface_grip(hit.get("collider"))
		var tire_result: Dictionary = _calculate_tire_force(body_transform, contact_velocity, contact_normal, suspension_up, wheel_config, total_suspension_force, wheel_angular_velocities[wheel_index], surface_data["longitudinal"], surface_data["lateral"])
		var tire_force: Vector3 = tire_result["force"]
		var grip_limit: float = float(tire_result.get("grip_limit", 0.0))
		if tire_config.relaxation_length > 0.0:
			var relaxation_speed: float = maxf(absf(float(tire_result["longitudinal_speed"])), minimum_slip_speed_reference)
			var relaxation_alpha: float = 1.0 - exp(-relaxation_speed * state.step / maxf(tire_config.relaxation_length, 0.01))
			tire_force = tire_force_history[wheel_index].lerp(tire_force, clampf(relaxation_alpha, 0.0, 1.0))
			if tire_force.length() > grip_limit and grip_limit >= 0.0:
				tire_force = tire_force.normalized() * grip_limit
		tire_force_history[wheel_index] = tire_force
		if tire_force.length_squared() > 0.0:
			state.apply_force(tire_force, contact_offset)
		var applied_longitudinal_force: float = tire_force.dot(tire_result["wheel_forward"])
		var applied_lateral_force: float = tire_force.dot(tire_result["wheel_right"])
		var adjusted_drive_torque: float = wheel_drive_torque
		var drive_slip_ratio: float = float(tire_result["longitudinal_slip_ratio"]) * signf(wheel_drive_torque)
		if stability_config.traction_control_enabled and drive_slip_ratio > stability_config.tcs_target_slip:
			var excess_slip: float = clampf((drive_slip_ratio - stability_config.tcs_target_slip) / 0.8, 0.0, 1.0)
			adjusted_drive_torque *= 1.0 - stability_config.tcs_cut_strength * excess_slip
		if stability_config.abs_enabled:
			var braking_slip: float = 1.0 - absf(float(tire_result["wheel_surface_speed"])) / maxf(absf(float(tire_result["longitudinal_speed"])), minimum_slip_speed_reference)
			if absf(float(tire_result["longitudinal_speed"])) > maxf(minimum_slip_speed_reference, 2.0) and braking_slip > stability_config.abs_target_slip:
				var abs_release: float = clampf((braking_slip - stability_config.abs_target_slip) / maxf(1.0 - stability_config.abs_target_slip, 0.01), 0.0, 1.0)
				brake_amount *= 1.0 - stability_config.abs_release_strength * abs_release
		_step_wheel_rotation(wheel_index, state.step, adjusted_drive_torque, applied_longitudinal_force, brake_amount, wheel_config, tire_result["longitudinal_speed"])

		wheel_telemetry.append({
			"wheel_name": wheel_config.name,
			"axle_group": wheel_config.axle_group,
			"toe_degrees": wheel_config.toe_degrees,
			"camber_degrees": wheel_config.camber_degrees,
			"mount_x": wheel_config.mount_position.x,
			"grounded": true,
			"contact_position": contact_position,
			"mount_position_world": mount_world,
			"contact_normal": contact_normal,
			"suspension_length": suspension_length,
			"compression": compression,
			"compression_velocity": compression_velocity,
			"spring_force": spring_force,
			"damper_force": damper_force,
			"total_force": total_suspension_force,
			"wheel_angular_velocity": wheel_angular_velocities[wheel_index],
			"wheel_surface_speed": wheel_angular_velocities[wheel_index] * wheel_config.radius,
			"longitudinal_speed": tire_result["longitudinal_speed"],
			"longitudinal_slip_speed": tire_result["longitudinal_slip_speed"],
			"longitudinal_slip_ratio": tire_result["longitudinal_slip_ratio"],
			"slip_angle_radians": tire_result["slip_angle_radians"],
			"lateral_speed": tire_result["lateral_speed"],
			"longitudinal_tire_force": applied_longitudinal_force,
			"lateral_tire_force": applied_lateral_force,
			"tire_force": tire_force,
			"surface_id": surface_data["surface_id"],
			"surface_longitudinal_grip": surface_data["longitudinal"],
			"surface_lateral_grip": surface_data["lateral"]
		})

	_apply_anti_roll_bars(state, suspension_up)
	suspension_telemetry_updated.emit(wheel_telemetry)
	powertrain_telemetry_updated.emit(powertrain_telemetry)

func _calculate_drive_torque_distribution(total_torque: float) -> Array[float]:
	var result: Array[float] = []
	result.resize(wheel_configs.size())
	for index: int in range(result.size()):
		result[index] = 0.0

	var total_drive_weight: float = 0.0
	for wheel: GVPTWheelConfig in wheel_configs:
		if wheel != null and wheel.radius > 0.0 and wheel.drive_weight > 0.0:
			total_drive_weight += wheel.drive_weight
	if total_drive_weight <= 0.0:
		return result

	var groups: Dictionary = {}
	for index: int in range(wheel_configs.size()):
		var wheel: GVPTWheelConfig = wheel_configs[index]
		if wheel == null or wheel.drive_weight <= 0.0 or wheel.radius <= 0.0:
			continue
		var group_name: StringName = wheel.drive_group
		if not groups.has(group_name):
			groups[group_name] = []
		groups[group_name].append(index)

	for group_key: Variant in groups.keys():
		var indices: Array = groups[group_key]
		var group_weight: float = 0.0
		for index: int in indices:
			group_weight += wheel_configs[index].drive_weight
		var group_torque: float = total_torque * group_weight / total_drive_weight
		var differential: GVPTDifferentialConfig = _get_differential_for_group(StringName(group_key))
		var factors: Array[float] = []
		var factor_total: float = 0.0
		var maximum_speed: float = 0.0
		for index: int in indices:
			maximum_speed = maxf(maximum_speed, absf(wheel_angular_velocities[index]))
		for index: int in indices:
			var factor: float = 1.0
			if torque_vectoring_config != null and torque_vectoring_config.enabled and indices.size() > 1:
				var outside_wheel_factor: float = -signf(steering_input) * signf(wheel_configs[index].mount_position.x)
				if outside_wheel_factor > 0.0:
					factor *= 1.0 + torque_vectoring_config.strength * absf(steering_input) * (torque_vectoring_config.maximum_bias_ratio - 1.0)
			var normalized_speed_difference: float = 0.0
			if maximum_speed > 0.1:
				normalized_speed_difference = (maximum_speed - absf(wheel_angular_velocities[index])) / maximum_speed
			var factor_cap: float = 10.0
			if differential != null and differential.mode != GVPTDifferentialConfig.DifferentialMode.OPEN:
				var strength: float = clampf(differential.locking_strength, 0.0, 1.0)
				if differential.mode == GVPTDifferentialConfig.DifferentialMode.LOCKED_APPROXIMATION:
					strength = maxf(strength, 0.9)
				factor += strength * normalized_speed_difference
				if normalized_speed_difference > 0.001:
					var base_wheel_torque: float = absf(group_torque) * wheel_configs[index].drive_weight / maxf(group_weight, 0.001)
					factor += maxf(differential.preload_torque_nm, 0.0) * strength / maxf(base_wheel_torque, 1.0)
				factor_cap = clampf(differential.maximum_torque_bias_ratio, 1.0, 10.0)
			if torque_vectoring_config != null and torque_vectoring_config.enabled and indices.size() > 1:
				factor_cap = minf(factor_cap, clampf(torque_vectoring_config.maximum_bias_ratio, 1.0, 3.0))
			factor = minf(factor, factor_cap)
			factors.append(factor)
			factor_total += wheel_configs[index].drive_weight * factor
		if factor_total <= 0.0:
			continue
		for offset: int in range(indices.size()):
			var wheel_index: int = indices[offset]
			var wheel: GVPTWheelConfig = wheel_configs[wheel_index]
			result[wheel_index] = group_torque * wheel.drive_weight * factors[offset] / factor_total
	return result

func _get_differential_for_group(group_name: StringName) -> GVPTDifferentialConfig:
	if group_name == &"front":
		return front_differential
	if group_name == &"rear":
		return rear_differential
	return null

func _step_wheel_rotation(wheel_index: int, delta: float, drive_torque: float, tire_longitudinal_force: float, brake_amount: float, wheel_config: GVPTWheelConfig, longitudinal_speed: float) -> void:
	if delta <= 0.0 or wheel_config.rotational_inertia <= 0.0:
		return
	var angular_velocity: float = wheel_angular_velocities[wheel_index]
	var brake_torque: float = wheel_config.max_brake_torque_nm * clampf(brake_amount, 0.0, 1.0)
	var brake_direction: float = signf(angular_velocity)
	if absf(angular_velocity) < 0.5:
		brake_direction = signf(longitudinal_speed)
	if brake_direction == 0.0:
		brake_direction = signf(drive_torque)
	brake_torque *= brake_direction
	var reaction_torque: float = tire_longitudinal_force * wheel_config.radius
	# At near-zero wheel speed, limit brake torque to the torque trying to rotate the wheel.
	# This lets the contact patch brake a rolling vehicle without making a stopped wheel reverse.
	if absf(angular_velocity) < 0.5 and brake_amount > 0.0:
		var available_torque: float = absf(drive_torque - reaction_torque)
		brake_torque = signf(brake_torque) * minf(absf(brake_torque), available_torque)
	var net_torque: float = drive_torque - reaction_torque - brake_torque
	angular_velocity += (net_torque / wheel_config.rotational_inertia) * delta
	wheel_angular_velocities[wheel_index] = clampf(angular_velocity, -2000.0, 2000.0)

func _update_powertrain(delta: float, body_transform: Transform3D, linear_velocity: Vector3) -> float:
	if engine_config == null or transmission_config == null:
		return 0.0
	shift_timer = maxf(shift_timer - delta, 0.0)
	var gear_ratio: float = _get_current_gear_ratio()
	var vehicle_speed: float = linear_velocity.dot(-body_transform.basis.z)
	var coupled_rpm: float = engine_config.idle_rpm
	if absf(gear_ratio) > 0.001:
		var driven_angular_speed_total: float = 0.0
		var driven_count: int = 0
		for wheel_index: int in range(wheel_configs.size()):
			var wheel: GVPTWheelConfig = wheel_configs[wheel_index]
			if wheel != null and wheel.drive_weight > 0.0 and wheel.radius > 0.0:
				driven_angular_speed_total += absf(wheel_angular_velocities[wheel_index])
				driven_count += 1
		if driven_count > 0:
			var average_driven_angular_speed: float = driven_angular_speed_total / float(driven_count)
			coupled_rpm = average_driven_angular_speed * absf(gear_ratio) * transmission_config.final_drive_ratio * 60.0 / TAU
			coupled_rpm = maxf(coupled_rpm, engine_config.idle_rpm)

	var clutch_engagement: float = 1.0 - clutch_pedal_input
	if transmission_config.automatic and transmission_config.torque_converter_enabled:
		clutch_engagement = 1.0
	if shift_timer > 0.0:
		clutch_engagement = 0.0
	var free_rev_target: float = lerpf(engine_config.idle_rpm, engine_config.redline_rpm, throttle_input)
	var rpm_coupling: float = clutch_engagement if absf(gear_ratio) > 0.001 else 0.0
	if transmission_config.automatic and transmission_config.torque_converter_enabled and absf(gear_ratio) > 0.001:
		rpm_coupling = clampf((coupled_rpm - engine_config.idle_rpm) / maxf(transmission_config.converter_stall_speed_rpm, 1.0), 0.0, 1.0)
	var rpm_target: float = lerpf(free_rev_target, coupled_rpm, rpm_coupling)
	engine_rpm = move_toward(engine_rpm, clampf(rpm_target, engine_config.idle_rpm, engine_config.redline_rpm), maxf(engine_config.rpm_response_rate, 0.0) * delta)
	var thermal_load: float = throttle_input * engine_config.heat_rate_c_per_second
	var cooling: float = maxf(engine_temperature_c - engine_config.ambient_temperature_c, 0.0) * engine_config.cooling_rate_per_second * (1.0 + absf(vehicle_speed) * engine_config.speed_cooling_factor)
	engine_temperature_c = maxf(engine_config.ambient_temperature_c, engine_temperature_c + (thermal_load - cooling) * delta)
	var turbo_target: float = throttle_input * clampf(inverse_lerp(engine_config.idle_rpm, engine_config.redline_rpm, engine_rpm), 0.0, 1.0) if engine_config.turbo_enabled else 0.0
	var turbo_rate: float = engine_config.turbo_spool_rate if turbo_target > turbo_spool else engine_config.turbo_unspool_rate
	turbo_spool = move_toward(turbo_spool, turbo_target, maxf(turbo_rate, 0.0) * delta)

	if transmission_config.automatic and shift_timer <= 0.0:
		if current_gear >= 2 and engine_rpm >= transmission_config.upshift_rpm:
			shift_up()
		elif current_gear > 2 and engine_rpm <= transmission_config.downshift_rpm:
			shift_down()

	var normalized_rpm: float = inverse_lerp(engine_config.idle_rpm, engine_config.redline_rpm, engine_rpm)
	var torque_multiplier: float = 0.75
	if engine_config.torque_curve != null:
		torque_multiplier = clampf(engine_config.torque_curve.sample(normalized_rpm), 0.0, 1.0)
	else:
		torque_multiplier = clampf(1.0 - pow((normalized_rpm - 0.55) / 0.8, 2.0) * 0.25, 0.55, 1.0)
	var temperature_factor: float = 1.0
	if engine_temperature_c > engine_config.overheat_start_c:
		temperature_factor = 1.0 - inverse_lerp(engine_config.overheat_start_c, maxf(engine_config.overheat_cutoff_c, engine_config.overheat_start_c + 1.0), engine_temperature_c)
	var forced_induction_multiplier: float = 1.0 + (turbo_spool * engine_config.turbo_max_torque_bonus) + (engine_config.supercharger_torque_bonus if engine_config.supercharger_enabled else 0.0)
	current_engine_torque_nm = engine_config.peak_torque_nm * torque_multiplier * throttle_input * damage_state.engine_health * damage_state.transmission_health * clampf(temperature_factor, 0.0, 1.0) * forced_induction_multiplier
	var wheel_torque: float = 0.0
	if absf(gear_ratio) > 0.001 and shift_timer <= 0.0:
		var clutch_torque: float = minf(current_engine_torque_nm, transmission_config.clutch_capacity_nm) * clutch_engagement
		var converter_multiplier: float = 1.0
		if transmission_config.automatic and transmission_config.torque_converter_enabled:
			var converter_turbine_rpm: float = maxf(coupled_rpm - engine_config.idle_rpm, 0.0)
			var converter_slip_rpm: float = maxf(engine_rpm - converter_turbine_rpm, 0.0)
			var speed_ratio: float = clampf(1.0 - converter_slip_rpm / maxf(transmission_config.converter_stall_speed_rpm, 1.0), 0.0, 1.0)
			converter_multiplier = lerpf(transmission_config.converter_max_torque_multiplication, 1.0, speed_ratio)
		wheel_torque = clutch_torque * converter_multiplier * gear_ratio * transmission_config.final_drive_ratio * transmission_config.drivetrain_efficiency
		if throttle_input <= 0.02 and absf(vehicle_speed) > 0.2:
			var engine_braking_torque: float = engine_config.peak_torque_nm * engine_config.engine_braking * absf(gear_ratio) * transmission_config.final_drive_ratio * transmission_config.drivetrain_efficiency * clutch_engagement
			wheel_torque -= signf(vehicle_speed) * engine_braking_torque

	current_wheel_torque_nm = wheel_torque
	powertrain_telemetry = {
		"engine_rpm": engine_rpm,
		"engine_torque_nm": current_engine_torque_nm,
		"wheel_torque_nm": current_wheel_torque_nm,
		"gear_index": current_gear,
		"gear_ratio": gear_ratio,
		"clutch_engagement": clutch_engagement,
		"shifting": shift_timer > 0.0,
		"vehicle_speed_mps": vehicle_speed,
		"engine_temperature_c": engine_temperature_c,
		"turbo_spool": turbo_spool
	}
	return wheel_torque

func _get_current_gear_ratio() -> float:
	if transmission_config == null or current_gear < 0 or current_gear >= transmission_config.gear_ratios.size():
		return 0.0
	return transmission_config.gear_ratios[current_gear]

func _get_surface_grip(collider: Variant) -> Dictionary:
	var surface_id: StringName = &"default"
	if collider is Object and collider.has_meta(&"gvpt_surface_id"):
		surface_id = StringName(str(collider.get_meta(&"gvpt_surface_id")))
	for profile: GVPTSurfaceProfile in surface_profiles:
		if profile != null and profile.surface_id == surface_id:
			return {
				"surface_id": surface_id,
				"longitudinal": maxf(profile.longitudinal_grip_multiplier, 0.0),
				"lateral": maxf(profile.lateral_grip_multiplier, 0.0)
			}
	return {"surface_id": surface_id, "longitudinal": 1.0, "lateral": 1.0}

func _calculate_tire_force(body_transform: Transform3D, contact_velocity: Vector3, contact_normal: Vector3, suspension_up: Vector3, wheel_config: GVPTWheelConfig, normal_load_estimate: float, wheel_angular_velocity: float, surface_longitudinal_grip: float, surface_lateral_grip: float) -> Dictionary:
	if tire_config == null:
		tire_config = GVPTTireConfig.new()
	if damage_state == null:
		damage_state = GVPTDamageState.new()
	var result := {"force": Vector3.ZERO, "longitudinal_speed": 0.0, "longitudinal_slip_speed": 0.0, "longitudinal_slip_ratio": 0.0, "wheel_surface_speed": 0.0, "slip_angle_radians": 0.0, "lateral_speed": 0.0, "longitudinal_force": 0.0, "lateral_force": 0.0, "grip_limit": 0.0, "wheel_forward": Vector3.ZERO, "wheel_right": Vector3.ZERO}
	if not tire_forces_enabled or normal_load_estimate <= 0.0:
		return result

	var steer_angle: float = deg_to_rad((_effective_steering_input * max_steering_angle_degrees if wheel_config.can_steer else 0.0) + wheel_config.toe_degrees)
	# Positive steering input is defined as steering toward the vehicle's right (+X).
	var wheel_forward: Vector3 = (-body_transform.basis.z).rotated(suspension_up, -steer_angle)
	wheel_forward = (wheel_forward - contact_normal * wheel_forward.dot(contact_normal)).normalized()
	if wheel_forward.length_squared() < 0.0001:
		return result
	var wheel_right: Vector3 = wheel_forward.cross(contact_normal).normalized()
	wheel_right = wheel_right.rotated(wheel_forward, deg_to_rad(wheel_config.camber_degrees))
	wheel_right = (wheel_right - contact_normal * wheel_right.dot(contact_normal)).normalized()
	var longitudinal_speed: float = contact_velocity.dot(wheel_forward)
	var lateral_speed: float = contact_velocity.dot(wheel_right)
	var wheel_surface_speed: float = wheel_angular_velocity * wheel_config.radius
	var longitudinal_slip_speed: float = wheel_surface_speed - longitudinal_speed
	# Normalize slip by the greater of wheel/vehicle speed. The low-speed reference
	# prevents division instability around standstill and keeps launch behavior bounded.
	var slip_reference_speed: float = maxf(maxf(absf(wheel_surface_speed), absf(longitudinal_speed)), maxf(minimum_slip_speed_reference, 0.1))
	var longitudinal_slip_ratio: float = clampf(longitudinal_slip_speed / slip_reference_speed, -3.0, 3.0)

	# The linear slip-ratio response is capped by the combined tire grip limit below.
	var load_grip_multiplier: float = tire_config.get_load_grip_multiplier(normal_load_estimate)
	var normalized_longitudinal_force: float = tire_config.evaluate_longitudinal(longitudinal_slip_ratio)
	var slip_angle: float = atan2(lateral_speed, maxf(absf(longitudinal_speed), minimum_slip_speed_reference))
	var normalized_lateral_force: float = tire_config.evaluate_lateral(slip_angle)
	var longitudinal_force: float = normalized_longitudinal_force * normal_load_estimate * load_grip_multiplier * surface_longitudinal_grip
	var lateral_force: float = normalized_lateral_force * normal_load_estimate * load_grip_multiplier * wheel_config.lateral_grip_multiplier * surface_lateral_grip
	if tire_config.model == GVPTTireConfig.Model.LINEAR:
		longitudinal_force = longitudinal_slip_stiffness * surface_longitudinal_grip * longitudinal_slip_ratio
		lateral_force = -lateral_stiffness * lateral_speed * wheel_config.lateral_grip_multiplier * surface_lateral_grip
	lateral_force -= sin(deg_to_rad(wheel_config.camber_degrees)) * normal_load_estimate * tire_config.camber_thrust_coefficient
	var normal_alignment: float = maxf(contact_normal.dot(suspension_up), 0.0)
	var grip_limit: float = normal_load_estimate * normal_alignment * wheel_config.grip_multiplier * damage_state.tires_health * load_grip_multiplier * minf(surface_longitudinal_grip, surface_lateral_grip)
	var combined_force := Vector2(longitudinal_force, lateral_force)
	if combined_force.length() > grip_limit and combined_force.length() > 0.0:
		combined_force = combined_force.normalized() * grip_limit
	longitudinal_force = combined_force.x
	lateral_force = combined_force.y
	var total_tire_force: Vector3 = wheel_forward * longitudinal_force + wheel_right * lateral_force
	result["force"] = total_tire_force
	result["wheel_forward"] = wheel_forward
	result["wheel_right"] = wheel_right
	result["longitudinal_speed"] = longitudinal_speed
	result["longitudinal_slip_speed"] = longitudinal_slip_speed
	result["longitudinal_slip_ratio"] = longitudinal_slip_ratio
	result["slip_angle_radians"] = slip_angle
	result["wheel_surface_speed"] = wheel_surface_speed
	result["lateral_speed"] = lateral_speed
	result["longitudinal_force"] = longitudinal_force
	result["lateral_force"] = lateral_force
	result["grip_limit"] = grip_limit
	return result

func _apply_anti_roll_bars(state: PhysicsDirectBodyState3D, suspension_up: Vector3) -> void:
	for axle: GVPTAxleConfig in [front_axle, rear_axle]:
		if axle == null or axle.anti_roll_stiffness <= 0.0:
			continue
		for left_index: int in range(wheel_telemetry.size()):
			var left_data: Dictionary = wheel_telemetry[left_index]
			if not bool(left_data.get("grounded", false)) or StringName(left_data.get("axle_group", &"")) != axle.axle_group:
				continue
			if float(left_data.get("mount_x", 0.0)) >= 0.0:
				continue
			for right_index: int in range(wheel_telemetry.size()):
				var right_data: Dictionary = wheel_telemetry[right_index]
				if not bool(right_data.get("grounded", false)) or StringName(right_data.get("axle_group", &"")) != axle.axle_group:
					continue
				if float(right_data.get("mount_x", 0.0)) <= 0.0:
					continue
				var compression_difference: float = float(left_data.get("compression", 0.0)) - float(right_data.get("compression", 0.0))
				var bar_force: float = compression_difference * axle.anti_roll_stiffness
				var left_position: Vector3 = left_data["contact_position"]
				var right_position: Vector3 = right_data["contact_position"]
				state.apply_force(-suspension_up * bar_force, left_position - state.transform.origin)
				state.apply_force(suspension_up * bar_force, right_position - state.transform.origin)
				break

func apply_component_damage(component: GVPTDamageState.Component, amount: float) -> float:
	if damage_state == null:
		damage_state = GVPTDamageState.new()
	var remaining_health: float = damage_state.apply_damage(component, amount)
	component_damaged.emit(component, remaining_health)
	return remaining_health

func _configure_collision_damage_monitor() -> void:
	if collision_damage_enabled:
		max_contacts_reported = maxi(max_contacts_reported, 4)
		if not body_entered.is_connected(_on_collision_body_entered):
			body_entered.connect(_on_collision_body_entered)
	elif body_entered.is_connected(_on_collision_body_entered):
		body_entered.disconnect(_on_collision_body_entered)
	contact_monitor = collision_damage_enabled

func _on_collision_body_entered(body: Node) -> void:
	if not collision_damage_enabled or _collision_damage_cooldown_timer > 0.0:
		return
	var relative_velocity: Vector3 = linear_velocity
	if body is RigidBody3D:
		relative_velocity -= (body as RigidBody3D).linear_velocity
	var impact_speed: float = relative_velocity.length()
	if impact_speed < collision_damage_threshold_mps:
		return
	var damage_amount: float = clampf((impact_speed - collision_damage_threshold_mps) * collision_damage_per_mps, 0.0, 1.0)
	apply_component_damage(GVPTDamageState.Component.BODY, damage_amount)
	if impact_speed >= collision_damage_threshold_mps * 2.0:
		apply_component_damage(GVPTDamageState.Component.ENGINE, damage_amount * 0.2)
	_collision_damage_cooldown_timer = collision_damage_cooldown

func repair_component(component: GVPTDamageState.Component, amount: float) -> float:
	if damage_state == null:
		damage_state = GVPTDamageState.new()
	var repair_amount: float = maxf(amount, 0.0)
	match component:
		GVPTDamageState.Component.ENGINE: damage_state.engine_health = clampf(damage_state.engine_health + repair_amount, 0.0, 1.0)
		GVPTDamageState.Component.TRANSMISSION: damage_state.transmission_health = clampf(damage_state.transmission_health + repair_amount, 0.0, 1.0)
		GVPTDamageState.Component.SUSPENSION: damage_state.suspension_health = clampf(damage_state.suspension_health + repair_amount, 0.0, 1.0)
		GVPTDamageState.Component.STEERING: damage_state.steering_health = clampf(damage_state.steering_health + repair_amount, 0.0, 1.0)
		GVPTDamageState.Component.BRAKES: damage_state.brakes_health = clampf(damage_state.brakes_health + repair_amount, 0.0, 1.0)
		GVPTDamageState.Component.TIRES: damage_state.tires_health = clampf(damage_state.tires_health + repair_amount, 0.0, 1.0)
		GVPTDamageState.Component.BODY: damage_state.body_health = clampf(damage_state.body_health + repair_amount, 0.0, 1.0)
	return damage_state.get_component_health(component)

func _make_airborne_telemetry(wheel_config: GVPTWheelConfig, wheel_index: int) -> Dictionary:
	return {
		"wheel_name": wheel_config.name,
		"axle_group": wheel_config.axle_group,
		"mount_x": wheel_config.mount_position.x,
		"grounded": false,
		"compression": 0.0,
		"spring_force": 0.0,
		"damper_force": 0.0,
		"total_force": 0.0,
		"wheel_angular_velocity": wheel_angular_velocities[wheel_index],
		"wheel_surface_speed": wheel_angular_velocities[wheel_index] * wheel_config.radius,
		"longitudinal_speed": 0.0,
		"longitudinal_slip_speed": 0.0,
		"longitudinal_slip_ratio": 0.0,
		"lateral_speed": 0.0,
		"longitudinal_tire_force": 0.0,
		"lateral_tire_force": 0.0,
		"tire_force": Vector3.ZERO
	}
