function export_results(outputDir, inputDir)
% Recompute tidy per-seed CSV and mean/SD tables from saved numerical records.
% No filtering, no fabricated per-seed data from aggregate-only legacy files.
root = setup_experiments();
if nargin < 2 || isempty(inputDir), inputDir = fullfile(root, 'results'); end
assert(nargin >= 1 && ~isempty(outputDir), 'Supply a new export directory.');
assert(~exist(outputDir, 'dir'), 'Choose a new directory; exports never overwrite.');
mkdir(outputDir);
files = matfiles(inputDir, '');
rows = {}; skipped = {};
for f = 1:numel(files)
    rel = files{f};
    x = load(fullfile(inputDir, rel));
    record = struct();
    if isfield(x, 'record') && isfield(x.record, 'summary')
        record = x.record; s = record.summary;
    elseif isfield(x, 'summary')
        s = x.summary;
    else
        skipped{end + 1} = rel; continue; %#ok<AGROW>
    end
    if ~isfield(s, 'consensusTrials') || ~isfield(s, 'trialSeeds')
        skipped{end + 1} = rel; continue; %#ok<AGROW>
    end
    parts = strsplit(strrep(rel, '\', '/'), '/');
    dataset = parts{1};
    [~, caseId] = fileparts(rel);
    caseId = regexprep(caseId, '_seed_?[0-9]+$', '');
    if isfield(record, 'case'), caseId = record.case.id; end
    nArms = size(s.consensusTrials.ospa, 2);
    for t = 1:numel(s.trialSeeds)
        for a = 1:nArms
            arm = sprintf('arm_%d', a);
            if isfield(s, 'armNames'), arm = s.armNames{a}; end
            prefix = {dataset, caseId, rel, s.trialSeeds(t), a, arm};
            for field = {'ospa', 'gospa', 'pos', 'card'}
                if isfield(s.consensusTrials, field{1})
                    value = s.consensusTrials.(field{1})(t, a);
                    assert(isfinite(value));
                    rows(end + 1, :) = [prefix, {['network_', field{1}], value}]; %#ok<AGROW>
                end
            end
            for field = {'eOspa', 'rmse', 'cardErr'}
                if isfield(s, 'localTrials') && isfield(s.localTrials, field{1})
                    values = s.localTrials.(field{1})(t, :, a);
                    values = values(~isnan(values));
                    assert(~isempty(values) && all(isfinite(values)));
                    rows(end + 1, :) = [prefix, {['local_', field{1}], mean(values)}]; %#ok<AGROW>
                end
            end
            if isfield(s, 'runtime') && isfield(s.runtime, 'filterSeconds')
                rows(end + 1, :) = [prefix, {'filter_seconds', s.runtime.filterSeconds(t, a)}]; %#ok<AGROW>
            end
        end
    end
end
fid = fopen(fullfile(outputDir, 'per_seed.csv'), 'w'); assert(fid >= 0);
fprintf(fid, 'dataset,case_id,file,seed,arm_index,arm,metric,value\n');
keys = cell(size(rows, 1), 1);
for k = 1:size(rows, 1)
    fprintf(fid, '%s,%s,%s,%d,%d,%s,%s,%.17g\n', quoted(rows{k,1}), ...
        quoted(rows{k,2}), quoted(rows{k,3}), rows{k,4}, rows{k,5}, ...
        quoted(rows{k,6}), rows{k,7}, rows{k,8});
    keys{k} = strjoin({rows{k,1}, rows{k,2}, num2str(rows{k,5}), rows{k,7}}, '|');
end
fclose(fid);
fid = fopen(fullfile(outputDir, 'means.csv'), 'w'); assert(fid >= 0);
fprintf(fid, 'dataset,case_id,arm_index,arm,metric,n,mean,sd\n');
[uniqueKeys, ~, group] = unique(keys);
for k = 1:numel(uniqueKeys)
    indices = find(group == k); first = indices(1);
    values = cell2mat(rows(indices, 8));
    seeds = cell2mat(rows(indices, 4));
    assert(numel(unique(seeds)) == numel(seeds), 'Duplicate seed in an aggregate group.');
    fprintf(fid, '%s,%s,%d,%s,%s,%d,%.17g,%.17g\n', quoted(rows{first,1}), ...
        quoted(rows{first,2}), rows{first,5}, quoted(rows{first,6}), ...
        rows{first,7}, numel(values), mean(values), std(values, 0));
end
fclose(fid);
fid = fopen(fullfile(outputDir, 'not_expanded_to_per_seed.txt'), 'w'); assert(fid >= 0);
fprintf(fid, 'Aggregate reports, certificates, or records without retained per-seed arrays:\n');
for k = 1:numel(skipped), fprintf(fid, '%s\n', skipped{k}); end
fclose(fid);
fprintf('EXPORT_COMPLETE files=%d metric_rows=%d groups=%d not_expanded=%d\n', ...
    numel(files), size(rows,1), numel(uniqueKeys), numel(skipped));
end

function files = matfiles(root, relative)
files = {}; entries = dir(fullfile(root, relative));
for k = 1:numel(entries)
    name = entries(k).name;
    if strcmp(name, '.') || strcmp(name, '..'), continue; end
    rel = fullfile(relative, name);
    if entries(k).isdir
        files = [files, matfiles(root, rel)]; %#ok<AGROW>
    elseif length(name) >= 4 && strcmp(name(end-3:end), '.mat')
        files{end + 1} = rel; %#ok<AGROW>
    end
end
files = sort(files);
end

function text = quoted(value)
text = ['"', strrep(value, '"', '""'), '"'];
end
