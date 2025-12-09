function dataRDM = perpatt_calc_dataRDM(subNum, logicalROI)

dataFold  = 'D:\New data\perpatt\perpatt_analysis\RSA\itemBetaUnsmooth';
%subs      = dir([dataFold '\sub*']);
% betaPath  = [dataFold '\' subs(subNum).name];
subjectID = sprintf('sub-%02d', subNum);  % constructs 'sub-01', 'sub-02', etc.
betaPath = fullfile(dataFold, subjectID);
betaFiles = dir([betaPath, '\beta*.nii']);


% Three splits: self, other, self+other
betaIndex = [[ones(1,40), zeros(1,46)]; ...
             [zeros(1,40), ones(1,40), zeros(1,6)]; ...
             [ones(1,80), zeros(1,6)]];
betaSize  = [40, 40, 80];
dataRDM   = cell(1,3);

for iSplit = 1:3
    % Use only the second run
    fullBetaIdx = find([repmat(betaIndex(iSplit,:),1,5), zeros(1,5)]); 
    startIdx = betaSize(iSplit) * 4 + 1;
    endIdx   = betaSize(iSplit) * 5;
    betaInt  = fullBetaIdx(startIdx:endIdx);





    cnt = 1;
    for iBeta = betaInt
        betaDat = spm_read_vols(spm_vol([betaPath '\' betaFiles(iBeta).name]));
        if cnt == 1
            betaMaps = zeros([size(betaDat),length(betaInt)],'single');
        end
        betaMaps(:,:,:,cnt) = betaDat;
        cnt = cnt + 1;
    end

    % Extract ROI values for each beta, no averaging
    betaROI = zeros(sum(logicalROI,'all'), betaSize(iSplit));
    for i = 1:betaSize(iSplit)
        betaVol = betaMaps(:,:,:,i);
        betaROI(:,i) = betaVol(logicalROI);
    end

    % Calculate Pearson correlation-based dissimilarity
    dataRDM{iSplit} = 1 - corr(betaROI,'rows','complete');
end
