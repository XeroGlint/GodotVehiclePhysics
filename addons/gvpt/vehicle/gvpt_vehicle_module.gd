class_name GVPTVehicleModule
extends Resource
## Base resource for optional vehicle subsystems.
## Override physics_step in a derived module to apply forces or update state.

@export var enabled: bool = true

func physics_step(_vehicle: RigidBody3D, _state: PhysicsDirectBodyState3D) -> void:
	pass
