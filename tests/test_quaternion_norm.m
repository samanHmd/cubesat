%% ATT-001 - Quaternion Norm Verification

setup_project;
run('init.m');

% Test configuration
stopTime = 2*pi*sqrt(norm(r0)^3/mu);

relTol = 1e-9;
absTol = 1e-11;
acceptanceTol = 1e-4;

% Run simulation with tightened solver tolerances
simIn = Simulink.SimulationInput('cubeSat');

simIn = setModelParameter(simIn, ...
    'StopTime', num2str(stopTime), ...
    'RelTol', num2str(relTol), ...
    'AbsTol', num2str(absTol));

out = sim(simIn);

% Extract quaternion data
qts = out.logsout.getElement('q').Values;

t = double(qts.Time(:));
Q = squeeze(double(qts.Data));

if size(Q,1) ~= numel(t)
    Q = Q.';
end

assert(size(Q,2) == 4, ...
    'Expected four quaternion components.');

% Calculate quaternion norm error
normError = sum(Q.^2,2) - 1;
maxError = max(abs(normError));

passed = maxError < acceptanceTol;

% Display results
fprintf('\nATT-001 Results\n');
fprintf('Maximum norm error: %.6e\n', maxError);
fprintf('Acceptance tolerance: %.1e\n', acceptanceTol);
fprintf('PASS: %d\n', passed);

% Plot
fig = figure('Color','w');

plot(t,normError,'LineWidth',1.2);
hold on;

yline(acceptanceTol,'r--');
yline(-acceptanceTol,'r--');

xlabel('Time (s)');
ylabel('q^Tq - 1');
title('ATT-001 - Quaternion Norm Verification');
grid on;

% Save evidence
save('results/ATT-001_data.mat', ...
    't','Q','normError','maxError', ...
    'relTol','absTol','acceptanceTol','passed');

exportgraphics(fig, ...
    'results/ATT-001_norm_error.png', ...
    'Resolution',300);

savefig(fig, ...
    'results/ATT-001_norm_error.fig');