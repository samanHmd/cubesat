function setup_git()

repo = '/home/matlab/cubesat_git';
gitDir = fullfile(repo, '.git');

% Recreate temporary Git repository if needed
if ~isfolder(gitDir)
    [code, msg] = system( ...
        'git clone https://github.com/samanHmd/cubesat.git /home/matlab/cubesat_git');

    if code ~= 0
        error('Git clone failed: %s', msg);
    end
end

% Use MATLAB Drive for project files
setenv('GIT_DIR', gitDir);
setenv('GIT_WORK_TREE', '/MATLAB Drive');

cd('/MATLAB Drive');

% Ignore file permission differences
[code, msg] = system('git config core.fileMode false');

if code ~= 0
    error('Git configuration failed: %s', msg);
end

disp('Git is ready.');
end