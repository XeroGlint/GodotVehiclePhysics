class_name GVPTAerodynamicsModule
extends GVPTVehicleModule
## Applies quadratic aerodynamic drag and optional downforce.

@export var settings: GVPTAerodynamicsConfig

func physics_step(vehicle: RigidBody3D, state: PhysicsDirectBodyState3D) -> void:
	if not enabled or settings == null or not settings.enabled:
		return
	var velocity: Vector3 = state.linear_velocity
	var speed_squared: float = velocity.length_squared()
	if speed_squared < 0.01:
		return
	var density: float = maxf(settings.air_density_kg_m3, 0.0)
	var area: float = maxf(settings.frontal_area_square_metres, 0.0)
	var drag_magnitude: float = 0.5 * density * settings.drag_coefficient * area * speed_squared
	state.apply_central_force(-velocity.normalized() * drag_magnitude)
	if settings.downforce_coefficient > 0.0:
		var reference_area: float = maxf(settings.reference_area_square_metres, 0.0)
		var downforce: float = 0.5 * density * settings.downforce_coefficient * reference_area * speed_squared
		var down_direction: Vector3 = -state.transform.basis.y.normalized()
		if settings.apply_downforce_at_center_of_mass:
			state.apply_central_force(down_direction * downforce)
		else:
			state.apply_force(down_direction * downforce, state.transform.basis * settings.downforce_position_offset_local)
