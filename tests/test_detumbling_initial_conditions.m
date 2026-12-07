
%% DET-002 - Detumbling Under Different Initial Conditions

setup_project;
run('init.m');

% Test configuration
caseNames = ["A"; "B"];

initialConditions = [
     0.1, -0.15,  0.25;
    -0.2, -0.30, -0.40
];

K_B = 4.43e-5;
stopTime = 75000;
target = 0.01;
holdTime = 300;

% Preallocate results
completionTimes = nan(2,1);
finalSpeeds = nan(2,1);
initialSpeeds = nan(2,1);
testResults = false(2,1);

for k = 1:2

    caseName = char(caseNames(k));

    % Set initial angular velocity
    w0_override = initialConditions(k,:).';
    w0_case = w0_override;

    fprintf('\nRunning DET-002-%s\n', caseName);

    % Run actual Simulink model
    outDET = sim('cubeSat', ...
        'StopTime', num2str(stopTime));

    % Verify actual initial conditions
    omegaTS = outDET.logsout.getElement('omega').Values;
    W = squeeze(double(omegaTS.Data));

    if size(W,1) ~= numel(omegaTS.Time)
        W = W.';
    end

    assert(norm(W(1,:).' - w0_case) < 1e-9, ...
        'Initial angular velocity mismatch.');

    % Retrieve angular speed
    ts = outDET.logsout.getElement('omega_norm').Values;

    t = double(ts.Time(:));
    w = double(squeeze(ts.Data));
    w = w(:);

    % Find continuous intervals below target
    below = w <= target;
    changes = diff([false; below; false]);

    starts = find(changes == 1);
    ends = find(changes == -1) - 1;

    durations = t(ends) - t(starts);
    idx = find(durations >= holdTime, 1, 'first');

    passed = ~isempty(idx);
    completionTime = NaN;

    if passed
        completionTime = t(starts(idx)) + holdTime;
    end

    % Store summary
    initialSpeeds(k) = norm(w0_case);
    finalSpeeds(k) = w(end);
    completionTimes(k) = completionTime;
    testResults(k) = passed;

    % Archive numerical evidence
    prefix = sprintf('DET-002_%s', caseName);

    save(fullfile('results', [prefix '_data.mat']), ...
        't','w','w0_case','K_B', ...
        'target','holdTime','completionTime','passed');

    % Plot results
    fig = figure('Color','w');

    plot(t,w,'LineWidth',1.2);
    hold on;

    yline(target,'r--','Detumbling target');

    if passed
        xline(completionTime,'g--','Completion');
    end

    xlabel('Time (s)');
    ylabel('Angular speed (rad/s)');
    title(['DET-002-' caseName ...
        ' - Detumbling Performance']);
    grid on;

    exportgraphics(fig, ...
        fullfile('results',[prefix '_omega_norm.png']), ...
        'Resolution',300);

    savefig(fig, ...
        fullfile('results',[prefix '_omega_norm.fig']));

    close(fig);

    fprintf('Completion time: %.1f s\n',completionTime);
    fprintf('Final angular speed: %.6f rad/s\n',w(end));
    fprintf('PASS: %d\n',passed);

end

% Create summary table
summary = table( ...
    caseNames, initialSpeeds, finalSpeeds, ...
    completionTimes, testResults, ...
    'VariableNames', { ...
    'Case','InitialSpeed','FinalSpeed', ...
    'CompletionTime','Passed'});

disp(summary);

writetable(summary, ...
    'results/DET-002_summary.csv');

% Restore baseline initial conditions
clear w0_override

disp('DET-002 automated verification completed.');
