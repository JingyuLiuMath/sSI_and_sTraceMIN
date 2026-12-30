function setuppath()
%SETUPPATH Load RISE and the SI and TrMIN experiments.

project_dir = fileparts(mfilename("fullpath"));
addpath(fullfile(project_dir, "deps"));
setup_rise(project_dir);

addpath(genpath(fullfile(project_dir, "matrices")));
addpath(genpath(fullfile(project_dir, "test")));
addpath(genpath(fullfile(project_dir, "experiments")));

end
