class_name GVPTAerodynamicsConfig
extends Resource
## Simplified aerodynamic drag and downforce configuration.

@export var enabled: bool = false
@export_range(0.0, 5.0, 0.01) var drag_coefficient: float = 0.32
@export_range(0.1, 10.0, 0.1) var frontal_area_square_metres: float = 2.2
@export_range(0.1, 2.0, 0.01) var air_density_kg_m3: float = 1.225
@export_range(0.0, 5.0, 0.01) var downforce_coefficient: float = 0.0
@export_range(0.1, 10.0, 0.1) var reference_area_square_metres: float = 1.8
@export var apply_downforce_at_center_of_mass: bool = true
## Local-space offset from the chassis origin where aerodynamic downforce acts.
@export var downforce_position_offset_local: Vector3 = Vector3(0.0, 0.0, -0.5)
