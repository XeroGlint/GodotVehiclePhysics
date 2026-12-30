# Godot Vehicle Physics Toolkit (GVPT)

GVPT is an experimental, modular raycast vehicle-physics addon for **Godot 4.8**.

## Included systems

- Per-wheel raycast suspension with spring and damper forces.
- Wheel rotational inertia and angular velocity.
- Longitudinal normalized slip-ratio approximation and lateral tire response.
- Combined tire-force limit (simplified friction circle).
- Configurable engine torque curve, gears, final drive, clutch input, and shift interruption.
- Per-wheel drive/brake weights and front/rear differential torque-bias approximations.
- Surface grip profiles selected by collider metadata.
- Per-wheel and powertrain telemetry signals.

## Installation

Copy this entire `gvpt` folder into your project's `res://addons/` directory. In Godot, enable **Godot Vehicle Physics Toolkit** under **Project > Project Settings > Plugins**.

Attach `vehicle/gvpt_vehicle.gd` to a `RigidBody3D` chassis. Assign wheel, engine, and transmission resources in the Inspector. See the repository's `docs/INSTALLATION.md` and `docs/TUNING_GUIDE.md` for setup and tuning.

## Important status notice

This addon is under active development. The tire and differential systems are approximations, not a complete vehicle solver. It has not been declared runtime-validated until the demo and validation checklist have been run in Godot 4.8. Test it in a copy of your project before relying on it.

## License

MIT. The complete license text is in this folder's `LICENSE`.
