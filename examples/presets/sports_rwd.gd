class_name GVPTSportsRwdPreset
extends GVPTVehiclePreset
## Balanced rear-wheel-drive sports car setup for the main GVPT demo.

func _init() -> void:
	preset_name = "Sports RWD"
	description = "Rear-wheel-drive sports car with a mild limited-slip differential, performance tires, and road-car aerodynamics."
	mass_kg = 1450.0
	wheel_configs = build_four_wheel_layout(0.0, 1.0, 33000.0, 0.35, 2.6, 1.7)
	engine_config = GVPTEngineConfig.new()
	engine_config.idle_rpm = 850.0
	engine_config.redline_rpm = 6800.0
	engine_config.peak_torque_nm = 420.0
	transmission_config = GVPTTransmissionConfig.new()
	transmission_config.gear_ratios = [-3.2, 0.0, 3.1, 2.1, 1.45, 1.0, 0.82]
	transmission_config.final_drive_ratio = 3.7
	transmission_config.clutch_capacity_nm = 900.0
	tire_config = GVPTTireConfig.new()
	tire_config.model = GVPTTireConfig.Model.PACEJKA_APPROXIMATION
	tire_config.longitudinal_b = 10.0
	tire_config.lateral_b = 7.0
	tire_config.load_sensitivity = 0.12
	tire_config.relaxation_length = 0.35
	rear_differential = GVPTDifferentialConfig.new()
	rear_differential.mode = GVPTDifferentialConfig.DifferentialMode.LIMITED_SLIP
	rear_differential.locking_strength = 0.35
	front_axle = GVPTAxleConfig.new()
	front_axle.axle_group = &"front"
	front_axle.anti_roll_stiffness = 4500.0
	rear_axle = GVPTAxleConfig.new()
	rear_axle.axle_group = &"rear"
	rear_axle.anti_roll_stiffness = 3500.0
	stability_config = GVPTStabilityConfig.new()
	stability_config.abs_enabled = true
	stability_config.traction_control_enabled = true
	stability_config.stability_control_enabled = true
	aerodynamics_config = GVPTAerodynamicsConfig.new()
	aerodynamics_config.enabled = true
	aerodynamics_config.drag_coefficient = 0.32
	aerodynamics_config.frontal_area_square_metres = 2.2
	aerodynamics_config.downforce_coefficient = 0.18
