# Release checks on 11 October 2026

Checked with GNU Octave 11.1.0 on macOS. A clean staged-file copy was placed
outside the original research repository; its checks did not depend on that
repository's private paths or input files.

- Existing core example/tests: passed in a separate Octave process.
- Public experiment configuration checks: passed for 10 paper case groups,
  24 original-stabilization cases, 27 zero-study cases, and the AA case group.
- Same-seed scenario generation: identical input fingerprint on repetition;
  seed 2 agrees with its archived diagnostic fingerprint; seed 3 differs.
- One full 100-step original Balanced trial at seed 2: all seven metric values
  agree with the archived core seed-2 record to absolute tolerance `1e-10`.
  Repeating the request validated and skipped the existing result.
- Archived response tables: all three stable-diagnostic CSVs and all three
  zero-study CSVs were rebuilt byte-identically with the original aggregators.
- General raw-record export: 27,010 metric rows and 681 mean/SD groups. Five
  aggregate/report records are explicitly not expanded into per-seed data.
- Main and reviewer tables: all 120 checked mean/SD values agree with the
  fresh MAT-derived export at the published nine-decimal precision; maximum
  absolute difference is `4.677e-10`.
- Release integrity: 1,763 result/report files and 127 unchanged engine files
  matched their manifests in the clean copy.

These were the checks of the 11 October release. Historical runtime numbers
are retained, not rebenchmarked.

## Original-stabilization completion on 12 October 2026

The formal run completed with 1,100 of 1,100 additional setting-seed records,
50 seeds for every one of 22 cases, a completion certificate, and zero exit
codes from both Octave and the wrapper. B/C references reuse the unchanged
50-seed core cohort. The combined report has 8,400 error values, 140
sensitivity rows, and 49 factorial-contrast rows.

The acceptance audit checked source/design hashes, all effective configurations,
all additional-case input fingerprints, 50 baseline file hashes, all stored
metrics and summaries, and paired t intervals with 49 degrees of freedom.
It also rechecked the saved full seed-2 baseline replay at absolute tolerance
`1e-10`. The three formal CSVs rebuilt byte-identically from the public archive
using `rebuild_response_tables('stable', ...)`.

A clean copy outside the research repository passed the updated integrity
check for 2,996 result/report/engine files and the experiment-configuration
tests. It also rebuilt all three formal CSVs byte-identically. A fresh raw
export produced 35,810 metric rows and 857 groups; six summary/aggregate files
were explicitly not expanded. All 120 retained main/reviewer table statistics
matched at the published precision (maximum absolute difference `4.677e-10`).

This is bounded software and data-consistency verification, not a new
cross-platform rerun or independent scientific validation. Seeds 2–11 had
been used during development. Original historical input hashes were not
retained for every baseline seed; bitwise historical-input identity is not
claimed. The earlier diagnostic and zero-study archives remain unchanged.
