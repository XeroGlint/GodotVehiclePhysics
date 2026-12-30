# Godot Vehicle Physics Toolkit (GVPT)

A modular, open-source vehicle physics addon for **Godot 4.8**. GVPT is being developed as a reusable foundation for cars and other wheeled vehicles, with an emphasis on understandable physics, configurable resources, and in-editor debugging.

> **Status:** Early development. The first raycast suspension implementation and a basic four-wheel test scene are now in the repository. The simulation has not yet been validated in a running Godot 4.8 editor.

## Current implementation

- Configurable wheel mount positions, wheel radius, suspension travel, spring rate, and compression/rebound damping.
- Per-wheel downward raycasts against a configurable physics collision mask.
- Hooke's-law spring force and velocity-based damper force.
- Suspension forces applied at each wheel contact point, allowing chassis pitch and roll.
- Per-wheel telemetry containing contact state, compression, spring force, damper force, and total force.
- Basic keyboard-controlled suspension demo.

## Demo controls

- **W / S:** throttle / brake input placeholders (powertrain not implemented yet)
- **A / D:** steering input placeholder (steering/tire forces not implemented yet)
- **Space:** handbrake input placeholder (braking not implemented yet)

The current demo is for suspension behavior only. It will not drive under engine power until the drivetrain and tire-force milestones are implemented.

## Planned features

- Longitudinal and lateral tire forces, braking, traction, and wheel slip
- Engine torque curves and RPM simulation
- Manual and automatic transmissions
- Front-, rear-, and all-wheel drive
- Differentials and configurable torque distribution
- Surface profiles for asphalt, gravel, dirt, mud, and wet roads
- Drifting, handbrake behavior, and wheel-slip feedback
- Vehicle damage and repair hooks
- Runtime telemetry and physics debug visualization

## Requirements

- Godot **4.8**
- No third-party runtime dependencies are planned for the core addon.

## Installation

During development, clone this repository and copy the `addons/gvpt` directory into your Godot project. Enable **Project > Project Settings > Plugins > Godot Vehicle Physics Toolkit**.

## Development principles

1. Keep the core simulation modular and data-driven.
2. Prefer clear, documented physics over opaque tuning constants.
3. Validate behavior in a reproducible demo scene.
4. Avoid claiming realism or performance until measured and tested.
5. Keep the core addon free of paid asset dependencies.

## License

GVPT is released under the MIT License. See [LICENSE](LICENSE).
