function rebuild_response_tables(family, outputDir)
% Rebuild the archived response-study CSVs using the original aggregation code.
% Creates a separate working copy; never writes into published raw results.
root = setup_experiments();
addpath(fullfile(root, 'experiments', 'archived_analysis'));
assert(~exist(outputDir, 'dir'), 'Choose a new output directory.');
switch family
    case 'zero'
        archive = fullfile(root, 'results', 'zero_stabilization');
        design = round2UnifiedDesign(); seeds = 2:51;
        firstCase = 'repaired_B';
    case 'stable'
        archive = fullfile(root, 'results', 'stabilized_formal');
        design = round2StudyDesign(); seeds = 2:51;
        firstCase = 'factor_U';
    case 'stable_diagnostic'
        archive = fullfile(root, 'results', 'stabilized_diagnostic');
        design = round2StudyDesign(); seeds = 2:11;
        firstCase = 'factor_U';
    otherwise
        error('Choose zero (N=50), stable (N=50), or stable_diagnostic (N=10).');
end
protocol = jsondecode(fileread(fullfile(archive, 'protocol.json')));
mkdir(outputDir); mkdir(fullfile(outputDir, 'reports'));
assert(copyfile(fullfile(archive, 'trials'), fullfile(outputDir, 'trials')));
study = struct('design', design, 'sourceDigest', protocol.sourceDigest);
round2AtomicSave(fullfile(outputDir, 'study.mat'), study);
gate = struct('sourceDigest', protocol.sourceDigest, 'baselineHashes', {cell(1,50)}, ...
    'inputs', {cell(1,50)}, 'pDrop', {cell(1,50)});
for seed = seeds
    path = fullfile(root, 'results', 'core', sprintf('gospa_core_seed_%03d.mat', seed));
    gate.baselineHashes{seed-1} = round2FileDigest(path);
    x = load(path, 'summary'); gate.pDrop{seed-1} = x.summary.pDropBySensorTrials;
    x = load(fullfile(archive, 'trials', sprintf('%s_seed%03d.mat', firstCase, seed)), 'record');
    gate.inputs{seed-1} = x.record.summary.inputFingerprints{1};
end
if strcmp(family, 'zero')
    mkdir(fullfile(outputDir, 'reference'));
    assert(copyfile(fullfile(root, 'results', 'core'), ...
        fullfile(outputDir, 'reference', 'gospa_core_trials')));
    round2AtomicSave(fullfile(outputDir, 'reference', 'legacy_preflight.mat'), gate);
    summarizeRound2Unified(outputDir);
    prefix = 'formal';
else
    mkdir(fullfile(outputDir, 'gates'));
    baselineDir = fullfile(outputDir, 'source', 'RUN', 'GA', 'gospa_validation');
    mkdir(baselineDir);
    assert(copyfile(fullfile(root, 'results', 'core'), fullfile(baselineDir, 'gospa_core_trials')));
    round2AtomicSave(fullfile(outputDir, 'gates', 'preflight.mat'), gate);
    if strcmp(family, 'stable')
        prefix = 'formal';
    else
        prefix = 'diagnostic';
    end
    summarizeRound2Study(outputDir, prefix);
end
files = dir(fullfile(archive, 'reports', [prefix, '*.csv']));
for k = 1:numel(files)
    expected = fileread(fullfile(archive, 'reports', files(k).name));
    actual = fileread(fullfile(outputDir, 'reports', files(k).name));
    assert(strcmp(actual, expected), 'Rebuilt CSV differs: %s', files(k).name);
end
fprintf('RESPONSE_TABLE_REBUILD_PASS family=%s seeds=%d csv_files=%d\n', family, numel(seeds), numel(files));
end
