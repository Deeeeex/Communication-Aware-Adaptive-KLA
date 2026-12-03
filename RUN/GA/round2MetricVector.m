function [values, names] = round2MetricVector(summary, armIdx)
% One seed is one observation. Never count sensors/time steps as replicates.
names = {'network_ospa', 'network_gospa', 'network_localization', ...
    'network_cardinality', 'local_eospa', 'local_rmse', 'local_carderr'};
values = [summary.consensusTrials.ospa(1, armIdx), ...
    summary.consensusTrials.gospa(1, armIdx), ...
    summary.consensusTrials.pos(1, armIdx), ...
    summary.consensusTrials.card(1, armIdx)];
for field = {'eOspa', 'rmse', 'cardErr'}
    data = summary.localTrials.(field{1})(1, :, armIdx);
    assert(all(isfinite(data(:))), 'Non-finite per-sensor metric: %s', field{1});
    values(end + 1) = mean(data(:)); %#ok<AGROW>
end
assert(all(isfinite(values)), 'Non-finite seed-level metric.');
end
