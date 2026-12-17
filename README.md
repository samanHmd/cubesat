
# CubeSat Attitude Determination and Control System (ADCS)

MATLAB/Simulink project for modeling, simulation, and verification of CubeSat orbital and attitude dynamics.

## Implemented Features
- Two-body orbital dynamics
- Rigid-body attitude dynamics and quaternion kinematics
- Gravity-gradient and magnetic disturbances
- Tilted, rotating Earth magnetic dipole model
- B-dot detumbling with magnetorquer saturation
- Interactive 3D simulation dashboard

## Key Result

The B-dot controller demonstrated sampled-data detumbling under three tested initial angular velocities.

The R2026b master model uses ode45, RelTol = 1e-6, and AbsTol = auto.

- Nominal detumbling completion: 75,360 s (80,000-second simulation).
- DET-002-A completion: 59,480 s.
- DET-002-B completion: 60,070 s.
- Quaternion norm-squared error: below 2e-12 over the tested 80,000-second baseline.
- Orbital conservation, magnetic-field magnitude preservation, and magnetorquer torque orthogonality: PASS.

**Verification status:** Current B-dot baseline documented and regression-tested. Formal continuous-time threshold verification, broader robustness, and hardware validation remain future work.

See the [Engineering Verification Report](docs/CubeSat_ADCS_Engineering_Verification_Report.md) and [Verification Register](docs/verification_register.md).

## Software
- MATLAB/Simulink R2026b — master model
- MATLAB/Simulink R2025b — compatibility export

## Status
The current B-dot baseline documentation phase is complete. Further ADCS controller development is planned.
Hardware implementation and testing have not yet been completed.
