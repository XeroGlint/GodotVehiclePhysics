# Godot Vehicle Physics Toolkit (GVPT)

A modular, open-source vehicle physics addon for **Godot 4.8**. GVPT is being developed as a reusable foundation for wheeled vehicles, with understandable physics, configurable resources, and in-editor debugging.

> **Status:** Early development. The repository contains raycast suspension, first-pass tire forces, and an initial engine/transmission model. Runtime behavior has not yet been validated in a running Godot 4.8 editor.

## Current implementation

- Configurable wheel mount positions, radius, suspension travel, spring rate, and compression/rebound damping.
- Per-wheel downward raycasts, Hooke's-law spring force, and velocity-based damper force.
- Suspension forces applied at wheel contact points, allowing chassis pitch and roll.
- Per-wheel contact and force telemetry.
- Initial lateral tire resistance and service/handbrake braking, limited by a simplified friction circle.
- Engine RPM, configurable torque curve, engine braking, gear ratios, final drive, drivetrain efficiency, clutch pedal input, and timed shifts.
- Manual shifting and basic automatic RPM-threshold shifting.
- Per-wheel drive torque distribution through each wheel's drive_weight.
- Per-wheel angular velocity and rotational inertia, including airborne wheel spin.
- Longitudinal tire force driven by wheel-surface-speed slip, with tire reaction torque fed back into wheel rotation.
- Per-wheel brake torque and wheel-speed/slip telemetry.
- Front/rear axle grouping with open, limited-slip-style, and locked-approximation differential torque bias.
- Runtime input clamping and configuration warnings for common setup errors.
- Powertrain telemetry continues updating when suspension simulation is disabled.

## Demo controls

- **W / S:** throttle / service brake
- **A / D:** steering
- **Space:** handbrake for non-steering wheels
- **E / Q:** shift up / shift down
- **R / N:** select reverse / neutral

The demo is configured as rear-wheel drive: front wheels steer and rear wheels receive engine torque. Set drive_weight on wheel resources to configure front-, rear-, or all-wheel-drive torque distribution. Set each driven wheel's drive_group to `front` or `rear`, then assign the corresponding differential resource to the vehicle. Differential locking is currently a simplified speed-based torque-bias approximation. Default gear indices are **0 = reverse, 1 = neutral, 2 = first**, then higher forward gears.

## Model limitations

This is a simplified first powertrain and tire approximation, not a complete production vehicle simulation. Engine RPM is coupled to estimated vehicle speed rather than individual wheel angular states. The model does not yet include true clutch torque capacity, torque-converter behavior, a physically constrained clutch-pack differential, a full normalized slip-ratio tire model, load sensitivity, or a Pacejka tire curve. Automatic shifting is basic RPM-threshold logic.

## Requirements

- Godot **4.8**
- No third-party runtime dependencies are planned for the core addon.

## Installation

Clone this repository and copy the addons/gvpt directory into your Godot project. Enable **Project > Project Settings > Plugins > Godot Vehicle Physics Toolkit**.

## Development principles

1. Keep the core simulation modular and data-driven.
2. Prefer clear, documented physics over opaque tuning constants.
3. Validate behavior in a reproducible demo scene.
4. Avoid claiming realism or performance until measured and tested.
5. Keep the core addon free of paid asset dependencies.

## License

GVPT is released under the MIT License. See LICENSE.
