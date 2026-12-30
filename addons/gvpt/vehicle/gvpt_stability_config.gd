class_name GVPTStabilityConfig
extends Resource
## Optional driver-assistance settings. These are arcade-friendly control approximations.

@export var abs_enabled: bool = false
@export_range(0.0, 1.0, 0.01) var abs_target_slip: float = 0.18
@export_range(0.0, 1.0, 0.01) var abs_release_strength: float = 0.75

@export var traction_control_enabled: bool = false
@export_range(0.0, 1.0, 0.01) var tcs_target_slip: float = 0.12
@export_range(0.0, 1.0, 0.01) var tcs_cut_strength: float = 0.8

@export var stability_control_enabled: bool = false
@export_range(0.0, 1.0, 0.01) var esc_strength: float = 0.35
@export_range(0.0, 1.0, 0.01) var esc_activation_threshold: float = 0.2
@export_range(0.0, 10.0, 0.01) var esc_yaw_rate_gain: float = 0.15
