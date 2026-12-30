class_name GVPTMotorcycleLeanConfig
extends Resource
## Game-oriented lean assistance for a two-wheel GVPT vehicle setup.

@export var enabled: bool = true
@export_range(5.0, 65.0, 1.0) var maximum_lean_degrees: float = 42.0
@export_range(1.0, 30.0, 0.5) var full_lean_speed_mps: float = 12.0
@export_range(0.0, 20000.0, 100.0) var lean_stiffness: float = 4500.0
@export_range(0.0, 5000.0, 25.0) var lean_damping: float = 850.0
