function setup_rise(project_dir)
%SETUP_RISE Load RISE for the SI and TrMIN experiments.

toolbox_dir = string(getenv("RISE_ROOT"));
if toolbox_dir == ""
    tag = "v1.0.0";
    deps_dir = fullfile(project_dir, "deps");
    toolbox_dir = fullfile(deps_dir, "RISE-" + tag);
    if ~valid_installation(toolbox_dir)
        install_rise(deps_dir, toolbox_dir, tag);
    end
end

assert(valid_installation(toolbox_dir), ...
    'RISE is missing or incomplete at %s. Check RISE_ROOT.', toolbox_dir);
addpath(genpath(fullfile(toolbox_dir, "src")), "-begin");

end

function valid = valid_installation(toolbox_dir)

solvers = ["SI/SI", "SI/sSI", "TrMIN/TrMIN", "TrMIN/sTrMIN"];
helpers = ["sparse_sign", "schur_block_end", ...
    "+extraction/RR", "+extraction/sRR", "+extraction/ordered_sym_eig", ...
    "+extraction/ordered_real_schur", "+linsolvers/myGMRES", ...
    "+locking/lock_diag", "+locking/lock_schur", ...
    "+residuals/evp_residuals_diag", "+residuals/evp_sresiduals_schur"];

required_files = [solvers, "+tools/" + helpers] + ".m";
valid = all(isfile(fullfile(toolbox_dir, "src", required_files)));

end

function install_rise(deps_dir, toolbox_dir, tag)

if ~isfolder(deps_dir)
    mkdir(deps_dir);
end
temp_dir = tempname(deps_dir);
mkdir(temp_dir);
cleanup = onCleanup(@() rmdir(temp_dir, 's'));

url = "https://codeload.github.com/IzayoiYuuki/RISE/zip/refs/tags/" + tag;
archive = websave(fullfile(temp_dir, "RISE.zip"), url, weboptions('Timeout', 60));
unzip(archive, temp_dir);

% GitHub may omit the leading v from the extracted directory name.
folders = dir(fullfile(temp_dir, "RISE-*"));
assert(isscalar(folders) && folders.isdir, ...
    'Unexpected RISE archive layout for %s.', tag);
archive_root = fullfile(temp_dir, folders.name);
assert(valid_installation(archive_root), ...
    'The downloaded RISE %s archive is missing required functions.', tag);

% Another job may have completed the installation during the download.
if ~valid_installation(toolbox_dir)
    copyfile(archive_root, toolbox_dir);
end

end
