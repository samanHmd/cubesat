# MTQ-001 — Magnetorquer Saturation Characterization

## Objective
Evaluate how the B-dot controller gain affects magnetorquer saturation during detumbling.

## Test Configuration
- Model: cubeSat.slx
- Simulation duration: 18,000 seconds
- Magnetorquer limit: ±0.05 A·m² per axis
- Gains tested: 2e-5 and 4.43e-5
- Initial angular velocity: [0.2, 0.3, 0.4] rad/s

## Method
Measure the percentage of simulated time during which each component of the raw magnetic dipole command exceeds its actuator saturation limit.

## Recorded Results

| Magnetorquer axis | K = 2e-5 | K = 4.43e-5 |
|---|---:|---:|
| X | 48.83% | 78.47% |
| Y | 49.39% | 78.52% |
| Z | 14.11% | 26.04% |

## Conclusion
Increasing the controller gain increases the proportion of time the magnetorquers operate at their saturation limits.

The higher gain produced slightly better detumbling performance in previous simulations, but required substantially more saturation.

Saturation percentage alone does not establish power consumption or actuator efficiency.

## Test Implementation
`tests/test_magnetorquer_saturation.m`

## Evidence
Results recorded from previous MATLAB simulations. Raw simulation data and comparison figures have not yet been archived.