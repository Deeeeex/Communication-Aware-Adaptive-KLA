function test_round2_unified()
addpath(fullfile(pwd,'RUN','GA')); design=round2UnifiedDesign();
assert(numel(design.cases)==27 && numel(unique({design.cases.id}))==27);
assert(isequal(sort([design.laneEvenSeeds,design.laneOddSeeds]),design.seeds));
assert(isempty(intersect(design.laneEvenSeeds,design.laneOddSeeds)));
zero={'emaAlpha','minWeight','spatialEmaAlpha','existenceEmaAlpha','spatialMinWeight','existenceMinWeight'};
for k=1:27
    cfg=design.cases(k).expectedConfig;
    for f=1:numel(zero)
        if any(k==[3,4]) && any(strcmp(zero{f},{'existenceEmaAlpha','existenceMinWeight'})), continue; end
        assert(cfg.(zero{f})==0);
    end
    base=design.legacyBaseline.arms(design.cases(k).baseArm).adaptiveFusion;
    overrides=fieldnames(design.cases(k).overrides);
    for f=1:numel(overrides), base.(overrides{f})=design.cases(k).overrides.(overrides{f}); end
    assert(isequaln(cfg,base));
end
assert(~design.cases(1).expectedConfig.useFidFiaExistence && design.cases(2).expectedConfig.useFidFiaExistence);
assert(design.cases(3).expectedConfig.existenceEmaAlpha==0.7 && design.cases(3).expectedConfig.existenceMinWeight==0.05);
assertSingleChange(design.cases(25).expectedConfig,design.cases(26).expectedConfig,'useExistenceConfidence');
assertSingleChange(design.cases(26).expectedConfig,design.cases(27).expectedConfig,'useDecoupledKla');
assertSingleChange(design.cases(27).expectedConfig,design.cases(1).expectedConfig,'useStructureAwareKla');
legacyDesign=round2StudyDesign();
for k=1:20
    a=design.cases(k+4); b=legacyDesign.cases(k+2);
    assert(strcmp(a.id,b.id) && strcmp(a.parameter,b.parameter) && a.value==b.value);
    ref=design.cases(1).expectedConfig; if a.baseArm==4, ref=design.cases(2).expectedConfig; end
    assertSingleChange(ref,a.expectedConfig,a.parameter);
end
metrics=reshape(1:(50*27*7),50,27,7)/1000;
legacy=reshape(1:(50*2*7),50,2,7)/1000;
r=round2UnifiedAnalyze(metrics,legacy,design);
assert(numel(r.sensitivity)==140 && isequal(size(r.contrasts),[50,12,7]));
assert(max(abs(reshape(r.contrasts(:,1,:)-(metrics(:,2,:)-metrics(:,1,:)),[],1)))<1e-12);
assert(max(abs(reshape(r.contrasts(:,10,:)-(metrics(:,1,:)-metrics(:,27,:)),[],1)))<1e-12);
bad=metrics; bad(1)=NaN; rejected=false;
try, round2UnifiedAnalyze(bad,legacy,design); catch, rejected=true; end
assert(rejected);
path=[tempname(),'.csv']; cleanup=onCleanup(@() delete(path));
round2WriteTextOnce(path,'one'); round2WriteTextOnce(path,'one'); rejected=false;
try, round2WriteTextOnce(path,'two'); catch, rejected=true; end
assert(rejected);
fprintf('UNIFIED_TESTS_PASS cases=27 zero_stabilization=1 nested_controls=1 analysis=1\n');
end

function assertSingleChange(a,b,expected)
fields=fieldnames(a); changed={};
for k=1:numel(fields), if ~isequaln(a.(fields{k}),b.(fields{k})), changed{end+1}=fields{k}; end; end
assert(isequal(changed,{expected}));
end
