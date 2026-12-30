# Godot Vehicle Physics Toolkit (GVPT)

A modular, open-source vehicle physics addon for **Godot 4.8**. GVPT is being developed as a reusable foundation for cars and other wheeled vehicles, with an emphasis on understandable physics, configurable resources, and in-editor debugging.

> **Status:** Early development. The repository currently contains the project scaffold only; vehicle simulation features are not implemented yet.

## Planned features

- Raycast-based suspension using spring and damper forces
- Wheel contact, tire grip, braking, and traction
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

During development, clone this repository and copy the `addons/gvpt` directory into your Godot project. Once the addon is usable, it will also be distributed through tagged releases.

## Development principles

1. Keep the core simulation modular and data-driven.
2. Prefer clear, documented physics over opaque tuning constants.
3. Validate behavior in a reproducible demo scene.
4. Avoid claiming realism or performance until measured and tested.
5. Keep the core addon free of paid asset dependencies.

## License

GVPT is released under the MIT License. See [LICENSE](LICENSE).
