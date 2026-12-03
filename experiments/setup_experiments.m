function root = setup_experiments()
% Use the repository's single, shared implementation.
here = fileparts(mfilename('fullpath'));
root = fileparts(here);
addpath(here); addpath(root);
setPath;
addpath(fullfile(root, 'RUN', 'GA'));
addpath(fullfile(root, 'RUN', 'AA'));
assert(strcmp(which('computeAdaptiveFusionWeights'), ...
    fullfile(root, 'multisensorLmb', 'computeAdaptiveFusionWeights.m')), ...
    'Unexpected filter engine on MATLAB/Octave path.');
end
