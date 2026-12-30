class_name GVPTRallyAwdPreset
extends GVPTVehiclePreset
## All-wheel-drive gravel/rally setup with softer suspension and increased ride height.

func _init() -> void:
	preset_name = "Rally AWD"
	description = "All-wheel-drive rally car with longer suspension travel, softer springs, all-terrain tire tuning, and front/rear limited-slip approximations."
	mass_kg = 1380.0
	wheel_configs = build_four_wheel_layout(1.0, 1.0, 24000.0, 0.37, 2.62, 1.68)
	for wheel: GVPTWheelConfig in wheel_configs:
		wheel.suspension_rest_length = 0.55
		wheel.suspension_travel = 0.32
		wheel.max_brake_torque_nm = 2100.0
	engine_config = GVPTEngineConfig.new()
	engine_config.idle_rpm = 900.0
	engine_config.redline_rpm = 7200.0
	engine_config.peak_torque_nm = 380.0
	engine_config.turbo_enabled = true
	engine_config.turbo_max_torque_bonus = 0.25
	transmission_config = GVPTTransmissionConfig.new()
	transmission_config.gear_ratios = [-3.4, 0.0, 3.0, 2.05, 1.48, 1.15, 0.92]
	transmission_config.final_drive_ratio = 4.3
	tire_config = GVPTTireConfig.new()
	tire_config.model = GVPTTireConfig.Model.PACEJKA_APPROXIMATION
	tire_config.longitudinal_b = 8.5
	tire_config.lateral_b = 6.0
	tire_config.load_sensitivity = 0.1
	tire_config.relaxation_length = 0.25
	front_differential = GVPTDifferentialConfig.new()
	front_differential.mode = GVPTDifferentialConfig.DifferentialMode.LIMITED_SLIP
	front_differential.locking_strength = 0.3
	rear_differential = GVPTDifferentialConfig.new()
	rear_differential.mode = GVPTDifferentialConfig.DifferentialMode.LIMITED_SLIP
	rear_differential.locking_strength = 0.45
	front_axle = GVPTAxleConfig.new()
	front_axle.axle_group = &"front"
	front_axle.anti_roll_stiffness = 1800.0
	rear_axle = GVPTAxleConfig.new()
	rear_axle.axle_group = &"rear"
	rear_axle.anti_roll_stiffness = 1400.0
	stability_config = GVPTStabilityConfig.new()
	stability_config.abs_enabled = true
	stability_config.traction_control_enabled = true
	stability_config.stability_control_enabled = true
	aerodynamics_config = GVPTAerodynamicsConfig.new()
	aerodynamics_config.enabled = true
	aerodynamics_config.drag_coefficient = 0.38
	aerodynamics_config.frontal_area_square_metres = 2.1
