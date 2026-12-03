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

| Axis | K = 2e-5 | K = 4.43e-5 |
|---|---:|---:|
| X | 48.626% | 78.241% |
| Y | 49.145% | 78.694% |
| Z | 14.031% | 25.773% |

Results were reproduced using the automated test script.

## Conclusion
Increasing the controller gain increases the proportion of time the magnetorquers operate at their saturation limits.

The higher gain produced slightly better detumbling performance in previous simulations, but required substantially more saturation.

Saturation percentage alone does not establish power consumption or actuator efficiency.

## Test Implementation
`tests/test_magnetorquer_saturation.m`

## Evidence

![Magnetorquer Saturation Comparison](../results/MTQ-001_saturation.png)

- [Numerical results (CSV)](../results/MTQ-001_saturation_results.csv)
- [MATLAB results](../results/MTQ-001_saturation_data.mat)
- [Editable MATLAB figure](../results/MTQ-001_saturation.fig)
- Test script: `tests/test_magnetorquer_saturation.m`