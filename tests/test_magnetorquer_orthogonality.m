%% MTQ-002 - Magnetorquer Torque Orthogonality

setup_project;
run('init.m');

% Test configuration
stopTime = 600;
acceptanceTol = 1e-12;

% Run simulation with default model settings
out = sim('cubeSat', ...
    'StopTime', num2str(stopTime));

% Retrieve logged signals
Tts = out.logsout.getElement('T_MTQ').Values;
Bts = out.logsout.getElement('B_b').Values;

tT = double(Tts.Time(:));
tB = double(Bts.Time(:));

T = squeeze(double(Tts.Data));
B = squeeze(double(Bts.Data));

% Arrange data as N x 3
if size(T,1) ~= numel(tT)
    T = T.';
end

if size(B,1) ~= numel(tB)
    B = B.';
end

assert(size(T,2)==3 && size(B,2)==3, ...
    'Expected three-component vectors.');

assert(isequal(tT,tB), ...
    'Signal timestamps differ.');

% Calculate torque-field dot product
dotProduct = sum(T .* B, 2);

normT = vecnorm(T,2,2);
normB = vecnorm(B,2,2);

% Exclude near-zero torque from angular comparison
valid = normT > max(normT)*1e-12 & normB > 0;

assert(any(valid), ...
    'No nonzero magnetorquer torque samples found.');

% Calculate normalized orthogonality error
orthogonalityError = abs(dotProduct(valid)) ./ ...
    (normT(valid).*normB(valid));

maxError = max(orthogonalityError);
maxDotProduct = max(abs(dotProduct));

passed = isfinite(maxError) && maxError < acceptanceTol;

% Display verification results
fprintf('\nMTQ-002 Results\n');
fprintf('Maximum absolute dot product: %.6e\n', ...
    maxDotProduct);
fprintf('Maximum normalized error: %.6e\n', ...
    maxError);
fprintf('Acceptance tolerance: %.1e\n', ...
    acceptanceTol);
fprintf('PASS: %d\n', passed);

% Generate verification figure
fig = figure('Color','w');

plot(tT(valid),orthogonalityError,'LineWidth',1.2);

xlabel('Time (s)');
ylabel('Absolute normalized dot product');
title('MTQ-002 - Magnetorquer Torque Orthogonality');
grid on;

% Save verification evidence
save('results/MTQ-002_data.mat', ...
    'tT','T','B','dotProduct', ...
    'normT','normB','valid', ...
    'orthogonalityError','maxError', ...
    'maxDotProduct','acceptanceTol','passed');

exportgraphics(fig, ...
    'results/MTQ-002_orthogonality_error.png', ...
    'Resolution',300);

savefig(fig, ...
    'results/MTQ-002_orthogonality_error.fig');