function cases = experiment_cases(suite)
% Explicit, portable experiment definitions. Seeds are supplied separately.
% 'paper' covers the main, ablation, ideal, communication and reviewer studies.
% 'stable' is the original-manuscript stabilization sensitivity/factorial study.
% 'zero' preserves the separate zero-spatial-stabilization study, NOT paper B/C.
setup_experiments();
cases = struct('id', {}, 'runner', {}, 'mode', {}, 'arms', {}, ...
    'comm', {}, 'overrides', {}, 'expectedConfigs', {});
switch suite
    case 'paper'
        cases = ga(cases, 'main', 'fidFiaExistenceRefinement', 1:4, struct(), struct());
        cases = ga(cases, 'pd_weighted', 'fiWeightedGa', 2, struct(), struct());
        cases = ga(cases, 'factor_ablation', 'structureAware', [], struct(), struct());
        cases = ga(cases, 'ideal_main', 'fidFiaExistenceRefinement', 1:4, communication(0), struct());
        cases = ga(cases, 'ideal_pd_weighted', 'fiWeightedGa', 2, communication(0), struct());
        for level = 0:3
            cases = ga(cases, sprintf('communication_%d', level), ...
                'structureAware', [1 5], communication(level), struct());
        end
        cases = ga(cases, 'reviewer_adaptations', 'reviewerBaselines', [2 3], struct(), struct());
    case 'stable'
        design = round2StudyDesign();
        cases = ga(cases, 'reference_B', design.mode, 3, struct(), struct());
        cases = ga(cases, 'reference_C', design.mode, 4, struct(), struct());
        for k = 1:numel(design.cases)
            item = design.cases(k);
            cases = ga(cases, item.id, design.mode, item.baseArm, struct(), item.overrides);
            assert(isequaln(cases(end).expectedConfigs{1}, item.expectedConfig));
        end
    case 'zero'
        design = round2UnifiedDesign();
        for k = 1:numel(design.cases)
            item = design.cases(k);
            cases = ga(cases, item.id, design.mode, item.baseArm, struct(), item.overrides);
            assert(isequaln(cases(end).expectedConfigs{1}, item.expectedConfig));
        end
    case 'appendix'
        cases(end + 1) = struct('id', 'aa', 'runner', 'aa', ...
            'mode', '', 'arms', [], 'comm', struct(), 'overrides', struct(), ...
            'expectedConfigs', {{}});
    otherwise
        error('Unknown suite. Choose paper, stable, zero, or appendix.');
end
end

function cases = ga(cases, id, mode, arms, comm, overrides)
[~, dry] = runMultisensorFilters_formation_4plus4_TieredLinkAblation( ...
    1, 1, true, comm, false, mode, struct(), arms, ...
    struct('dryRun', true, 'postArmOverrides', overrides));
cases(end + 1) = struct('id', id, 'runner', 'ga', 'mode', mode, ...
    'arms', arms, 'comm', comm, 'overrides', overrides, ...
    'expectedConfigs', {{dry.arms.adaptiveFusion}});
end

function cfg = communication(level)
cfg = struct('level', level, 'globalMaxMeasurementsPerStep', 80, ...
    'pDrop', 0.2, 'pDropLevels', [0 .1 .2 .5], ...
    'pDropLevelCounts', [1 4 1 2], 'maxOutageNodes', double(level == 3));
if level < 2
    cfg.pDrop = 0; cfg.pDropBySensor = zeros(1, 8);
    cfg.pDropLevels = []; cfg.pDropLevelCounts = [];
end
if level == 0, cfg.globalMaxMeasurementsPerStep = inf; end
end
