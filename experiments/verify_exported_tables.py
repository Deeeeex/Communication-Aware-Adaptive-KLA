"""Compare freshly exported raw-result means with the published main tables."""
import csv
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
export = Path(sys.argv[1])
means = list(csv.DictReader((export / 'means.csv').open()))
lookup = {(r['dataset'], r['arm'], r['metric']): r for r in means
          if r['dataset'] in ('core', 'pd_weighted', 'reviewer_adaptations')}
mapping = {
    'Fixed Metropolis': ('core', 'fixed weights'),
    'FID-FIA-weighted GA': ('core', 'Cao-Zhao FID-FIA baseline'),
    'Balanced mode': ('core', '+structure-aware decoupled KLA'),
    'Cardinality-critical mode': ('core', '+FID-FIA existence refinement'),
    'PD-weighted GA': ('pd_weighted', 'PD-weighted GA'),
    'Zheng-style subdensity GA-LMB adaptation': ('reviewer_adaptations', 'Zheng-style subdensity GA-LMB adaptation'),
    'Gao-style local-trust GA-LMB adaptation': ('reviewer_adaptations', 'Gao-style local-trust GA-LMB adaptation'),
}
metrics = {'ospa': 'network_ospa', 'gospa': 'network_gospa',
           'localization': 'network_pos', 'cardinality': 'network_card',
           'eospa': 'local_eOspa', 'rmse': 'local_rmse',
           'carderr': 'local_cardErr', 'runtime': 'filter_seconds'}
checked = 0
max_delta = 0.0
for name in ('gospa_main_table_n50.csv', 'reviewer_baseline_table_n50.csv'):
    for row in csv.DictReader((root / 'results/published_tables' / name).open()):
        dataset, arm = mapping[row['arm']]
        for published, exported in metrics.items():
            if published + '_mean' not in row:
                continue
            actual = lookup[dataset, arm, exported]
            assert int(actual['n']) == 50
            for source_key, target_key in [('mean', 'mean'), ('std', 'sd')]:
                delta = abs(float(row[published + '_' + source_key]) - float(actual[target_key]))
                assert delta <= 5.1e-10, (name, row['arm'], published, delta)
                max_delta = max(max_delta, delta)
                checked += 1
print(f'PUBLISHED_TABLE_REBUILD_PASS statistics={checked} max_abs_delta={max_delta:.12g}')
