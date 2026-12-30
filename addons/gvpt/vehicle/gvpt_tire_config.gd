class_name GVPTTireConfig
extends Resource
## Tunable tire force model. Pacejka mode is a simplified steady-state Magic Formula approximation.

enum Model {
	LINEAR,
	PACEJKA_APPROXIMATION
}

@export var model: Model = Model.PACEJKA_APPROXIMATION
## Longitudinal Magic Formula shape factors.
@export_range(0.1, 30.0, 0.1) var longitudinal_b: float = 10.0
@export_range(0.1, 3.0, 0.01) var longitudinal_c: float = 1.65
@export_range(0.1, 3.0, 0.01) var longitudinal_d: float = 1.0
@export_range(-2.0, 2.0, 0.01) var longitudinal_e: float = 0.97
## Lateral Magic Formula shape factors.
@export_range(0.1, 30.0, 0.1) var lateral_b: float = 7.0
@export_range(0.1, 3.0, 0.01) var lateral_c: float = 1.3
@export_range(0.1, 3.0, 0.01) var lateral_d: float = 1.0
@export_range(-2.0, 2.0, 0.01) var lateral_e: float = -1.6
## Fractional grip loss as vertical load rises above the reference load.
@export_range(0.0, 1.0, 0.01) var load_sensitivity: float = 0.12
@export_range(100.0, 10000.0, 100.0) var reference_load_newtons: float = 4000.0
## Effective relaxation length in metres. Zero disables force smoothing.
@export_range(0.0, 5.0, 0.05) var relaxation_length: float = 0.35
@export_range(0.0, 2.0, 0.01) var camber_thrust_coefficient: float = 0.08

func evaluate_longitudinal(slip_ratio: float) -> float:
	if model == Model.LINEAR:
		return clampf(slip_ratio * longitudinal_b, -1.0, 1.0)
	return _magic_formula(slip_ratio, longitudinal_b, longitudinal_c, longitudinal_d, longitudinal_e)

func evaluate_lateral(slip_angle_radians: float) -> float:
	if model == Model.LINEAR:
		return clampf(-slip_angle_radians * lateral_b, -1.0, 1.0)
	return -_magic_formula(slip_angle_radians, lateral_b, lateral_c, lateral_d, lateral_e)

func get_load_grip_multiplier(normal_load_newtons: float) -> float:
	var load_ratio: float = maxf(normal_load_newtons, 0.0) / maxf(reference_load_newtons, 1.0)
	return 1.0 / (1.0 + load_sensitivity * maxf(load_ratio - 1.0, 0.0))

func _magic_formula(x: float, b: float, c: float, d: float, e: float) -> float:
	var bx: float = b * x
	return d * sin(c * atan(bx - e * (bx - atan(bx))))
