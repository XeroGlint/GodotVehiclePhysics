# Physics Model

This document describes the intended model. It is a design note, not a claim that these systems are already implemented.

## Coordinate convention

The vehicle uses Godot's standard 3D convention: local +X is right, local +Y is up, and local -Z is forward.

## Suspension

Each wheel will cast a ray from its configured mount point toward the ground. The hit distance, wheel radius, and configured rest length determine suspension compression.

The spring component follows Hooke's law:

`F_spring = k * compression`

A damper opposes suspension velocity. Compression and rebound may use separate damping coefficients. The resulting force is applied to the chassis at the wheel's suspension location, allowing the body to respond to pitch and roll.

## Tire forces

Tire forces will be calculated in the wheel's local contact frame:
- Longitudinal force opposes wheel slip.
- Lateral force opposes sideways motion at the contact patch.
- Both forces are limited by available normal load and the selected surface grip.

The first implementation will use a stable, tunable approximation before considering more complex tire models.

## Powertrain

Engine torque will be sampled from a configurable normalized RPM curve. Transmission gear ratio and final drive ratio determine torque multiplication. Differential behavior will distribute drive torque between driven wheels.

## Validation

Each physics milestone must include:
- A reproducible test scene.
- Visible contact and force telemetry.
- Parameter documentation with units.
- Checks for stable behavior at rest, under braking, and over uneven ground.
