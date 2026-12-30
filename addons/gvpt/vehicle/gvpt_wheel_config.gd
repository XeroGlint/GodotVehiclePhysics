class_name GVPTWheelConfig
extends Resource
## Tunable physical and layout properties for one raycast suspension wheel.

@export var name: StringName = &"Wheel"
## Wheel mount position in the vehicle body's local coordinate system.
@export var mount_position: Vector3 = Vector3.ZERO

@export_group("Wheel")
@export_range(0.05, 2.0, 0.01) var radius: float = 0.35
## Effective rotational inertia of the wheel and tire assembly (kg·m²).
@export_range(0.05, 20.0, 0.05) var rotational_inertia: float = 1.2

@export_group("Suspension")
@export_range(0.05, 2.0, 0.01) var suspension_rest_length: float = 0.45
## Maximum additional compression from the rest length.
@export_range(0.0, 1.0, 0.01) var suspension_travel: float = 0.2
## Spring stiffness in newtons per metre (N/m).
@export_range(0.0, 100000.0, 100.0) var spring_rate: float = 30000.0
## Damping coefficients in newton-seconds per metre (N·s/m).
@export_range(0.0, 10000.0, 10.0) var compression_damping: float = 3500.0
@export_range(0.0, 10000.0, 10.0) var rebound_damping: float = 4500.0

@export_group("Tire and drivetrain")
@export var can_steer: bool = false
@export_range(-10.0, 10.0, 0.1) var toe_degrees: float = 0.0
@export_range(-10.0, 10.0, 0.1) var camber_degrees: float = 0.0
## Wheels sharing a drive_group use the same differential (typically front or rear).
@export var drive_group: StringName = &"rear"
@export var axle_group: StringName = &"rear"
@export_range(0.0, 1.0, 0.01) var drive_weight: float = 0.0
@export_range(0.0, 1.0, 0.01) var brake_weight: float = 1.0
## Maximum brake torque applied at this wheel (N·m).
@export_range(0.0, 10000.0, 25.0) var max_brake_torque_nm: float = 1800.0
@export_range(0.0, 5.0, 0.01) var grip_multiplier: float = 1.0
@export_range(0.0, 5.0, 0.01) var lateral_grip_multiplier: float = 1.0
