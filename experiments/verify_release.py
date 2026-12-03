"""Standard-library integrity checks; no filtering and no third-party packages."""
import hashlib
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
checked = 0
for name in ('results/manifest.json', 'experiments/engine_manifest.json'):
    manifest = json.loads((root / name).read_text())
    for entry in manifest['files']:
        path = root / entry['path']
        assert path.is_file(), path
        actual = hashlib.sha256(path.read_bytes()).hexdigest()
        assert actual == entry['sha256'], path
        checked += 1
for folder, count in [('core', 50), ('pd_weighted', 50), ('reviewer_adaptations', 50),
                      ('zero_stabilization/trials', 1350), ('stabilized_diagnostic/trials', 220),
                      ('stabilized_formal/trials', 1100)]:
    assert len(list((root / 'results' / folder).glob('*.mat'))) == count, folder
print(f'RELEASE_INTEGRITY_PASS files={checked}; stabilized N=50 includes all 1100 additional records')
