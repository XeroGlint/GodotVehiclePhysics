class_name GVPTAxleConfig
extends Resource
## Axle-level suspension coupling. Wheel configs must share the matching axle_group.

@export var axle_group: StringName = &"front"
@export_range(0.0, 100000.0, 100.0) var anti_roll_stiffness: float = 0.0
