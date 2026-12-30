# Physics Model

This document describes the implemented suspension foundation and the planned extensions. The current code is an initial approximation and still requires runtime validation and tuning in Godot 4.8.

## Coordinate convention

The vehicle uses Godot's standard 3D convention: local +X is right, local +Y is up, and local -Z is forward. Wheel mount positions are expressed in the vehicle body's local coordinate system.

## Raycast suspension

Each wheel casts a ray from its mount point along the vehicle's local down axis. The ray length is:

`rest length + suspension travel + wheel radius`

When the ray hits a physics body, the distance from the mount to the hit point is reduced by the wheel radius to estimate suspension length. That length is clamped to the configured suspension travel.

## Spring force

The spring component follows Hooke's law:

`F_spring = k * compression`

Where:
- `k` is spring rate in N/m.
- `compression` is the positive distance (metres) that the suspension is shorter than its rest length.

## Damper force

The damper opposes suspension movement. Contact-point velocity is projected onto the suspension axis. Downward movement is treated as positive compression velocity.

`F_damper = c * compression_velocity`

The compression damping coefficient is used while compressing; rebound damping is used while extending. The final suspension force is clamped to zero or greater because this simple suspension model cannot pull the road toward the vehicle.

## Applying force

The spring and damper forces are combined and applied along the vehicle's suspension-up axis at the raycast contact point. Godot's direct-body-state API expects the force position and velocity-query offset as a world-space offset from the body origin; the implementation uses that convention. Applying force away from the chassis centre of mass naturally produces pitch and roll moments.

Godot's normal rigid-body gravity integration remains enabled. GVPT adds suspension forces in `_integrate_forces`; it does not replace the engine's gravity integration.

## Telemetry

`GVPTVehicle.wheel_telemetry` stores the latest per-wheel dictionaries. Each grounded wheel reports contact position/normal, suspension length, compression, compression velocity, spring force, damper force, and total force. The `suspension_telemetry_updated` signal is emitted after each completed wheel pass.

## First-pass tire forces

The current tire approximation projects the contact-point velocity onto a steered wheel-forward axis and a lateral axis. Lateral force opposes lateral velocity. Service braking and the handbrake generate a longitudinal force opposing forward/reverse motion. The combined force is capped by a simplified friction circle:

`longitudinal_force² + lateral_force² <= (normal_load * grip)²`

Normal load is estimated from the suspension force and the alignment between the suspension axis and contact normal. This is a useful first step for handling feel, but it is not a full tire model: it does not yet simulate wheel angular velocity, slip ratio, relaxation length, load sensitivity, or a Pacejka curve.

## Current limitations

- One ray per wheel; no multi-ray contact patch.
- No wheel angular rotation, engine drive torque, proper slip-ratio model, steering geometry, or drivetrain yet.
- No terrain material grip selection yet.
- The first-pass model assumes the suspension axis follows the chassis up axis.
- Runtime behavior, collision edge cases, and parameter tuning still need validation in Godot 4.8.

## Validation checklist

- Vehicle settles without oscillating excessively on a flat plane.
- All four wheels report contact while the vehicle is at rest.
- Chassis remains supported when the centre of mass is offset.
- Compression and rebound damping behave in the expected direction.
- Vehicle responds safely when one wheel is placed on a low step.
