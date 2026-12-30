class_name GVPTDamageState
extends Resource
## Lightweight component health model. Visual deformation and detachment are game-side responsibilities.

enum Component {
	ENGINE,
	TRANSMISSION,
	SUSPENSION,
	STEERING,
	BRAKES,
	TIRES,
	BODY
}

@export_range(0.0, 1.0, 0.01) var engine_health: float = 1.0
@export_range(0.0, 1.0, 0.01) var transmission_health: float = 1.0
@export_range(0.0, 1.0, 0.01) var suspension_health: float = 1.0
@export_range(0.0, 1.0, 0.01) var steering_health: float = 1.0
@export_range(0.0, 1.0, 0.01) var brakes_health: float = 1.0
@export_range(0.0, 1.0, 0.01) var tires_health: float = 1.0
@export_range(0.0, 1.0, 0.01) var body_health: float = 1.0

func apply_damage(component: Component, amount: float) -> float:
	var damage: float = maxf(amount, 0.0)
	match component:
		Component.ENGINE: engine_health = clampf(engine_health - damage, 0.0, 1.0)
		Component.TRANSMISSION: transmission_health = clampf(transmission_health - damage, 0.0, 1.0)
		Component.SUSPENSION: suspension_health = clampf(suspension_health - damage, 0.0, 1.0)
		Component.STEERING: steering_health = clampf(steering_health - damage, 0.0, 1.0)
		Component.BRAKES: brakes_health = clampf(brakes_health - damage, 0.0, 1.0)
		Component.TIRES: tires_health = clampf(tires_health - damage, 0.0, 1.0)
		Component.BODY: body_health = clampf(body_health - damage, 0.0, 1.0)
	return get_component_health(component)

func get_component_health(component: Component) -> float:
	match component:
		Component.ENGINE: return engine_health
		Component.TRANSMISSION: return transmission_health
		Component.SUSPENSION: return suspension_health
		Component.STEERING: return steering_health
		Component.BRAKES: return brakes_health
		Component.TIRES: return tires_health
		Component.BODY: return body_health
	return 1.0
