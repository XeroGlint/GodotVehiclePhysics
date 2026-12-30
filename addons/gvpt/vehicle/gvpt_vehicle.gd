class_name GVPTVehicle
extends RigidBody3D
## Main vehicle body. Simulation systems will be added in staged milestones.

@export var wheel_configs: Array[GVPTWheelConfig] = []
@export var engine_config: GVPTEngineConfig
@export var transmission_config: GVPTTransmissionConfig

@export_group("Controls")
@export_range(-1.0, 1.0, 0.01) var steering_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var throttle_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var brake_input: float = 0.0
@export_range(0.0, 1.0, 0.01) var handbrake_input: float = 0.0

func _ready() -> void:
	# Vehicle simulation is intentionally not enabled until its force model
	# is implemented and validated in the demo project.
	pass
