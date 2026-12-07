%% MAG-001 - Magnetic Field Magnitude Preservation

setup_project;
run('init.m');

% Test configuration
stopTime = 600;
acceptanceTol = 1e-12;

% Run simulation using default model settings
out = sim('cubeSat', ...
    'StopTime', num2str(stopTime));

% Retrieve logged magnetic-field vectors
BIts = out.logsout.getElement('B_I').Values;
BBts = out.logsout.getElement('B_b').Values;

tI = double(BIts.Time(:));
tB = double(BBts.Time(:));

BI = squeeze(double(BIts.Data));
BB = squeeze(double(BBts.Data));

% Arrange data as N x 3
if size(BI,1) ~= numel(tI)
    BI = BI.';
end

if size(BB,1) ~= numel(tB)
    BB = BB.';
end

assert(size(BI,2)==3 && size(BB,2)==3, ...
    'Expected three-component magnetic-field vectors.');

assert(isequal(tI,tB), ...
    'Magnetic-field timestamps differ.');

% Calculate magnetic-field magnitudes
normBI = vecnorm(BI,2,2);
normBB = vecnorm(BB,2,2);

assert(all(normBI > 0), ...
    'Inertial magnetic-field magnitude must be nonzero.');

% Calculate relative magnitude error
relativeError = abs(normBB-normBI)./normBI;

maxError = max(relativeError);
passed = isfinite(maxError) && maxError < acceptanceTol;

% Display verification results
fprintf('\nMAG-001 Results\n');
fprintf('Maximum relative error: %.6e\n',maxError);
fprintf('Acceptance tolerance: %.1e\n',acceptanceTol);
fprintf('PASS: %d\n',passed);

% Generate verification figure
fig = figure('Color','w');

plot(tI,relativeError,'LineWidth',1.2);
hold on;
yline(acceptanceTol,'r--','Acceptance limit');

xlabel('Time (s)');
ylabel('Relative magnitude error');
title('MAG-001 - Magnetic Field Magnitude Preservation');
grid on;

% Archive verification evidence
save('results/MAG-001_data.mat', ...
    'tI','BI','BB','normBI','normBB', ...
    'relativeError','maxError', ...
    'acceptanceTol','passed');

exportgraphics(fig, ...
    'results/MAG-001_magnitude_error.png', ...
    'Resolution',300);

savefig(fig, ...
    'results/MAG-001_magnitude_error.fig');