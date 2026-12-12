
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
The B-dot controller demonstrated detumbling under three tested initial angular velocities.

The baseline simulation reached the prescribed detumbling criterion at 74,968.5 seconds (approximately 13.21 orbits). However, subsequent numerical convergence testing revealed that this completion result is sensitive to solver tolerances.

Orbital conservation, magnetic-field magnitude preservation, and magnetorquer torque orthogonality passed their respective verification tests.

**Verification status:** Partially verified. Long-duration numerical convergence and quaternion accuracy remain open engineering issues.

For detailed results and limitations, see the [Engineering Verification Report](docs/CubeSat_ADCS_Engineering_Verification_Report.md).


## Software
- MATLAB/Simulink R2026b — master model
- MATLAB/Simulink R2025b — compatibility export

## Status
Simulation and verification project under development.
Hardware implementation and testing have not yet been completed.
