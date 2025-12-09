function dataRDM = perpatt_calc_dataRDM(subNum, logicalROI)

dataFold  = 'E:\New data\perpatt\perpatt_analysis\RSA\itemBetaUnsmooth';
subs      = dir([dataFold '\sub*']);

betaPath  = [dataFold '\' subs(subNum).name];
betaFiles = dir([betaPath, '\beta*.nii']);

betaIndex = [[ones(1,40), zeros(1,46)]; ...
            [zeros(1,40), ones(1,40), zeros(1,6)]; ...
            [ones(1,80), zeros(1,6)]];
betaSize  = [40, 40, 80];
dataRDM   = cell(1,3);

for iSplit = 1:3
    betaInt = find([repmat(betaIndex(iSplit,:),1,5), zeros(1,5)]);  % still load all 5 runs
    cnt = 1;
    for iBeta = betaInt
        betaDat = spm_read_vols(spm_vol([betaPath '\' betaFiles(iBeta).name]));
        if cnt == 1
            betaMaps = zeros([size(betaDat),length(betaInt)],'single');
        end
        betaMaps(:,:,:,cnt) = betaDat;
        cnt = cnt + 1;
    end

    % Average the beta's over the sessions & get ROI voxels
    getBeta    = 1:betaSize(iSplit):betaSize(iSplit)*5;
    avgBetaROI = zeros(sum(logicalROI,'all'),betaSize(iSplit));

    for iPers = 0:(betaSize(iSplit)-1)
        betaAvg = mean(betaMaps(:,:,:,(getBeta+iPers)),4);
        avgBetaROI(:,iPers+1) = betaAvg(logicalROI);
    end

    dataRDM{iSplit} = 1 - corr(avgBetaROI,'rows','complete');
end

