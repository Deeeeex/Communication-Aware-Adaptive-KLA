function run_experiments(suite, seeds, outputDir, selectedIds)
% Full-length, deterministic, resumable experiments; one atomic file per seed/case.
% Example: run_experiments('paper', 2, '/tmp/my-probe', {'main'}).
% All Monte Carlo seeds in the paper are 2:51; AA uses only 2:11.
root = setup_experiments();
if nargin < 2 || isempty(seeds), seeds = 2:51; end
if nargin < 3 || isempty(outputDir), outputDir = fullfile(root, 'runs', suite); end
if nargin < 4, selectedIds = {}; end
assert(isnumeric(seeds) && isvector(seeds) && all(isfinite(seeds)) && ...
    all(seeds >= 2 & seeds == fix(seeds)) && numel(unique(seeds)) == numel(seeds), ...
    'Provide distinct integer seeds >= 2.');
if outputDir(1) ~= filesep && isempty(regexp(outputDir, '^[A-Za-z]:', 'once'))
    outputDir = fullfile(pwd, outputDir);
end
% Prevent accidental modifications of the published evidence or frozen engine.
assert(isempty(strfind(strrep(outputDir, '\', '/'), '/results/')) && ...
       ~strcmp(outputDir, fullfile(root, 'results')) && ...
       isempty(strfind(strrep(outputDir, '\', '/'), '/engine/')), ...
       'Use a separate runs/output directory.');
cases = experiment_cases(suite);
if ~isempty(selectedIds)
    if ischar(selectedIds), selectedIds = {selectedIds}; end
    assert(all(ismember(selectedIds, {cases.id})), 'Unknown case id.');
    cases = cases(ismember({cases.id}, selectedIds));
end
assert(~isempty(cases));
if ~exist(outputDir, 'dir'), mkdir(outputDir); end
trialDir = fullfile(outputDir, 'trials');
if ~exist(trialDir, 'dir'), mkdir(trialDir); end
lockDir = fullfile(outputDir, 'runner.lock');
if exist('OCTAVE_VERSION', 'builtin')
    [status, message] = mkdir(lockDir);
    assert(status == 1 && isempty(message), 'Output locked; check the running process before resuming.');
else
    assert(java.io.File(lockDir).mkdir(), 'Output locked; check the running process before resuming.');
end
unlock = onCleanup(@() rmdir(lockDir)); %#ok<NASGU>
oldDirectory = pwd;
restoreDirectory = onCleanup(@() cd(oldDirectory)); %#ok<NASGU>
sourceDigest = experiment_source_digest();
completed = 0;
for seed = reshape(seeds, 1, [])
    for k = 1:numel(cases)
        item = cases(k);
        if strcmp(item.runner, 'aa') && seed > 11, continue; end
        path = fullfile(trialDir, sprintf('%s_seed%03d.mat', item.id, seed));
        if exist(path, 'file')
            saved = load(path, 'record');
            validate(saved.record, suite, item, seed, sourceDigest);
            fprintf('REPRO_SKIP %s seed=%d\n', item.id, seed);
        else
            assert(strcmp(sourceDigest, experiment_source_digest()), 'Code changed during run.');
            fprintf('REPRO_START %s seed=%d\n', item.id, seed);
            record = struct('suite', suite, 'case', item, 'seed', seed, ...
                'sourceDigest', sourceDigest, 'startedAt', datestr(now, 31));
            record.summary = execute(item, seed);
            record.completedAt = datestr(now, 31);
            validate(record, suite, item, seed, sourceDigest);
            assert(strcmp(sourceDigest, experiment_source_digest()), 'Code changed during run.');
            round2AtomicSave(path, record);
            fprintf('REPRO_COMPLETE %s seed=%d\n', item.id, seed);
        end
        completed = completed + 1;
    end
end
% Certificates are per requested seed/case set; a one-seed smoke is not N=50.
scope = struct('suite', suite, 'seeds', seeds, 'caseIds', {{cases.id}});
scopeHash = round2Digest(jsonencode(scope));
gate = fullfile(outputDir, ['complete_', scopeHash(1:16), '.mat']);
if ~exist(gate, 'file')
    round2AtomicSave(gate, struct('scope', scope, 'sourceDigest', sourceDigest, ...
        'records', completed, 'completedAt', datestr(now, 31)));
end
fprintf('REPRO_REQUEST_COMPLETE records=%d certificate=%s\n', completed, gate);
end

function summary = execute(item, seed)
switch item.runner
    case 'ga'
        options = struct('postArmOverrides', item.overrides, 'captureInputFingerprint', true);
        [~, summary] = runMultisensorFilters_formation_4plus4_TieredLinkAblation( ...
            1, seed - 1, true, item.comm, false, item.mode, struct(), item.arms, options);
    case 'aa'
        controls = struct('saveMat', false, 'saveCheckpoints', false);
        [~, summary] = runAaBalancedCardinalityValidation(1, seed - 1, true, controls, struct(), false, []);
    otherwise
        error('Unknown runner.');
end
end

function validate(record, suite, item, seed, sourceDigest)
assert(strcmp(record.suite, suite) && isequaln(record.case, item) && record.seed == seed);
assert(strcmp(record.sourceDigest, sourceDigest), 'Cached result belongs to another code version.');
s = record.summary;
if isfield(s, 'trialSeeds')
    assert(isequal(s.trialSeeds, seed), 'Recorded seed differs.');
end
if strcmp(item.runner, 'ga')
    assert(isequaln({s.arms.adaptiveFusion}, item.expectedConfigs), 'Effective configuration differs.');
    assert(numel(s.inputFingerprints) == 1 && numel(s.inputFingerprints{1}) == 64);
end
if isfield(s, 'consensusTrials')
    for name = {'ospa', 'pos', 'card'}
        values = s.consensusTrials.(name{1});
        assert(all(isfinite(values(:))), 'Non-finite consensus metric.');
    end
    if isfield(s.consensusTrials, 'gospa')
        assert(all(isfinite(s.consensusTrials.gospa(:))));
    end
else
    % Some historical appendix runners retain aggregate fields only. A new
    % wrapper checkpoint still records its actual single-seed scope; it must
    % not be misrepresented as the historical per-seed raw cohort.
    assert(isfield(s, 'consensus') && isstruct(s.consensus));
    values = struct2cell(s.consensus);
    assert(all(cellfun(@(v) isnumeric(v) && all(isfinite(v(:))), values)));
end
end
