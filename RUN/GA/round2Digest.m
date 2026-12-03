function value = round2Digest(text)
% SHA-256 of UTF-8 text, supported by Octave and Java-enabled MATLAB.
if exist('OCTAVE_VERSION', 'builtin')
    value = hash('sha256', text);
else
    engine = java.security.MessageDigest.getInstance('SHA-256');
    engine.update(unicode2native(text, 'UTF-8'));
    bytes = typecast(engine.digest(), 'uint8');
    value = lower(reshape(dec2hex(bytes, 2).', 1, []));
end
end
