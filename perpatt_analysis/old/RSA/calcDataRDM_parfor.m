try
    delete(workers);
catch
end
workers=parpool(8);

parfor sj=1:32
    [dataRDMAll(:,:,sj), avgBeta{:,sj}] = calc_dataRDM(sj)
end
delete(workers);