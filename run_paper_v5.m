function run_paper_v5(suite, seeds, cases)
% Paper experiments use the same filters as the rest of this project.
if nargin < 1
    if exist('OCTAVE_VERSION','builtin'), suite = 'check'; else, suite = 'check-native'; end
end
if nargin < 2, seeds = []; end
if nargin < 3, cases = {}; end
assert(ismember(suite, {'check','check-native','paper','stable','appendix','zero'}), 'Unknown suite');
if strcmp(suite,'appendix') && isempty(seeds), seeds = 2:11; end
root=fileparts(mfilename('fullpath')); olddir=pwd; oldpath=path;
guard=onCleanup(@() restore(olddir,oldpath)); %#ok<NASGU>
cd(root); addpath(fullfile(root,'experiments'));
if strcmp(suite,'check'), test_experiments(); return; end
if strcmp(suite,'check-native')
    % Separate from the strict archived-input replay. Never relax that test.
    setup_experiments();
    stable = experiment_cases('stable');
    archive = load(fullfile(root,'results','core','gospa_core_seed_002.mat'));
    for item = {'reference_B', 3; 'reference_C', 4}'
        cfg = stable(strcmp({stable.id},item{1})).expectedConfigs{1};
        assert(isequaln(cfg,archive.summary.arms(item{2}).adaptiveFusion));
    end
    a = inspect_scenario(2); b = inspect_scenario(2); c = inspect_scenario(3);
    assert(strcmp(a.inputFingerprints{1},b.inputFingerprints{1}));
    assert(~strcmp(a.inputFingerprints{1},c.inputFingerprints{1}));
    historic = load(fullfile(root,'results','stabilized_diagnostic','trials','factor_U_seed002.mat'));
    matched = strcmp(a.inputFingerprints{1},historic.record.summary.inputFingerprints{1});
    fprintf('NATIVE_CHECK_PASS B/C configs and repeatability; matches historical seed-2 input: %d\n',matched);
    return;
end
% Source digests alone do not distinguish MATLAB and Octave simulations.
if exist('OCTAVE_VERSION','builtin')
    runtime='octave';
else
    runtime='matlab';
end
run_experiments(suite,seeds,fullfile(root,'runs',runtime,suite),cases);
end
function restore(directory,searchpath)
cd(directory); path(searchpath);
end
