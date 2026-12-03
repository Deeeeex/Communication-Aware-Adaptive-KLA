function report=summarizeRound2Unified(outputDir)
x=load(fullfile(outputDir,'study.mat'),'record'); study=x.record; design=study.design;
x=load(fullfile(outputDir,'reference','legacy_preflight.mat'),'record'); gate=x.record;
files=dir(fullfile(outputDir,'trials','*.mat')); assert(numel(files)==1350,'Incomplete or unexpected cohort.');
assert(isempty(dir(fullfile(outputDir,'trials','*.partial*'))),'Incomplete atomic record.');
metrics=zeros(50,27,7); legacy=zeros(50,2,7);
for seed=design.seeds
    k=seed-1; path=fullfile(outputDir,'reference','gospa_core_trials',sprintf('gospa_core_seed_%03d.mat',seed));
    assert(strcmp(round2FileDigest(path),gate.baselineHashes{k})); x=load(path,'summary'); old=x.summary;
    assert(isequal(old.trialSeeds,seed) && isequaln(old.arms,design.legacyBaseline.arms));
    for a=1:2, legacy(k,a,:)=round2MetricVector(old,a+2); end
    for c=1:27
        item=design.cases(c); path=fullfile(outputDir,'trials',sprintf('%s_seed%03d.mat',item.id,seed));
        x=load(path,'record'); r=x.record;
        assert(strcmp(r.sourceDigest,study.sourceDigest) && r.seed==seed && isequaln(r.case,item));
        round2ValidateSummary(r.summary,seed,{item.expectedConfig},design.legacyBaseline.commConfig,gate.pDrop{k},gate.inputs{k});
        metrics(k,c,:)=round2MetricVector(r.summary,1);
    end
end
report=round2UnifiedAnalyze(metrics,legacy,design); report.sourceDigest=study.sourceDigest;
prefix=fullfile(outputDir,'reports','formal');
text=sprintf('seed,case_id,source,metric,value\n');
for k=1:50
    for m=1:7
        for c=1:27
            text=[text,sprintf('%d,%s,new_repaired_cohort,%s,%.12g\n',design.seeds(k),report.caseIds{c},report.metricNames{m},metrics(k,c,m))]; %#ok<AGROW>
        end
        for a=1:2
            labels={'legacy_B','legacy_C'};
            text=[text,sprintf('%d,%s,legacy_bridge_only,%s,%.12g\n',design.seeds(k),labels{a},report.metricNames{m},legacy(k,a,m))]; %#ok<AGROW>
        end
    end
end
round2WriteTextOnce([prefix,'_per_seed.csv'],text);
text=sprintf('case_id,reference_id,parameter,value,metric,n,mean,sd,reference_mean,paired_delta,ci95_low,ci95_high\n');
for k=1:numel(report.sensitivity)
    r=report.sensitivity(k);
    text=[text,sprintf('%s,%s,%s,%.12g,%s,%d,%.12g,%.12g,%.12g,%.12g,%.12g,%.12g\n', ...
        r.caseId,r.referenceId,r.parameter,r.value,r.metric,r.n,r.mean,r.sd,r.referenceMean,r.delta,r.ci95)]; %#ok<AGROW>
end
round2WriteTextOnce([prefix,'_sensitivity.csv'],text);
text=sprintf('contrast,metric,n,paired_delta,sd,ci95_low,ci95_high\n');
for c=1:numel(report.contrastNames)
    for m=1:7
        stats=round2PairedStats(report.contrasts(:,c,m));
        text=[text,sprintf('%s,%s,%d,%.12g,%.12g,%.12g,%.12g\n',report.contrastNames{c}, ...
            report.metricNames{m},stats.n,stats.mean,stats.sd,stats.ci95)]; %#ok<AGROW>
    end
end
round2WriteTextOnce([prefix,'_contrasts.csv'],text);
path=[prefix,'_summary.mat'];
if exist(path,'file')==2, x=load(path,'record'); assert(isequaln(x.record,report));
else, round2AtomicSave(path,report); end
fprintf('UNIFIED_REPORTS_WRITTEN seeds=50 cases=27 seven_metrics=1\n');
end
