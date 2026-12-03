function summary = inspect_scenario(seed, commOverrides)
% Generate the simulation and communication realization without filtering.
% The generator lives in common/generateMultisensorGroundTruth.m and
% RUN/GA/runMultisensorFilters_formation_4plus4_TieredLinkAblation.m.
% No recorded measurement/truth inputs are downloaded or required.
setup_experiments();
if nargin < 1, seed = 2; end
if nargin < 2, commOverrides = struct(); end
assert(isscalar(seed) && isfinite(seed) && seed >= 2 && seed == fix(seed));
[~, summary] = runMultisensorFilters_formation_4plus4_TieredLinkAblation( ...
    1, seed - 1, true, commOverrides, false, 'fidFiaExistenceRefinement', ...
    struct(), 3, struct('inputOnly', true));
end
