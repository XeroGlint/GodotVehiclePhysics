class_name GVPTWheelConfig
extends Resource
## Configuration for one raycast-driven wheel.

@export var name: StringName = &"Wheel"
@export var mount_position: Vector3 = Vector3.ZERO
@export_range(0.05, 2.0, 0.01) var radius: float = 0.35
@export_range(0.05, 2.0, 0.01) var suspension_rest_length: float = 0.45
@export_range(0.0, 1.0, 0.01) var suspension_travel: float = 0.2
@export_range(0.0, 100000.0, 100.0) var spring_rate: float = 30000.0
@export_range(0.0, 10000.0, 10.0) var compression_damping: float = 3500.0
@export_range(0.0, 10000.0, 10.0) var rebound_damping: float = 4500.0
@export var can_steer: bool = false
@export_range(0.0, 1.0, 0.01) var drive_weight: float = 0.0
@export_range(0.0, 1.0, 0.01) var brake_weight: float = 1.0
@export_range(0.0, 5.0, 0.01) var grip_multiplier: float = 1.0
