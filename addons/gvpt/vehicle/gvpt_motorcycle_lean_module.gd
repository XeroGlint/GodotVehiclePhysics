class_name GVPTMotorcycleLeanModule
extends GVPTVehicleModule
## Applies a spring-damper roll torque to help a two-wheel vehicle lean into turns.

@export var settings: GVPTMotorcycleLeanConfig

func physics_step(vehicle: RigidBody3D, state: PhysicsDirectBodyState3D) -> void:
	if not enabled or settings == null or not settings.enabled:
		return
	var forward: Vector3 = -state.transform.basis.z.normalized()
	var speed: float = absf(state.linear_velocity.dot(forward))
	var speed_factor: float = clampf(speed / maxf(settings.full_lean_speed_mps, 0.1), 0.0, 1.0)
	var steering: float = float(vehicle.get("steering_input"))
	var target_lean: float = -deg_to_rad(settings.maximum_lean_degrees) * speed_factor * steering
	var right_axis: Vector3 = state.transform.basis.x.normalized()
	var up_axis: Vector3 = state.transform.basis.y.normalized()
	var current_lean: float = atan2(right_axis.dot(Vector3.UP), up_axis.dot(Vector3.UP))
	var roll_axis: Vector3 = -forward
	var roll_rate: float = state.angular_velocity.dot(roll_axis)
	var lean_error: float = target_lean - current_lean
	var torque: float = lean_error * settings.lean_stiffness - roll_rate * settings.lean_damping
	state.apply_torque(roll_axis * torque)
