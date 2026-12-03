function test_experiments()
% Fast configuration, determinism, archived-reference and isolation checks.
root = setup_experiments();
paper = experiment_cases('paper'); assert(numel(paper) == 10);
stable = experiment_cases('stable'); assert(numel(stable) == 24);
zero = experiment_cases('zero'); assert(numel(zero) == 27);
assert(numel(experiment_cases('appendix')) == 1);
B = stable(1).expectedConfigs{1}; C = stable(2).expectedConfigs{1};
assert(B.spatialEmaAlpha == .7 && B.spatialMinWeight == .05);
assert(B.existenceEmaAlpha == .7 && B.existenceMinWeight == .05);
assert(C.spatialEmaAlpha == .7 && C.spatialMinWeight == .05);
assert(C.existenceEmaAlpha == 0 && C.existenceMinWeight == 0);
assert(all(cellfun(@(c) c.spatialEmaAlpha == 0 && c.spatialMinWeight == 0, ...
    [zero.expectedConfigs])));
a = inspect_scenario(2); b = inspect_scenario(2);
assert(strcmp(a.inputFingerprints{1}, b.inputFingerprints{1}));
c = inspect_scenario(3);
assert(~strcmp(a.inputFingerprints{1}, c.inputFingerprints{1}));
x = load(fullfile(root, 'results', 'stabilized_diagnostic', 'trials', 'factor_U_seed002.mat'));
assert(strcmp(a.inputFingerprints{1}, x.record.summary.inputFingerprints{1}));
x = load(fullfile(root, 'results', 'core', 'gospa_core_seed_002.mat'));
assert(isequaln(B, x.summary.arms(3).adaptiveFusion));
assert(isequaln(C, x.summary.arms(4).adaptiveFusion));
fprintf('EXPERIMENT_TESTS_PASS paper=10 stable=24 zero=27 appendix=1\n');
end
