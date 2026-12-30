class_name GVPTVehiclePreset
extends Resource
## Reusable vehicle configuration that can be applied to a GVPTVehicle before it enters the scene tree.

@export var preset_name: String = "Custom vehicle"
@export_multiline var description: String = ""
@export_range(100.0, 20000.0, 10.0) var mass_kg: float = 1200.0
@export var wheel_configs: Array[GVPTWheelConfig] = []
@export var engine_config: GVPTEngineConfig
@export var transmission_config: GVPTTransmissionConfig
@export var tire_config: GVPTTireConfig
@export var front_differential: GVPTDifferentialConfig
@export var rear_differential: GVPTDifferentialConfig
@export var front_axle: GVPTAxleConfig
@export var rear_axle: GVPTAxleConfig
@export var stability_config: GVPTStabilityConfig
@export var aerodynamics_config: GVPTAerodynamicsConfig

func apply_to(vehicle: GVPTVehicle) -> void:
	if vehicle == null:
		push_error("GVPTVehiclePreset: cannot apply a preset to a null vehicle.")
		return
	vehicle.mass = maxf(mass_kg, 1.0)
	vehicle.wheel_configs.clear()
	for wheel: GVPTWheelConfig in wheel_configs:
		if wheel != null:
			vehicle.wheel_configs.append(wheel.duplicate(true) as GVPTWheelConfig)
	vehicle.engine_config = engine_config.duplicate(true) as GVPTEngineConfig if engine_config != null else GVPTEngineConfig.new()
	vehicle.transmission_config = transmission_config.duplicate(true) as GVPTTransmissionConfig if transmission_config != null else GVPTTransmissionConfig.new()
	vehicle.tire_config = tire_config.duplicate(true) as GVPTTireConfig if tire_config != null else GVPTTireConfig.new()
	vehicle.front_differential = front_differential.duplicate(true) as GVPTDifferentialConfig if front_differential != null else null
	vehicle.rear_differential = rear_differential.duplicate(true) as GVPTDifferentialConfig if rear_differential != null else null
	vehicle.front_axle = front_axle.duplicate(true) as GVPTAxleConfig if front_axle != null else GVPTAxleConfig.new()
	vehicle.rear_axle = rear_axle.duplicate(true) as GVPTAxleConfig if rear_axle != null else GVPTAxleConfig.new()
	vehicle.stability_config = stability_config.duplicate(true) as GVPTStabilityConfig if stability_config != null else GVPTStabilityConfig.new()
	vehicle.vehicle_modules.clear()
	if aerodynamics_config != null:
		var aero_module := GVPTAerodynamicsModule.new()
		aero_module.settings = aerodynamics_config.duplicate(true) as GVPTAerodynamicsConfig
		vehicle.vehicle_modules.append(aero_module)

func build_four_wheel_layout(front_drive_weight: float, rear_drive_weight: float, spring_rate: float = 30000.0, wheel_radius: float = 0.34, wheelbase: float = 2.6, track_width: float = 1.6) -> Array[GVPTWheelConfig]:
	var result: Array[GVPTWheelConfig] = []
	var positions: Array[Vector3] = [
		Vector3(-track_width * 0.5, -0.15, -wheelbase * 0.5),
		Vector3(track_width * 0.5, -0.15, -wheelbase * 0.5),
		Vector3(-track_width * 0.5, -0.15, wheelbase * 0.5),
		Vector3(track_width * 0.5, -0.15, wheelbase * 0.5)
	]
	for index: int in range(4):
		var wheel := GVPTWheelConfig.new()
		wheel.name = StringName("Wheel_%d" % (index + 1))
		wheel.mount_position = positions[index]
		wheel.radius = wheel_radius
		wheel.suspension_rest_length = 0.45
		wheel.suspension_travel = 0.2
		wheel.spring_rate = spring_rate
		wheel.compression_damping = spring_rate * 0.11
		wheel.rebound_damping = spring_rate * 0.14
		wheel.can_steer = index < 2
		wheel.drive_group = &"front" if index < 2 else &"rear"
		wheel.axle_group = wheel.drive_group
		wheel.drive_weight = front_drive_weight if index < 2 else rear_drive_weight
		wheel.rotational_inertia = 1.2
		result.append(wheel)
	return result
