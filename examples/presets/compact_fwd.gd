class_name GVPTCompactFwdPreset
extends GVPTVehiclePreset
## Economical compact FWD setup for testing traction and understeer.

func _init() -> void:
	preset_name = "Compact FWD"
	description = "Light front-wheel-drive road car with open front differential and conservative tire grip."
	mass_kg = 1280.0
	wheel_configs = build_four_wheel_layout(1.0, 0.0, 28000.0, 0.32, 2.55, 1.55)
	engine_config = GVPTEngineConfig.new()
	engine_config.idle_rpm = 850.0
	engine_config.redline_rpm = 6200.0
	engine_config.peak_torque_nm = 230.0
	transmission_config = GVPTTransmissionConfig.new()
	transmission_config.gear_ratios = [-3.1, 0.0, 3.4, 1.9, 1.28, 0.95, 0.76]
	transmission_config.final_drive_ratio = 4.1
	tire_config = GVPTTireConfig.new()
	tire_config.model = GVPTTireConfig.Model.PACEJKA_APPROXIMATION
	tire_config.longitudinal_b = 9.0
	tire_config.lateral_b = 6.5
	tire_config.load_sensitivity = 0.14
	front_differential = GVPTDifferentialConfig.new()
	front_differential.mode = GVPTDifferentialConfig.DifferentialMode.OPEN
	front_axle = GVPTAxleConfig.new()
	front_axle.axle_group = &"front"
	front_axle.anti_roll_stiffness = 3200.0
	rear_axle = GVPTAxleConfig.new()
	rear_axle.axle_group = &"rear"
	rear_axle.anti_roll_stiffness = 1800.0
	stability_config = GVPTStabilityConfig.new()
	stability_config.abs_enabled = true
	stability_config.traction_control_enabled = true
	aerodynamics_config = GVPTAerodynamicsConfig.new()
	aerodynamics_config.enabled = true
	aerodynamics_config.drag_coefficient = 0.31
	aerodynamics_config.frontal_area_square_metres = 2.0
