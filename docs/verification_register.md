
# CubeSat ADCS — Verification Register

This document tracks simulation verification activities,
recorded results, and remaining validation work.

## Test Register

| Test ID | Description | Status | Evidence |
|---|---|---|---|
| ORB-001 | Orbital energy and angular momentum conservation | PASS | [Report](ORB-001_orbital_conservation.md) |
| ATT-001 | Quaternion norm consistency | PASS | [Report](ATT-001_quaternion_norm.md) — ode45 passed over 80,000 s; maximum norm-squared error 1.991296e-12. |
| MAG-001 | Magnetic-field magnitude preservation between frames | PASS | [Report](MAG-001_magnetic_field_magnitude.md) |
| MTQ-001 | Magnetorquer saturation characterization | Complete | [Report](MTQ-001_saturation_characterization.md) |
| MTQ-002 | Magnetorquer torque orthogonality | PASS | [Report](MTQ-002_magnetorquer_orthogonality.md) |
| DET-001 | Nominal B-dot detumbling completion | Conditional PASS | [Report](DET-001_nominal_detumbling.md) — ode45 completed at 75,360 s in the extended 80,000 s test; original 75,000 s window was insufficient. |
| DET-002 | Detumbling under different initial conditions | PASS | [Report](DET-002_initial_conditions.md) — Both ode45 regression cases passed within 75,000 s. |
| NUM-001 | Numerical solver convergence | OPEN | [Report](NUM-001_numerical_convergence.md) — ode45 adopted as default solver; one-orbit and 80,000 s convergence demonstrated. Continuous-time threshold verification remains future work. |

## Status Definitions

- PASS: Acceptance criteria met with archived evidence.
- Complete: Analysis finished and evidence archived.
- Previously checked: Tested during development, but formal evidence has not been archived.
- Pending: Formal verification has not been completed.
- Conditional PASS: Acceptance criteria met under a specified test configuration, but not under the model's default configuration. See the test report for details.
- OPEN: Verification partially completed, with evidence archived, but unresolved findings prevent final acceptance.

## Remaining Work

The current CubeSat B-dot simulation baseline has
completed its planned documentation and sampled-data
regression verification.

The following activities are deferred to future
engineering development:

1. Formal continuous-time detumbling threshold verification.
2. Additional controller robustness and parameter sensitivity tests.
3. Hardware-oriented validation and extended ADCS development.

These limitations are documented and do not prevent
closing the current documentation phase.
