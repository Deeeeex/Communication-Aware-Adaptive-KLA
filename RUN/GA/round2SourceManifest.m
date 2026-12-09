function manifest = round2SourceManifest(root)
% Hash every M-file in the bounded runtime scope, including the study harness.
dirs = {'', 'common', 'lmb', 'lmbm', 'marginalEvalulations', 'trials', ...
    'multisensorLmb', 'multisensorLmbm', fullfile('RUN', 'GA'), 'examples', 'analysis', 'tests'};
manifest = struct('path', {}, 'sha256', {});
for d = 1:numel(dirs)
    files = dir(fullfile(root, dirs{d}, '*.m'));
    for k = 1:numel(files)
        path = fullfile(dirs{d}, files(k).name);
        manifest(end + 1) = struct('path', path, ...
            'sha256', round2Digest(fileread(fullfile(root, path)))); %#ok<AGROW>
    end
end
[~, order] = sort({manifest.path});
manifest = manifest(order);
end
