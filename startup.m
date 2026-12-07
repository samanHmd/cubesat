% Automatically configure Git when MATLAB starts

try
    setup_git;
catch ME
    warning('Git setup failed: %s', ME.message);
end