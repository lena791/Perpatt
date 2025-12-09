% Calculates the data RDM from fmri
function [dataRDM, validBetas] = calc_dataRDM(subNum)

dataFold = '/projects/crunchie/frolichs/perpatt/perpatt_analysis/first_level/mask_test/';
subs     = dir([dataFold 'sub*']);

betaPath  = [dataFold, subs(subNum).name];
betaFiles = dir([betaPath, '/beta*.nii']);

% Creates a 4D structure with all Beta's (One Betamap is the values for
% whole brain 3D structure)
for iBeta = 1:numel(betaFiles)
    betaDat = load_nii([betaPath '/' betaFiles(iBeta).name]);
    if iBeta == 1
        BetaMaps            = zeros([numel(betaFiles),size(betaDat.img)],'single');
        nii_template        = betaDat;
        nii_template.img(:) = 0;
    end
    BetaMaps(iBeta,:,:,:) = betaDat.img;
end

% Average across sessions (for now, can adjust still)
avgBeta = (BetaMaps(1:80,:,:,:)+BetaMaps(81:160,:,:,:)+BetaMaps(161:240,:,:,:)...
    +BetaMaps(241:320,:,:,:)+BetaMaps(321:400,:,:,:))/5;

% Per condition need to extract the useful voxels.
% Do it using indices so I am 100% sure it's the same voxels
brainSiz = size(avgBeta);
brainVec = brainSiz(2)*brainSiz(3)*brainSiz(4);

for iCond = 1:brainSiz(1)
    cond     = squeeze(avgBeta(iCond,:,:,:));
    % 1st Column: Indices, 2nd Column: Beta's
    cond     = [(1:brainVec)',reshape(cond,brainVec,1)];
    validVox = cond(~isnan(cond(:,2)),:);
    
    if iCond == 1
        validBetas = validVox;
    else % Check where there's overlap if not add a row
        if sum(validVox(:,1) == validBetas(:,1)) == length(validBetas)
            validBetas(:,size(validBetas,2)+1) = validVox(:,2);
        else
            validBetas(:,size(validBetas,2)+1) = zeros(length(validBetas),1);
        end
    end
end

dataRDM = 1 - corr(validBetas(:,2:end), 'Type', 'Spearman');
