function test_round2_unified_collection()
% Synthetic 1,350-record fixture; no filtering or scientific conclusions.
addpath(fullfile(pwd,'RUN','GA')); design=round2UnifiedDesign();
root=tempname(); mkdir(root); cleanup=onCleanup(@() rmdir(root,'s'));
for part={'reference','trials','reports'}, mkdir(fullfile(root,part{1})); end
mkdir(fullfile(root,'reference','gospa_core_trials'));
x=load('RUN/GA/gospa_validation/gospa_core_trials/gospa_core_seed_002.mat'); fixture=x.summary;
study=struct('design',design,'sourceDigest','synthetic');
round2AtomicSave(fullfile(root,'study.mat'),study);
gate=struct('baselineHashes',{{}},'pDrop',{{}},'inputs',{{}});
for seed=2:51
    k=seed-1; summary=fixture; summary.trialSeeds=seed;
    path=fullfile(root,'reference','gospa_core_trials',sprintf('gospa_core_seed_%03d.mat',seed));
    save('-mat7-binary',path,'summary');
    gate.baselineHashes{k}=round2FileDigest(path); gate.pDrop{k}=summary.pDropBySensorTrials;
    gate.inputs{k}=sprintf('synthetic-input-%d',seed);
    for c=1:27
        item=design.cases(c); current=summary;
        current.arms=fixture.arms(item.baseArm); current.arms.adaptiveFusion=item.expectedConfig;
        current.armNames={current.arms.name}; current.inputFingerprints={gate.inputs{k}};
        for field={'ospa','gospa','pos','card'}
            current.consensusTrials.(field{1})=summary.consensusTrials.(field{1})(1,item.baseArm)+c/1000;
        end
        for field={'eOspa','hOspa','rmse','cardErr'}
            current.localTrials.(field{1})=summary.localTrials.(field{1})(1,:,item.baseArm);
        end
        current.runtime.filterSeconds=1;
        record=struct('sourceDigest','synthetic','case',item,'seed',seed,'summary',current);
        round2AtomicSave(fullfile(root,'trials',sprintf('%s_seed%03d.mat',item.id,seed)),record);
    end
end
round2AtomicSave(fullfile(root,'reference','legacy_preflight.mat'),gate);
r=summarizeRound2Unified(root); r2=summarizeRound2Unified(root); assert(isequaln(r,r2));
assert(numel(r.sensitivity)==140);
path=fullfile(root,'trials','repaired_B_seed002.mat'); x=load(path,'record'); record=x.record;
record.sourceDigest='wrong'; save('-mat7-binary',path,'record'); rejected=false;
try, summarizeRound2Unified(root); catch, rejected=true; end; assert(rejected);
delete(path); rejected=false;
try, summarizeRound2Unified(root); catch, rejected=true; end; assert(rejected);
fprintf('UNIFIED_COLLECTION_TEST_PASS synthetic_records=1350 repeat_identical=1 stale_and_missing_rejected=1\n');
end
