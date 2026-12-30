class_name GVPTDifferentialConfig
extends Resource
## Simplified axle differential. Limited-slip bias is an approximation, not a clutch-pack simulation.

enum DifferentialMode {
	OPEN,
	LIMITED_SLIP,
	LOCKED_APPROXIMATION
}

@export var mode: DifferentialMode = DifferentialMode.OPEN
## 0 = open-like behavior; 1 = strongest speed-based torque bias.
@export_range(0.0, 1.0, 0.01) var locking_strength: float = 0.35
## Approximate maximum torque ratio between the slower and faster axle wheels.
@export_range(1.0, 10.0, 0.05) var maximum_torque_bias_ratio: float = 2.5
## Preload torque that biases output toward the slower wheel when wheel speeds differ.
@export_range(0.0, 1000.0, 5.0) var preload_torque_nm: float = 40.0
