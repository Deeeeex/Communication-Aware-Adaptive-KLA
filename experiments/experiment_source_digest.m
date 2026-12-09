function value = experiment_source_digest()
% A checkpoint is reusable only with the same public runner and engine.
here = fileparts(fileparts(mfilename('fullpath')));
dirs = {'experiments', 'experiments/archived_analysis', '', 'common', 'lmb', 'lmbm', ...
    'marginalEvalulations', 'trials', 'multisensorLmb', 'multisensorLmbm', ...
    'RUN/GA', 'RUN/AA', 'examples', 'analysis', 'tests'};
entries = {};
for d = 1:numel(dirs)
    files = dir(fullfile(here, dirs{d}, '*.m'));
    for k = 1:numel(files)
        rel = strrep(fullfile(dirs{d}, files(k).name), '\', '/');
        entries{end + 1} = [rel, ':', round2Digest(fileread(fullfile(here, rel)))]; %#ok<AGROW>
    end
end
value = round2Digest(strjoin(sort(entries), sprintf('\n')));
end
