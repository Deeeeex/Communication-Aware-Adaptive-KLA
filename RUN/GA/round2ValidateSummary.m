function round2ValidateSummary(summary, trialSeed, configs, commConfig, pDrop, inputHash)
assert(isequal(summary.trialSeeds, trialSeed), 'Trial seed mismatch.');
assert(isequaln(summary.commConfig, commConfig), 'Communication configuration mismatch.');
assert(isequaln(summary.pDropBySensorTrials, pDrop), 'Packet-drop realization mismatch.');
assert(numel(summary.arms) == numel(configs), 'Unexpected arm count.');
for k = 1:numel(configs)
    assert(isequaln(summary.arms(k).adaptiveFusion, configs{k}), 'Effective config mismatch.');
    assert(strcmp(summary.armNames{k}, summary.arms(k).name), 'Arm name mismatch.');
    round2MetricVector(summary, k);
end
assert(all(isfinite(summary.runtime.filterSeconds(:))) && ...
    all(summary.runtime.filterSeconds(:) > 0), 'Invalid runtime.');
if nargin >= 6 && ~isempty(inputHash)
    assert(isequal(summary.inputFingerprints, {inputHash}), 'Actual-input fingerprint mismatch.');
end
end
