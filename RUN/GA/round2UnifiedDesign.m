function design = round2UnifiedDesign()
% Version-2 formal protocol: current INFFUS inputs, repaired zero stabilization.
legacy = round2StudyDesign();
design.version = 2; design.mode = legacy.mode; design.seeds = 2:51;
design.legacyBaseline = legacy.baseline;
design.metric = legacy.metric;
zero = struct('emaAlpha',0,'minWeight',0,'spatialEmaAlpha',0, ...
    'existenceEmaAlpha',0,'spatialMinWeight',0,'existenceMinWeight',0);
design.cases = struct('id',{},'kind',{},'baseArm',{},'parameter',{}, ...
    'value',{},'referenceId',{},'overrides',{},'expectedConfig',{});
design = add(design,'repaired_B','reference',3,'none',0,'',zero);
design = add(design,'repaired_C','reference',4,'none',0,'',zero);
on = zero; on.existenceEmaAlpha=0.7; on.existenceMinWeight=0.05;
design = add(design,'factor_B_on','factorial',3,'existenceStabilization',1,'repaired_B',on);
design = add(design,'factor_C_on','factorial',4,'existenceStabilization',1,'repaired_C',on);
for k = 3:22
    old=legacy.cases(k); change=zero;
    fields=fieldnames(old.overrides);
    for f=1:numel(fields), change.(fields{f})=old.overrides.(fields{f}); end
    reference='repaired_B'; if old.baseArm==4, reference='repaired_C'; end
    design=add(design,old.id,'sensitivity',old.baseArm,old.parameter,old.value,reference,change);
end
% Three nested controls: each adjacent transition activates only one flag.
change=zero; change.useExistenceConfidence=false;
change.useDecoupledKla=false; change.useStructureAwareKla=false;
design=add(design,'component_cov_link','component',3,'none',0,'',change);
change.useExistenceConfidence=true;
design=add(design,'component_shared','component',3,'none',0,'component_cov_link',change);
change.useDecoupledKla=true;
design=add(design,'component_decoupled','component',3,'none',0,'component_shared',change);
design.smokeIds={'repaired_B','repaired_C','sens_03_2','component_cov_link'};
design.laneEvenSeeds=2:2:50; design.laneOddSeeds=3:2:51;
design.inference=['All prespecified cases and seven metrics. Paired seed is the unit; ' ...
    'descriptive unadjusted t intervals, no post hoc superiority selection. ' ...
    'Historical legacy B/C used only for matched-version bridge, never as repaired references. ' ...
    'No cross-cohort runtime ratio. New settings must not be renamed old-cohort results.'];
end

function design=add(design,id,kind,arm,parameter,value,reference,overrides)
expected=design.legacyBaseline.arms(arm).adaptiveFusion;
fields=fieldnames(overrides);
for k=1:numel(fields), expected.(fields{k})=overrides.(fields{k}); end
[~,dry]=runMultisensorFilters_formation_4plus4_TieredLinkAblation( ...
    1,1,true,struct(),false,design.mode,struct(),arm, ...
    struct('postArmOverrides',overrides,'expectedAdaptiveFusion',expected,'dryRun',true));
assert(isequaln(dry.arms.adaptiveFusion,expected));
assert(expected.spatialEmaAlpha==0 && expected.spatialMinWeight==0);
design.cases(end+1)=struct('id',id,'kind',kind,'baseArm',arm, ...
    'parameter',parameter,'value',value,'referenceId',reference, ...
    'overrides',overrides,'expectedConfig',expected);
end
