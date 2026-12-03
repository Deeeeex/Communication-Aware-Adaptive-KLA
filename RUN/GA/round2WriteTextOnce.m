function round2WriteTextOnce(path, text)
% Idempotent generated report output; never replace a different complete file.
if exist(path,'file')==2
    assert(strcmp(fileread(path),text),'Existing report differs: %s',path); return;
end
partial=[path,'.partial']; fid=fopen(partial,'w'); assert(fid>=0);
fwrite(fid,text,'char'); fclose(fid);
assert(strcmp(fileread(partial),text));
[ok,message]=movefile(partial,path); assert(ok,message);
end
