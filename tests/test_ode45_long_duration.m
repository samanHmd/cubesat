%% NUM-001 - Extended ode45 Convergence Verification

clear K_B w0_override
setup_project;
run('init.m');

% Verification configuration
stopTime = 80000;
target = 0.01;
holdTime = 300;

relTols = {'1e-6', '1e-8'};
absTols = {'auto', '1e-10'};
caseNames = {'baseline', 'tight'};

resultsDir = fullfile(pwd, 'results');

if ~exist(resultsDir, 'dir')
    mkdir(resultsDir);
end

completionTimes = nan(2,1);
longestHolds = zeros(2,1);
finalSpeeds = zeros(2,1);

for k = 1:2

    fprintf('\nRunning ode45 %s...\n', caseNames{k});

    simIn = Simulink.SimulationInput('cubeSat');

    simIn = setModelParameter(simIn, ...
        'Solver', 'ode45', ...
        'StopTime', num2str(stopTime), ...
        'RelTol', relTols{k}, ...
        'AbsTol', absTols{k}, ...
        'OutputOption', 'SpecifiedOutputTimes', ...
        'OutputTimes', '0:10:80000');

    tic;
    out = sim(simIn);
    runtime = toc;

    % Angular speed
    ts = out.logsout.getElement('omega_norm').Values;

    t = double(ts.Time(:));
    w = double(ts.Data(:));

    % Quaternion
    qts = out.logsout.getElement('q').Values;

    tq = double(qts.Time(:));
    Q = squeeze(double(qts.Data));

    if size(Q,1) ~= numel(tq)
        Q = Q.';
    end

    % Calculate quaternion norm error
    qError = max(abs(sum(Q.^2,2) - 1));

    % Find intervals below detumbling target
    below = w <= target;

    edges = diff([false; below; false]);

    starts = find(edges == 1);
    ends = find(edges == -1) - 1;

    durations = t(ends) - t(starts);

    if isempty(durations)
        longestHold = 0;
    else
        longestHold = max(durations);
    end

    valid = find(durations >= holdTime, 1);

    completionTime = NaN;

    if ~isempty(valid)
        completionTime = t(starts(valid)) + holdTime;
    end

    % Record results
    completionTimes(k) = completionTime;
    longestHolds(k) = longestHold;
    finalSpeeds(k) = w(end);

    % Save numerical evidence immediately
    filename = fullfile(resultsDir, ...
        ['NUM-001_ode45_' caseNames{k} '.mat']);

    solver = 'ode45';
    relTol = relTols{k};
    absTol = absTols{k};

    save(filename, ...
        't', 'w', 'tq', 'Q', ...
        'solver', 'relTol', 'absTol', ...
        'w0', 'K_B', 'stopTime', ...
        'target', 'holdTime', ...
        'completionTime', 'longestHold', ...
        'qError', 'runtime');

    fprintf('Completion time: %.2f s\n', completionTime);
    fprintf('Longest hold: %.2f s\n', longestHold);
    fprintf('Final speed: %.8f rad/s\n', w(end));
    fprintf('Quaternion norm error: %.6e\n', qError);
    fprintf('Saved: %s\n', filename);

end

% Save comparison summary
summary = table( ...
    string(caseNames(:)), ...
    completionTimes, ...
    longestHolds, ...
    finalSpeeds, ...
    'VariableNames', { ...
    'Configuration', 'CompletionTime_s', ...
    'LongestHold_s', 'FinalSpeed_rad_s'});

writetable(summary, fullfile(resultsDir, ...
    'NUM-001_ode45_summary.csv'));

disp(summary);