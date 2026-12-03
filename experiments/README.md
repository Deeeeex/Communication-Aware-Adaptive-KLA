# Reproducing the experiments

This directory supplies the complete simulation/filter/metric path for the
retained GA-LMB study, its AA diagnostic, and the two additional control studies.
It generates synthetic inputs locally; no measurement/truth input archive is
required. The runner uses the filters, scenario models and GA/AA routines in the repository root.

## Requirements and fast checks

GNU Octave 11.1.0 was used for the release checks. MATLAB R2024a also runs the Balanced smoke test; its random inputs differ from the historical Octave cohort. The source includes a
Poisson-sampling fallback. No downloaded dataset or MEX binary is needed.
Start in the repository root.

From the repository root:

```sh
python3 experiments/verify_release.py
octave -qf --eval "addpath(fullfile(pwd,'experiments')); test_experiments"
```

`test_experiments` checks effective configurations, deterministic input
generation, agreement with an archived seed-2 input fingerprint, and the
original-manuscript B/C settings. It does not run the 50-seed filters.

## Inputs and seeds

The scenario is generated in
`RUN/GA/runMultisensorFilters_formation_4plus4_TieredLinkAblation.m`
(sensor/target configuration and per-trial loop), with
`common/generateMultisensorGroundTruth.m` and
`common/applyCommunicationModel.m`. There are eight moving sensors,
ten staggered targets, and 100 time steps. The default communication study
uses a bandwidth cap and heterogeneous packet loss.

```matlab
addpath(fullfile(pwd, 'experiments'));
scenario = inspect_scenario(2);  % generate inputs, return configuration/hash
disp(scenario.inputFingerprints);
```

For a trial seed `s`, the underlying one-trial call uses `baseSeed = s - 1`;
its internal call is `rng(baseSeed + trial)`. The main cohort is seeds `2:51`.
All selected arms within a trial receive the same generated truth,
measurements, trajectories, and communication realization. New public-run
records retain a SHA-256 fingerprint of those actual generated inputs, not
just the seed. Cross-version/platform bitwise identity is not promised:
random-number, JSON, and floating-point implementations can differ.

## Run a selected experiment

Start with one full-length Balanced trial:

```sh
octave -qf --eval "addpath(fullfile(pwd,'experiments')); run_experiments('stable',2,fullfile(pwd,'runs','smoke'),{'reference_B'})"
```

Then choose a suite explicitly. The following calls are long runs:

```matlab
run_experiments('paper', 2:51, fullfile(pwd, 'runs', 'paper'));
run_experiments('stable', 2:51, fullfile(pwd, 'runs', 'stable'));
run_experiments('zero', 2:51, fullfile(pwd, 'runs', 'zero'));
run_experiments('appendix', 2:11, fullfile(pwd, 'runs', 'aa'));
```

| Suite | Scope | Cases per seed |
| --- | --- | ---: |
| `paper` | Main four-arm GA comparison, PD baseline, factor ablation, ideal comparison, four communication levels, two literature adaptations | 10 grouped cases |
| `stable` | Original B/C references, two missing FID/stabilization cells, 20 one-at-a-time parameter perturbations | 24 |
| `zero` | Separate zero-spatial-stabilization controls and sensitivity analysis | 27 |
| `appendix` | Four-arm AA diagnostic; only seeds 2–11 | 1 grouped case |

List or select cases without filtering:

```matlab
cases = experiment_cases('paper');
disp({cases.id});
run_experiments('paper', 2:51, fullfile(pwd, 'runs', 'main_only'), {'main'});
```

Each seed/case is saved atomically in `trials/`. Repeating the same command
validates and skips finished records. A changed source digest or effective
configuration causes an error instead of silently reusing incompatible data.
Completion certificates state the requested seeds and cases; a one-seed smoke
certificate is not evidence of a 50-seed result. Do not run two processes into
the same output directory. After an interruption, check that its process has
really stopped before moving/removing its stale `runner.lock` directory.

On macOS/Linux, use single-threaded numerical libraries and keep a log:

```sh
mkdir -p runs
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 \
  octave -qf --eval "addpath(fullfile(pwd,'experiments')); run_experiments('paper',2:51,fullfile(pwd,'runs','paper'))" \
  2>&1 | tee runs/paper.log
```

## Stabilization is part of the configuration

| Configuration | Spatial EMA / clipping | Existence EMA / clipping |
| --- | --- | --- |
| Manuscript Balanced, `stable/reference_B` | 0.7 / 0.05 | 0.7 / 0.05 |
| Manuscript Cardinality-critical, `stable/reference_C` | 0.7 / 0.05 | 0 / 0 |
| Zero-study B0 and C0 | 0 / 0 | 0 / 0 |
| Zero-study B1 and C1 | 0 / 0 | 0.7 / 0.05 |

Do not substitute the zero-study presets for the manuscript settings above.
Clipping is followed by normalization, so its threshold is not a guaranteed
final minimum weight. In the decoupled path, a positive structure strength
activates structure even with a false Boolean switch; consult the effective
configurations rather than interpreting switch names as isolated interventions.

## Rebuild statistics without rerunning filters

```matlab
export_results(fullfile(pwd, 'runs', 'archive_csv'));
rebuild_response_tables('zero', fullfile(pwd, 'runs', 'zero_tables'));
rebuild_response_tables('stable', fullfile(pwd, 'runs', 'stable_formal_tables'));
rebuild_response_tables('stable_diagnostic', fullfile(pwd, 'runs', 'stable_diagnostic_tables'));
```

The first command reconstructs per-seed metrics and mean/SD summaries from
the archived MAT records. It explicitly lists aggregate-only historical
records that cannot be expanded to per-seed observations. The table-rebuild
commands use the original aggregation routines, and require byte-identical
CSV readback against the archived response-study tables. `stable` rebuilds the
completed 50-seed original-stabilization analysis; `stable_diagnostic` preserves
the earlier 10-seed diagnostic. The formal archive reuses the validated B/C
references from `results/core/` and adds 22 settings times 50 seeds.
Output directories must be new; the published evidence is never overwritten.

Compare the fresh mean/SD export with the retained main and reviewer tables:

```sh
python3 experiments/verify_exported_tables.py runs/archive_csv
```

For newly generated runs:

```matlab
export_results(fullfile(pwd, 'runs', 'new_csv'), fullfile(pwd, 'runs', 'paper'));
```

See [the results index](../results/README.md) for table-to-record mappings,
archive coverage, and limitations. Legacy exploratory scripts retained in the
engine are not the supported public entry point: some discarded cues no longer
exist in the retained kernel, so their historical pilot reports are archived
evidence, not asserted exact replays with today's kernel.
