function round2AtomicSave(path, record)
% Never replace a complete trial/certificate. Partial files are not results.
assert(exist(path, 'file') ~= 2, 'Refusing to overwrite complete record: %s', path);
partial = [path, '.partial'];
if exist('OCTAVE_VERSION','builtin')
    save('-mat7-binary', partial, 'record');
    check = load(partial, 'record');
else
    save(partial, 'record', '-v7');
    check = load(partial, '-mat', 'record');
end
assert(isequaln(check.record, record), 'Atomic save readback mismatch: %s', path);
[ok, message] = movefile(partial, path);
assert(ok, 'Unable to finalize record: %s', message);
end
