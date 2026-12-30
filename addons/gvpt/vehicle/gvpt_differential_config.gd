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
