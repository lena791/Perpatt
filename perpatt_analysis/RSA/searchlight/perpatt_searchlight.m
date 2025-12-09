% Searchlight analysis for PerPatt
% Adapted from script by Arjen Alink
%
% Variables
% subNum (Integer): Subject number
% dirData (String): directory where fMRI data is stored
% betaIdx (Integers): The indices of beta's that one wants to use
% betaNum (Integer): Total number of betas
% slRadius (Integer): Radius of the searchlight
% modelRDM (2D Matrix): The model RDM
% niiName (String): Name to save the new SL map as
%
% Automatically saves the new nifti in the dirData folder with niiName

%% Function
function perpatt_searchlight(subNum,dirData,betaIdx,betaNum,slRadius,modelRDM,niiName)

%% Retrieve the data
subs      = dir([dirData '\sub*']);
betaPath  = [dirData '\' subs(subNum).name];
% betaFiles = dir([betaPath, '\beta*.nii']);
betaFiles = dir([betaPath, '\spmT*.nii']);

% Create a 4D matrix with beta's
cnt = 1;
for iBeta = betaIdx
    betaDat = spm_read_vols(spm_vol([betaPath '\' betaFiles(iBeta).name]));
    if cnt == 1
        betaMaps = zeros([length(betaIdx), size(betaDat)],'single');
    end
    betaMaps(cnt,:,:,:) = betaDat;
    cnt = cnt + 1;
end

% Average the beta's over the sessions
betaSize = length(betaIdx);
getBeta  = 1:betaNum:betaSize;
betaAvg  = zeros([betaNum, size(betaDat)]);
for iItem = 0:(betaNum-1)
    betaAvg(iItem+1,:,:,:) = mean(betaMaps((getBeta+iItem),:,:,:));
end

% betaSize = length(betaIdx);
% getBeta  = 1:betaNum:betaSize;  % Indices of the first beta in each repetition block
% betaFirst = zeros([betaNum, size(betaDat)]);  % Or size(betaMaps(getBeta, :, :, :)) if you prefer
% 
% betaFirst = betaMaps(1:betaNum, :, :, :);
% 


% Create the indices for the RDMs (so you only compare the lower triangle)
rdmIdx = logical(tril(ones(size(modelRDM)),-1));

% Get the nifti information and update (to copy)
niiInfo = niftiinfo([betaPath '\' betaFiles(iBeta).name]);
niiInfo.Filename    = [betaPath '\' niiName '_rad' num2str(slRadius) '.nii'];
niiInfo.Filemoddate = datestr(datetime);
niiInfo.Description = ['Searchlight Analysis: ' niiName ' - radius: ' num2str(slRadius)];

%% Set up the searchlight
% Create a searchlight mask
maskSL = squeeze(std(betaAvg)) ~=0 & ~squeeze(isnan(std(betaAvg)));
% Generate the searchlight indices
[SLindsLinear, LinearInds, NrOfValidVoxelsPerSL] = GenerateAll_SL_Inds(slRadius,maskSL);
% Remove all SearchLights with less than 4 valid voxels
InvSLs                 = NrOfValidVoxelsPerSL < 4;
SLindsLinear(:,InvSLs) = [];
LinearInds(InvSLs)     = [];

slMap = zeros(size(betaDat),'single');

%% Run the searchlight
for sl = 1:numel(LinearInds)
    slInds   = SLindsLinear(:,sl);
    slInds   = slInds(~isnan(slInds));
    % Get the avg. betas for all viable indices
    SL_Patts = betaAvg(:,slInds);
    % Calculate the Dissimilarity Matrix on the beta's
    RDM      = 1-corr(SL_Patts');
    % Use Spearman for now (maybe switch to Kendall's Tau Alpha later
    slMap(LinearInds(sl)) = corr(RDM(rdmIdx), modelRDM(rdmIdx), 'type','Spearman');
    %slMap(LinearInds(sl)) =  rsa.stat.rankCorr_Kendall_taua(RDM(rdmIdx), modelRDM(rdmIdx));
end
% convert zeros to NaNs
slMap(slMap == 0) = NaN;

% Fisher Z-transform the map (For Spearman)
z_slMap = atanh(slMap);

% Save as a nifti
% niftiwrite(z_slMap, niiInfo.Filename, niiInfo)
niftiwrite(z_slMap, niiInfo.Filename, niiInfo)
disp(['Saved searchlight map of participant: ' num2str(subNum)])
