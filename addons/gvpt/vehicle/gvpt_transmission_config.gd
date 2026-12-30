class_name GVPTTransmissionConfig
extends Resource
## Gear index convention: 0 = reverse, 1 = neutral, 2 = first, then higher gears.
@export var gear_ratios: Array[float] = [-3.2, 0.0, 3.1, 2.1, 1.45, 1.0, 0.82]
@export_range(1.0, 10.0, 0.01) var final_drive_ratio: float = 3.7
@export_range(0.1, 1.0, 0.01) var drivetrain_efficiency: float = 0.88
@export var automatic: bool = true
@export_range(1000.0, 10000.0, 100.0) var upshift_rpm: float = 5800.0
@export_range(500.0, 8000.0, 100.0) var downshift_rpm: float = 1800.0
@export_range(0.0, 2.0, 0.01) var shift_duration: float = 0.25
