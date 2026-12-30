class_name GVPTEngineConfig
extends Resource
## Data resource for engine operating limits and torque characteristics.
@export_range(100.0, 3000.0, 50.0) var idle_rpm: float = 850.0
@export_range(1000.0, 12000.0, 100.0) var redline_rpm: float = 6500.0
@export_range(10.0, 2000.0, 10.0) var peak_torque_nm: float = 420.0
@export_range(0.0, 1.0, 0.01) var engine_braking: float = 0.15
@export_range(100.0, 30000.0, 100.0) var rpm_response_rate: float = 6500.0
## X = normalized RPM (0..1), Y = torque multiplier (0..1).
## A null curve uses a broad default torque plateau.
@export var torque_curve: Curve

@export_group("Thermal model")
@export_range(20.0, 150.0, 1.0) var ambient_temperature_c: float = 25.0
@export_range(60.0, 180.0, 1.0) var overheat_start_c: float = 110.0
@export_range(80.0, 250.0, 1.0) var overheat_cutoff_c: float = 140.0
@export_range(0.0, 30.0, 0.1) var heat_rate_c_per_second: float = 1.2
@export_range(0.0, 0.2, 0.001) var cooling_rate_per_second: float = 0.01
@export_range(0.0, 0.02, 0.0001) var speed_cooling_factor: float = 0.002

@export_group("Forced induction")
@export var turbo_enabled: bool = false
@export_range(0.0, 2.0, 0.01) var turbo_max_torque_bonus: float = 0.5
@export_range(0.1, 20.0, 0.1) var turbo_spool_rate: float = 3.0
@export_range(0.1, 20.0, 0.1) var turbo_unspool_rate: float = 1.5
@export var supercharger_enabled: bool = false
@export_range(0.0, 2.0, 0.01) var supercharger_torque_bonus: float = 0.25
