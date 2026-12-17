
# CubeSat ADCS — Verification Register

This document tracks simulation verification activities,
recorded results, and remaining validation work.

## Test Register

| Test ID | Description | Status | Evidence |
|---|---|---|---|
| ORB-001 | Orbital energy and angular momentum conservation | PASS | [Report](ORB-001_orbital_conservation.md) |
| ATT-001 | Quaternion norm consistency | Conditional PASS | [Report](ATT-001_quaternion_norm.md) |
| MAG-001 | Magnetic-field magnitude preservation between frames | PASS | [Report](MAG-001_magnetic_field_magnitude.md) |
| MTQ-001 | Magnetorquer saturation characterization | Complete | [Report](MTQ-001_saturation_characterization.md) |
| MTQ-002 | Magnetorquer torque orthogonality | PASS | [Report](MTQ-002_magnetorquer_orthogonality.md) |
| DET-001 | Nominal B-dot detumbling completion | Conditional PASS | [Report](DET-001_nominal_detumbling.md) — Baseline passes; completion time is solver-sensitive |
| DET-002 | Detumbling under different initial conditions | PASS | [Report](DET-002_initial_conditions.md) |
| NUM-001 | Numerical solver convergence | OPEN | [Report](NUM-001_numerical_convergence.md) — ode45 demonstrated one-orbit convergence and consistent 80,000-second detumbling results at two tolerances. Completion time: 75,360 s; maximum angular-speed difference: 6.122870e-8 rad/s. Continuous-time threshold verification and final solver selection remain pending. |

## Status Definitions

- PASS: Acceptance criteria met with archived evidence.
- Complete: Analysis finished and evidence archived.
- Previously checked: Tested during development, but formal evidence has not been archived.
- Pending: Formal verification has not been completed.
- Conditional PASS: Acceptance criteria met under a specified test configuration, but not under the model's default configuration. See the test report for details.
- OPEN: Verification partially completed, with evidence archived, but unresolved findings prevent final acceptance.

## Next Actions

1. Archive evidence for previously checked physics tests.
2. Automate remaining verification tests.
3. Evaluate robustness across different initial conditions.
4. Perform numerical convergence testing.
5. Prepare the final engineering verification report.
