# Godot Vehicle Physics Toolkit (GVPT)

GVPT is an experimental, modular raycast vehicle-physics addon for **Godot 4.8**.

## Included systems

- Per-wheel raycast suspension with spring and damper forces.
- Wheel rotational inertia and angular velocity.
- Configurable linear or simplified Pacejka-style tire response, slip angle, load sensitivity, relaxation, and camber thrust.
- Combined tire-force limit (simplified friction circle).
- Configurable engine torque curve, gears, final drive, clutch input, and shift interruption.
- Toe/camber alignment, anti-roll bars, per-wheel drive/brake weights, and differentials with configurable torque-bias ratio/preload approximations.
- Optional ABS/TCS/ESC and torque-vectoring approximations.
- Modular aerodynamic forces and a preliminary motorcycle lean-assist module.
- Engine thermal, turbo/supercharger, clutch-capacity, and torque-converter approximations.
- Component damage/repair API, optional collision damage, transform-based visual deformation/detachment controller, CSV telemetry recorder, and runtime physics visualizer.
- Surface grip profiles selected by collider metadata.
- Per-wheel and powertrain telemetry signals.
- A reusable vehicle preset resource; starter FWD/RWD/AWD preset scripts are in the repository's `examples/presets/` folder.

## Installation

Copy this entire `gvpt` folder into your project's `res://addons/` directory. In Godot, enable **Godot Vehicle Physics Toolkit** under **Project > Project Settings > Plugins**.

Attach `vehicle/gvpt_vehicle.gd` to a `RigidBody3D` chassis. Assign wheel, engine, and transmission resources in the Inspector. See the repository's `docs/INSTALLATION.md` and `docs/TUNING_GUIDE.md` for setup and tuning.

## Important status notice

This addon is under active development. The tire, stability, aerodynamic, damage, and drivetrain systems are configurable approximations, not OEM-calibrated vehicle solvers. It has not been declared runtime-validated until the demo and validation checklist have been run in Godot 4.8. Test it in a copy of your project before relying on it.

## License

MIT. The complete license text is in this folder's `LICENSE`.
