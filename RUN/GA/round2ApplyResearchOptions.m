function [arms, options] = round2ApplyResearchOptions(arms, options)
% Strict post-construction overrides; reject typos and ambiguous multi-arm use.
assert(isstruct(options) && isscalar(options), 'Research options must be a scalar struct.');
defaults = struct('postArmOverrides', struct(), 'expectedAdaptiveFusion', [], ...
    'dryRun', false, 'inputOnly', false, 'captureInputFingerprint', false);
names = fieldnames(options);
for k = 1:numel(names)
    assert(isfield(defaults, names{k}), 'Unknown research option: %s', names{k});
    defaults.(names{k}) = options.(names{k});
end
options = defaults;
for name = {'dryRun', 'inputOnly', 'captureInputFingerprint'}
    value = options.(name{1});
    assert(isscalar(value) && (islogical(value) || isnumeric(value)) && ...
        isfinite(value) && any(value == [0, 1]), 'Invalid research flag: %s', name{1});
end
assert(~(options.dryRun && options.inputOnly), 'dryRun and inputOnly are exclusive.');
assert(isstruct(options.postArmOverrides) && isscalar(options.postArmOverrides), ...
    'postArmOverrides must be a scalar struct.');
fields = fieldnames(options.postArmOverrides);
if ~isempty(fields)
    assert(numel(arms) == 1, 'Post-arm overrides require exactly one selected arm.');
    for k = 1:numel(fields)
        name = fields{k};
        assert(isfield(arms.adaptiveFusion, name), 'Unknown adaptiveFusion field: %s', name);
        old = arms.adaptiveFusion.(name);
        value = options.postArmOverrides.(name);
        assert(isnumeric(value) || islogical(value), 'Override must be numeric/logical: %s', name);
        assert(isscalar(value) && isfinite(value), 'Override must be finite scalar: %s', name);
        if islogical(old)
            assert(any(value == [0, 1]), 'Boolean override must be 0 or 1: %s', name);
            value = logical(value);
        end
        assert(value >= 0, 'Negative override is unsupported: %s', name);
        if ~isempty(regexp(name, '(EmaAlpha|MinWeight|MinScore)$', 'once'))
            assert(value <= 1, 'Bounded override exceeds 1: %s', name);
        end
        arms.adaptiveFusion.(name) = value;
        assert(isequaln(arms.adaptiveFusion.(name), value), 'Override did not take effect: %s', name);
    end
end
if ~isempty(options.expectedAdaptiveFusion)
    assert(numel(arms) == 1 && ...
        isequaln(arms.adaptiveFusion, options.expectedAdaptiveFusion), ...
        'Effective adaptiveFusion differs from the preregistered configuration.');
end
end
