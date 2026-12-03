%Project Setup
projectRoot = fileparts(mfilename('fullpath'));

% Detect Matlab version
release = version('-release');

releaseCode = 2*str2double(release(1:4)) ...
    + double(release(end)=='b');

if releaseCode >= 4053  % R2026b or newer

    modelDir = fullfile(projectRoot, ...
        'model', 'master_R2026b');

elseif releaseCode >= 4051  % R2025b through R2026a

    modelDir = fullfile(projectRoot, ...
        'model', 'desktop_R2025b');

else
    error(['No compatible model provided for MATLAB %s. ' ...
        'An older-version export is required.'],release);
end

% project paths
addpath(projectRoot);
addpath(fullfile(projectRoot, 'tests'));
addpath(fullfile(projectRoot, 'visualization'));
addpath(modelDir);

cd(projectRoot);

fprintf('MATLAB release: %s\n', release);
fprintf('Selected model folder: %s\n', modelDir);