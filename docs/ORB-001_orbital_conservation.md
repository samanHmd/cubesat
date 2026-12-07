# ORB-001 — Orbital Conservation Verification

## Objective
Verify conservation of specific orbital energy and angular momentum in the two-body orbital dynamics model.

## Test Configuration
- Model: `cubeSat.slx` (MATLAB R2026b)
- Solver: `ode15s`
- Relative tolerance: `1e-6`
- Simulation duration: approximately one orbit (5,677 seconds)
- Gravitational parameter: 398600.4418 km³/s²
- Initial orbital radius: 6878.137 km

## Acceptance Criteria
Maximum relative deviations must remain below `1e-4` for both quantities.

## Recorded Results

| Quantity | Maximum relative error | Result |
|---|---:|---|
| Specific orbital energy | 1.608e-6 | PASS |
| Specific angular momentum | 8.040e-7 | PASS |

## Evidence

![Orbital Conservation](../results/ORB-001_conservation.png)

- [Simulation data](../results/ORB-001_data.mat)
- [Editable MATLAB figure](../results/ORB-001_conservation.fig)
- Test script: `tests/test_orbit_conservation.m`

## Conclusion
Both orbital quantities remained within the specified numerical tolerance during the simulated orbit.

## Limitations
This test verifies conservation under the modeled two-body assumptions. Longer-duration numerical convergence testing remains pending.