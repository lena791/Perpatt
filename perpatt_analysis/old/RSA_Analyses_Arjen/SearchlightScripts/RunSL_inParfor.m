try
    delete(workers);
catch
end
workers=parpool(8);
radius=4;
parfor sj=1:32
    compTime= ComputeSelfOtherDistmaps(sj,radius)
end
delete(workers);