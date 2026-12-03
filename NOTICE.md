# Source provenance

The full project is based on Communication-Aware-Adaptive-KLA at
`02084b7cc48aeb084c5e39aa9bffab4c5873bd39`. The filtering routines derive
from the MIT-licensed Multi-sensor LMB Filters project. See [LICENSE](LICENSE).

The experiment settings, reference implementation and archived numerical
records for manuscript R2 v5 were integrated from Adaptive-KLA at
`4b616647bfb4df9867fd27ad15cf7c3aa9c1a51a`, under the same license.
`experiments/` contains experiment orchestration, not a second filter library.
Its source manifest covers the shared project files and records the one
portability change to the MAT writer. The published evidence is unchanged;
its checksums are in `results/manifest.json`.
