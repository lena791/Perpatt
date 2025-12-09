% Function to get the data per session

%% Function
function sessCorr = perpatt_calc_dataRDM_sep_session(subNum, logicalROI)
sessCorr = zeros(5,5,2);
dataFold  = 'C:\frolichs\perpatt\perpatt_analysis\RSA\itemBeta';
subs      = dir([dataFold '\sub*']);

betaPath  = [dataFold '\' subs(subNum).name];
betaFiles = dir([betaPath, '\beta*.nii']);

% Because I want to have 2 RDMs: self, other
self = [ones(1,40), zeros(1,46), zeros(1,86*4)];
othr = [zeros(1,40), ones(1,40), zeros(1,6), zeros(1,86*4)];
[selfIdx, othrIdx] = deal(zeros(5,86*5));
cntSes = 1;
for iSes = 0:86:86*4
    selfIdx(cntSes,:) = circshift(self,iSes);
    othrIdx(cntSes,:) = circshift(othr,iSes);
    cntSes = cntSes + 1;
end

betaROI = zeros(sum(logicalROI == 1,'all'),5,2);
% Creates a 4D structure with all Beta's (One Betamap is the values for
% whole brain 3D structure)
% Only take the beta's we care about
splitName = {'selfIdx','othrIdx'};
for iSplit = 1:2
    for iSes = 1:5
        eval(['betaInt = find(' splitName{iSplit} '(iSes,:));'])
        cnt = 1;
        for iBeta = betaInt
            betaDat = spm_read_vols(spm_vol([betaPath '\' betaFiles(iBeta).name]));
            if cnt == 1
                betaMaps = zeros([size(betaDat),length(betaInt)],'single');
            end
            betaMaps(:,:,:,cnt) = betaDat;
            % Get the betas from the ROI
            betaROI(:,iSes,iSplit) = betaDat(logicalROI);
            cnt = cnt + 1;
        end
    end
    % Calculate the correlations between sessions
    sessCorr(:,:,iSplit) = corr(betaROI(:,:,iSplit));
end
