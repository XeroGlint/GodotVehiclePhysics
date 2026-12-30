class_name GVPTTorqueVectoringConfig
extends Resource
## Simplified steering-aware torque bias for driven wheels on an axle.

@export var enabled: bool = false
@export_range(0.0, 1.0, 0.01) var strength: float = 0.25
@export_range(1.0, 3.0, 0.05) var maximum_bias_ratio: float = 1.5
