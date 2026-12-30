class_name GVPTDamageVisualBinding
extends Resource
## Maps one component's health to a visual node's deformation and optional detachment.

@export var component: GVPTDamageState.Component = GVPTDamageState.Component.BODY
## NodePath is resolved from the GVPTVehicle passed to the visual controller.
@export var target_path: NodePath
@export var deformation_scale: Vector3 = Vector3(0.08, 0.03, 0.08)
@export var deformation_rotation_degrees: Vector3 = Vector3.ZERO
@export var detach_on_destroy: bool = false
@export_range(0.0, 1.0, 0.01) var detach_health_threshold: float = 0.05
## World-space impulse applied if the target is a RigidBody3D.
@export var detach_impulse: Vector3 = Vector3(0.0, 1.0, -2.0)
