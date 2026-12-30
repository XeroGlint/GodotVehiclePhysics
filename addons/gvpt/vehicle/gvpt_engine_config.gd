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
