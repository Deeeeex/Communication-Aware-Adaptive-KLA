function digest = round2FileDigest(path)
fid = fopen(path, 'rb'); assert(fid >= 0, 'Cannot open %s', path);
cleanup = onCleanup(@() fclose(fid));
digest = round2Digest(char(fread(fid, Inf, '*uint8').'));
end
