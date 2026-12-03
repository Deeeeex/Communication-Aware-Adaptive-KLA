# Saved results and coverage

Updated 12 October 2026. Numerical MAT/CSV/report files are copied without
changing their stored numbers. `manifest.json` records SHA-256 hashes. No
simulated truth or measurement-input arrays are distributed as input datasets;
the public experiment code generates scenarios from the stated seeds.

| Directory | Records / scope | Manuscript or response use |
| --- | --- | --- |
| `core/` | 50 one-seed MAT files, four main arms, seeds 2–51 | Main network/local comparison and GOSPA |
| `pd_weighted/` | 50 one-seed MAT files | PD-weighted main comparator |
| `reviewer_adaptations/` | 50 one-seed MAT files, two adaptations | Zheng-style and Gao-style comparison |
| `historical_mc50/` | 14 historical MAT files, plus batch manifest and synthesis | Original runtime, factor ablation, ideal and communication studies; exploratory records |
| `aa_diagnostic/` | Three retained 10-seed reports | Final AA comparison is report ending `184128`; earlier reports are development records |
| `zero_stabilization/` | 1,350 one-seed/case MAT files, 27 settings × 50 seeds, complete CSVs and protocol | Separate zero-spatial-stabilization control study |
| `stabilized_diagnostic/` | 220 one-seed/case MAT files, 22 settings × 10 seeds, complete diagnostic CSVs and protocol | Original-manuscript stabilization diagnostic; **not final N=50 evidence** |
| `stabilized_formal/` | 1,100 one-seed/case MAT files, 22 additional settings × 50 seeds; 8,400 metric rows including reused B/C; full CSVs, protocol, and acceptance receipt | Final original-stabilization sensitivity and matched FID controls; manuscript Section 6.3 and Appendix D, response Tables R1–R6 |
| `historical_cardinality/` | June 8 historical Cardinality-critical cohort | Historical replay bridge, not a new independent cohort |
| `published_tables/` | Main and reviewer comparison CSV artifacts | Retained manuscript tables |

The original-stabilization expansion completed on 12 October 2026. Existing
validated B/C baselines are reused; the 22 additional settings comprise 20
sensitivity perturbations and two missing FID/stabilization cells. Seeds 2–11
were previously completed and used during development. The formal expansion
adds seeds 12–51 under the same frozen protocol; it is not independent external
validation. All settings retain spatial EMA 0.7 and clipping 0.05. B/F use
existence stabilization (0.7, 0.05), whereas U/C use (0, 0). F/C enable FID;
B/U do not. Intervals are descriptive and unadjusted across comparisons.

## Table-to-record mapping

| Retained manuscript table | Saved evidence |
| --- | --- |
| Table 1: network comparison | `core/`, `pd_weighted/`, and `published_tables/gospa_main_table_n50.csv` |
| Table 2: local safeguards | Same core/PD records, sensor-averaged within each seed |
| Table 3: literature adaptations | `reviewer_adaptations/` plus reused core rows; combined CSV in `published_tables/` |
| Table 4: original runtime | `historical_mc50/01_tiered_main_fidfia_n50_seed1.mat` and `03_tiered_pd_fi_baselines_n50_seed1.mat` |
| Table 5: configuration progression | `historical_mc50/02_tiered_factor_ablation_n50_seed1.mat`; final Cardinality-critical row from the main cohort |
| Table 6: ideal communication | `historical_mc50/04_ideal_fidfia_n50_seed1.mat` and `14_ideal_pd_weighted_n50_seed1.mat` |
| Table 7: communication levels | Historical files `05`–`08`, two arms at each level |
| Table 8: AA diagnostic | `aa_diagnostic/AA_BALANCED_CARDINALITY_VALIDATION_N10_SEED1_20260604_184128.md` |
| Table 9: exploratory cues | Retained historical aggregate records/reports; not additional main-study confirmations |
| Tables 10–12: original-setting controls and sensitivity | `stabilized_formal/` plus reused `core/` B/C records; all seven metrics in the formal CSVs |

## Interpretation and archive boundaries

- Network metrics compare sensor estimates with each other. Local E-OSPA,
  RMSE, and cardinality error compare with generated ground truth.
- GOSPA uses the complete extracted kinematic state, `c=5`, `p=2`, `alpha=2`.
- Runtime depends on machine, software and load. Do not replace Table 4's
  within-probe denominators with runtime from the later GOSPA rerun or compute
  cross-cohort speed ratios.
- Same-seed replay and matching metric/configuration checks support baseline
  reuse. Original historical input-array hashes were not recorded for every
  baseline seed, so bitwise historical-input identity is not claimed.
- The AA reports are retained, but the original AA MAT files are unavailable
  in this release. The current AA generator/runner is supplied. Three older
  exploratory MAT files retain aggregates rather than per-seed arrays;
  `export_results` lists them rather than inventing observations.
- Some raw historical metadata contains original local file paths. Those
  paths are provenance only and are not dependencies of the public runner.
- A complete saved cohort or a passing software check is not independent
  scientific validation or a claim that every module helps every metric.
