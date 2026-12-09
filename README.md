# Communication-aware adaptive KLA for distributed multi-object tracking

Research code and archived experiments for **[Communication-aware adaptive weights for consensus-oriented distributed KLA-based LMB fusion](https://doi.org/10.1016/j.inffus.2026.104907)** by Hao Lang, Jinhao Chen, and Tianyu Wo. Published in *Information Fusion*, Volume 139, Part B (March 2027), Article 104907.

## Method

When neighboring sensors exchange tracking estimates over unreliable links, the best neighbor for estimating an object's position need not be the best neighbor for deciding whether it exists. This MATLAB/Octave implementation assigns separate weights to the spatial density and existence probability of each labeled multi-Bernoulli (LMB) component during geometric-average fusion.

**Balanced mode** uses posterior uncertainty and communication quality to keep fusion costs low. **Cardinality-critical mode** adds a Fisher-information cue to the existence update. In the eight-sensor packet-loss experiment, the latter improves agreement about the number of objects, but costs more to run and has higher local position RMSE than Balanced mode. The experiments report disagreement *between sensors* separately from tracking error *against ground truth*.

## Quick start

Clone this repository and start MATLAB or GNU Octave in its root directory. The scenarios are generated from seeds; no external dataset is required.

```matlab
run_paper_v5('check-native')                    % Check configurations and repeatability
run_paper_v5('stable', 2, {'reference_B'})      % One 100-step Balanced trial
```

New records are written to `runs/matlab/` or `runs/octave/`, separately from the archived results. MATLAB R2024a and GNU Octave 11.1.0 were tested. For an exact check of the archived seed-2 input fingerprint, run `run_paper_v5('check')` in Octave 11.1.0. MATLAB can reproduce its own seeded inputs, but they differ from the historical Octave inputs.

## Reproducing the experiments

| Experiment | Command | Archived evidence |
| --- | --- | --- |
| Main comparison, literature baselines, ablations, and communication conditions | `run_paper_v5('paper', 2:51)` | [Main tables](results/published_tables/), [historical comparisons and timings](results/historical_mc50/) |
| Matched controls and parameter sensitivity (Appendix D) | `run_paper_v5('stable', 2:51)` | [50-seed study](results/stabilized_formal/) |
| Arithmetic-average LMB diagnostic (Appendix B) | `run_paper_v5('appendix', 2:11)` | [10-seed diagnostic reports](results/aa_diagnostic/) |

To inspect the results without rerunning the filters, start with the [results index](results/README.md). It identifies the records behind each comparison and notes where only aggregate results survive. The formal matched-control results correspond to Table 10 and the text of Appendix D; the archive index retains the earlier “Tables 10–12” numbering. Run `python3 experiments/verify_release.py` to check file hashes and record counts. The [experiment guide](experiments/README.md) explains how to rebuild the numerical summaries from the archived records.

## Implementation and license

| Directory | Contents |
| --- | --- |
| [examples/](examples/) | Single-sensor, multi-sensor and mobile-sensor demos |
| [analysis/](analysis/) | Performance comparisons and plotting scripts |
| [tests/](tests/) | Unit checks and historical regression scripts; some historical tests require intermediate files |
| [experiments/](experiments/) and [RUN/](RUN/) | Paper configurations and reproducible runners; scenario implementations grouped by fusion method |
| [common/](common/), [multisensorLmb/](multisensorLmb/) | Shared simulation utilities and the distributed LMB filter |
| [results/](results/) | Archived numerical results (new runs are written separately) |

For demos, analysis and tests, start in the repository root and run `setPath` once, then call the script by name (for example, `test_structure_aware_consistency`). The paper entry point `run_paper_v5` sets its own paths. Checkpoints from before the script reorganization have a different source digest: keep them, and use a new output directory with `run_experiments` when rerunning those cases (see the [experiment guide](experiments/README.md)).

The [experiment configurations](experiments/experiment_cases.m) use the same [adaptive weighting function](multisensorLmb/computeAdaptiveFusionWeights.m) and [geometric-average merger](multisensorLmb/gaLmbTrackMerging.m) as the rest of the project. The code is distributed under the [MIT License](LICENSE); see [NOTICE.md](NOTICE.md) for its relationship to the original multi-sensor LMB implementation.

## Citation

If you use this implementation or its archived results, please cite the journal article:

```bibtex
@article{Lang2027AdaptiveKLA,
  author  = {Lang, Hao and Chen, Jinhao and Wo, Tianyu},
  title   = {Communication-aware adaptive weights for consensus-oriented distributed {KLA}-based {LMB} fusion},
  journal = {Information Fusion},
  volume  = {139},
  pages   = {104907},
  year    = {2027},
  doi     = {10.1016/j.inffus.2026.104907}
}
```
