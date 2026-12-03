function report = summarizeRound2Study(outputDir, phase)
% Refuses incomplete cohorts. Generates all comparisons from one saved tensor.
assert(any(strcmp(phase, {'diagnostic', 'formal'})));
saved = load(fullfile(outputDir, 'study.mat'), 'record'); study = saved.record;
loaded = load(fullfile(outputDir, 'gates', 'preflight.mat'), 'record'); gate = loaded.record;
assert(strcmp(gate.sourceDigest, study.sourceDigest), 'Preflight source mismatch.');
design = study.design;
if strcmp(phase, 'formal'), seeds = design.formalSeeds; else, seeds = design.diagnosticSeeds; end
n = numel(seeds); count = numel(design.cases);
metrics = zeros(n, count, 7);
baseline = zeros(n, 2, 7);
for k = 1:n
    seed = seeds(k);
    oldPath = fullfile(outputDir, 'source', 'RUN', 'GA', 'gospa_validation', ...
        'gospa_core_trials', sprintf('gospa_core_seed_%03d.mat', seed));
    old = load(oldPath, 'summary');
    assert(strcmp(round2FileDigest(oldPath), gate.baselineHashes{seed - 1}), 'Historical baseline hash mismatch.');
    assert(isequal(old.summary.trialSeeds, seed) && ...
        isequaln(old.summary.arms, design.baseline.arms), 'Historical baseline seed/config mismatch.');
    for a = 1:2
        [baseline(k, a, :), names] = round2MetricVector(old.summary, a + 2);
    end
    for c = 1:count
        item = design.cases(c);
        path = fullfile(outputDir, 'trials', sprintf('%s_seed%03d.mat', item.id, seed));
        assert(exist(path, 'file') == 2, 'Incomplete cohort; missing %s', path);
        loaded = load(path, 'record'); record = loaded.record;
        assert(strcmp(record.sourceDigest, study.sourceDigest) && record.seed == seed && ...
            isequaln(record.case, item), 'Stale source/seed/config in %s', path);
        round2ValidateSummary(record.summary, seed, {item.expectedConfig}, ...
            design.baseline.commConfig, gate.pDrop{seed - 1}, gate.inputs{seed - 1});
        metrics(k, c, :) = round2MetricVector(record.summary, 1);
    end
end
report = struct('phase', phase, 'sourceDigest', study.sourceDigest, ...
    'seeds', seeds, 'metricNames', {names}, 'caseIds', {{design.cases.id}}, ...
    'metrics', metrics, 'baseline', baseline, 'inference', design.inference);
report.factorialContrastNames = [design.factorialContrasts, ...
    {'FID_main_effect', 'stabilization_off_main_effect'}];
report.factorialContrasts = zeros(n, 7, 7);
for m = 1:7
    B = baseline(:, 1, m); C = baseline(:, 2, m);
    U = metrics(:, 1, m); F = metrics(:, 2, m);
    report.factorialContrasts(:, :, m) = [F-B, C-U, U-B, C-F, C-U-F+B, ...
        ((F-B)+(C-U))/2, ((U-B)+(C-F))/2];
end
prefix = fullfile(outputDir, 'reports', phase);
writePerSeed([prefix, '_per_seed.csv'], report);
fid = fopen([prefix, '_sensitivity.csv'], 'w'); assert(fid >= 0);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, 'case_id,base_arm,parameter,value,metric,n,mean,sd,baseline_mean,paired_delta,paired_ci95_low,paired_ci95_high\n');
for c = 3:count
    item = design.cases(c);
    for m = 1:7
        current = metrics(:, c, m);
        reference = baseline(:, item.baseArm - 2, m);
        stats = round2PairedStats(current - reference);
        fprintf(fid, '%s,%d,%s,%.12g,%s,%d,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g\n', ...
            item.id, item.baseArm, item.parameter, item.value, names{m}, n, ...
            mean(current), std(current), mean(reference), stats.mean, stats.ci95);
    end
end
clear cleanup;
fid = fopen([prefix, '_factorial.csv'], 'w'); assert(fid >= 0);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, 'contrast,metric,n,paired_delta,sd,ci95_low,ci95_high\n');
for c = 1:7
    for m = 1:7
        stats = round2PairedStats(report.factorialContrasts(:, c, m));
        fprintf(fid, '%s,%s,%d,%.12g,%.12g,%.12g,%.12g\n', ...
            report.factorialContrastNames{c}, names{m}, n, stats.mean, stats.sd, stats.ci95);
    end
end
clear cleanup;
reportPath = [prefix, '_summary.mat'];
if exist(reportPath, 'file')
    loaded = load(reportPath, 'record');
    assert(isequaln(loaded.record, report), 'Existing aggregate mismatch.');
else
    round2AtomicSave(reportPath, report);
end
fprintf('ROUND2_REPORTS_WRITTEN phase=%s N=%d complete_cases=%d\n', phase, n, count);
end

function writePerSeed(path, report)
fid = fopen(path, 'w'); assert(fid >= 0); cleanup = onCleanup(@() fclose(fid));
fprintf(fid, 'seed,case_id,source,metric,value\n');
for k = 1:numel(report.seeds)
    for m = 1:7
        for a = 1:2
            labels = {'baseline_B', 'baseline_C'};
            fprintf(fid, '%d,%s,historical_reuse,%s,%.12g\n', report.seeds(k), ...
                labels{a}, report.metricNames{m}, report.baseline(k, a, m));
        end
        for c = 1:numel(report.caseIds)
            fprintf(fid, '%d,%s,new_run,%s,%.12g\n', report.seeds(k), ...
                report.caseIds{c}, report.metricNames{m}, report.metrics(k, c, m));
        end
    end
end
end
