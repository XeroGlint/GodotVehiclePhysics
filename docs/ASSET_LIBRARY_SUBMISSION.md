# Godot Asset Library Submission Checklist

This document prepares GVPT for the **official Godot Asset Library**. It is not a claim that the project is already accepted or ready to submit.

Official submission page: https://godotengine.org/asset-library/asset/submit  
Submission guide: https://docs.godotengine.org/en/stable/community/asset_library/submitting_to_assetlib.html

## Proposed listing values

| Form field | Proposed value |
| --- | --- |
| Asset Name | Godot Vehicle Physics Toolkit |
| Category | Addon |
| License | MIT |
| Repository Host | GitHub |
| Repository URL | https://github.com/XeroGlint/GodotVehiclePhysics |
| Issues URL | https://github.com/XeroGlint/GodotVehiclePhysics/issues |
| Minimum Godot Version | 4.8 (only after successful validation) |
| Asset Version | 0.4.0 (only after release validation) |
| Download Commit/URL | Use the exact 40-character commit SHA of the validated release |
| Icon URL | A direct raw GitHub URL to a square PNG icon; not prepared yet |

## Proposed description

Godot Vehicle Physics Toolkit (GVPT) is a modular raycast-based vehicle physics addon for Godot 4.8. It includes configurable suspension, advanced tire-force approximations, wheel rotational dynamics, axle differentials, anti-roll bars, driver-assistance approximations, torque vectoring, aerodynamic force modules, component damage hooks, engine thermal/forced-induction approximations, telemetry recording, and runtime physics visualization. Reusable compact FWD, sports RWD, and rally AWD presets, transform-based damage visuals, a runnable demo, and tuning documentation are included.

The tire and differential systems are simplified approximations, not calibrated real-world tire or drivetrain solvers.

## Before submitting

- [ ] The Godot 4.8 GitHub Actions workflow passes on the release commit.
- [ ] The demo has been opened and driven manually in Godot 4.8.
- [ ] No parse errors, runtime errors, or unexplained warnings remain.
- [ ] Suspension settling and wheel contact have been checked.
- [ ] Forward/reverse, neutral, shifting, braking, steering, and handbrake have been checked.
- [ ] FWD/RWD/AWD torque distribution has been checked.
- [ ] Asphalt/gravel/ice surface changes have been checked.
- [ ] The README and tuning guide match the actual implementation.
- [ ] The release commit includes the full MIT license and the project ignore file.
- [ ] A square icon has been added and its raw URL verified.
- [ ] The repository has a versioned release/tag and the exact commit SHA is recorded.

## Important submission notes

- Submit the addon as **Addon**, not as a demo project.
- Use the normal GitHub repository URL for the repository field.
- Use the exact immutable commit SHA for the download commit field; do not submit a moving branch name.
- The minimum engine version must be supported by the tested release.
- The Asset Library is manually reviewed. Submission does not guarantee acceptance.
- Keep the PR open and in draft until runtime validation has been completed.
