class_name GVPTSurfaceProfile
extends Resource
## Grip multipliers for colliders tagged with a matching gvpt_surface_id metadata value.

@export var surface_id: StringName = &"default"
## Scales longitudinal slip-force response and the combined tire grip limit.
@export_range(0.0, 3.0, 0.01) var longitudinal_grip_multiplier: float = 1.0
## Scales lateral tire-force response and the combined tire grip limit.
@export_range(0.0, 3.0, 0.01) var lateral_grip_multiplier: float = 1.0
