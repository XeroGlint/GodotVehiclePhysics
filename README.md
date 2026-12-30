# Godot Vehicle Physics Toolkit (GVPT)

A modular, open-source vehicle physics addon for **Godot 4.8**. GVPT is being developed as a reusable foundation for wheeled vehicles, with understandable physics, configurable resources, and in-editor debugging.

> **Status:** Experimental 0.4.0-dev build. The core tire, suspension, drivetrain, stability, aerodynamics, damage, preset, and telemetry systems are implemented as configurable approximations. Godot 4.8 automated and manual validation is still required before a stable release.

## Current implementation

- Configurable wheel mount positions, radius, suspension travel, spring rate, and compression/rebound damping.
- Per-wheel downward raycasts, Hooke's-law spring force, and velocity-based damper force.
- Suspension forces applied at wheel contact points, allowing chassis pitch and roll.
- Per-wheel contact and force telemetry.
- Lateral and longitudinal tire forces with combined friction-circle limiting.
- Engine RPM, configurable torque curve, engine braking, gear ratios, final drive, drivetrain efficiency, clutch pedal input, and timed shifts.
- Manual shifting and basic automatic RPM-threshold shifting.
- Per-wheel drive torque distribution through each wheel's drive_weight.
- Per-wheel angular velocity and rotational inertia, including airborne wheel spin.
- Longitudinal tire force driven by a bounded normalized slip ratio, with a low-speed stabilizing reference and tire reaction torque fed back into wheel rotation.
- Per-wheel brake torque and wheel-speed/slip telemetry.
- Front/rear axle grouping with open, limited-slip-style, and locked-approximation differential torque bias.
- Configurable linear or simplified Pacejka-style longitudinal/lateral tire curves, slip angle, load sensitivity, relaxation length, and camber thrust.
- Wheel toe/camber alignment parameters and axle anti-roll bar coupling.
- Optional ABS, traction control, yaw-rate stability-assist, and steering-aware torque-vectoring approximations.
- Modular vehicle force resources, including quadratic aerodynamic drag and speed-squared downforce.
- Component health and damage/repair hooks for engine, transmission, suspension, steering, brakes, tires, and body, plus optional collision-triggered damage and transform-based visual deformation/detachment.
- Engine thermal behavior, overheat torque derating, turbo spool, and supercharger torque bonus.
- Clutch torque capacity and optional automatic torque-converter multiplication approximation.
- Surface grip profiles selected through collider metadata (`gvpt_surface_id`), with separate longitudinal and lateral grip multipliers.
- CSV telemetry recording to `user://gvpt_telemetry.csv`.
- Reusable vehicle presets for compact FWD, sports RWD, and rally AWD setups.
- Runtime input clamping and configuration warnings for common setup errors.
- Powertrain telemetry continues updating when suspension simulation is disabled.

## Demo features

The demo includes a live telemetry overlay (speed, engine RPM, engine temperature, turbo spool, gear, per-wheel contact state, slip ratio, and surface ID), a force/contact visualizer, a CSV recorder, animated tire/rim meshes, and a detachable front-bumper damage example. Drive forward to cross the asphalt, gravel, and ice test patches and compare the reported grip behavior.

## Demo controls

- **W / S:** throttle / service brake
- **A / D:** steering
- **Space:** handbrake for non-steering wheels
- **E / Q:** shift up / shift down
- **R / N:** select reverse / neutral
- **F1 / F2 / F3:** toggle ABS / TCS / ESC
- **F4 / F5:** start / stop CSV telemetry recording
- **F6:** toggle suspension/contact/force visualization
- **F7:** toggle torque vectoring
- **F8:** toggle automatic/manual transmission
- **C:** clutch pedal
- **1–6:** apply sample component damage (6 = body); **H:** repair all components

The demo loads the reusable Sports RWD preset: front wheels steer and rear wheels receive engine torque. Other starter presets are in `examples/presets/`. Set drive_weight on wheel resources to configure front-, rear-, or all-wheel-drive torque distribution. Set each driven wheel's drive_group to `front` or `rear`, then assign the corresponding differential resource to the vehicle. Differential locking is currently a simplified speed-based torque-bias approximation. Default gear indices are **0 = reverse, 1 = neutral, 2 = first**, then higher forward gears.

## Surface grip setup

Create `GVPTSurfaceProfile` resources and add them to the vehicle's `surface_profiles` array. Set the contacted collider's metadata key `gvpt_surface_id` to the profile's `surface_id` value (for example, `asphalt`, `gravel`, or `ice`). Colliders without matching metadata or a matching profile use the neutral multiplier of 1.0. The wheel resource's own grip multipliers are still applied. The demo tags its base floor as `asphalt`, registers example `asphalt`, `gravel`, and `ice` profiles, and creates marked gravel/ice/asphalt test patches.

## Model limitations

GVPT now includes a simplified steady-state Pacejka-style tire curve, slip-angle response, load sensitivity, force relaxation, anti-roll bars, optional driver assists, aerodynamic modules, component damage hooks, engine thermal/boost approximations, and a basic clutch/torque-converter model. These are deliberately configurable approximations, not calibrated motorsport or OEM-grade solvers. Engine RPM is estimated from average driven-wheel angular speed; crankshaft inertia and a fully coupled gearbox/clutch solver are not implemented. Collision damage uses relative linear speed for rigid-body impacts; transform-based visual deformation and node detachment are included, while mesh-vertex deformation and debris physics remain game-side. Differentials expose a configurable torque-bias ratio and preload but remain speed-based distribution approximations. ABS/TCS/ESC are game-oriented assists, not safety-certified control systems. A preliminary motorcycle lean-assist module is included, but complete motorcycle dynamics, tracked vehicles, trailers, and articulated multi-body systems remain separate future modules.

## Requirements

- Godot **4.8**
- No third-party runtime dependencies are planned for the core addon.

## Installation

See [docs/INSTALLATION.md](docs/INSTALLATION.md) for setup, [docs/TUNING_GUIDE.md](docs/TUNING_GUIDE.md) for vehicle tuning, and [docs/PHYSICS_MODEL.md](docs/PHYSICS_MODEL.md) for the implemented approximations. Asset Library submission preparation is tracked in [docs/ASSET_LIBRARY_SUBMISSION.md](docs/ASSET_LIBRARY_SUBMISSION.md).

## Development principles

1. Keep the core simulation modular and data-driven.
2. Prefer clear, documented physics over opaque tuning constants.
3. Validate behavior in a reproducible demo scene.
4. Avoid claiming realism or performance until measured and tested.
5. Keep the core addon free of paid asset dependencies.

## License

GVPT is released under the MIT License. See LICENSE.
