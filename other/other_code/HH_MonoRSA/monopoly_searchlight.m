% Searchlight analysis for monopoly
% Adapted from my script from PerPatt (data is slightly different)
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
function monopoly_searchlight(subNum,dirData,betaIdx,betaNum,slRadius,modelRDM,niiName)

%% Retrieve the data
tMaps = cell(betaNum,1);
for iMap = 1:betaNum
    % Save the path
    tMaps{iMap,1} = [dirData '\s' num2str(subNum) '_spmT_' strValwZeros(betaIdx(iMap),4) '.nii'];

    % Load the data into a 4D matrix [beta, volume]
    betaDat = spm_read_vols(spm_vol(tMaps{iMap,1}));
    if iMap == 1
        betaMaps = zeros([betaNum, size(betaDat)],'single');
    end
    betaMaps(iMap,:,:,:) = betaDat;
end

% Create the indices for the RDMs (so you only compare the lower triangle)
rdmIdx = logical(tril(ones(size(modelRDM)),-1));

% Get the nifti information and update (to copy)
niiInfo  = niftiinfo(tMaps{1,1});
savePath = [dirData '\searchlight\sub-' strValwZeros(subNum,2)];
if ~exist("savePath","dir"); mkdir(savePath); end
niiInfo.Filename    = [savePath '\' niiName '_rad' num2str(slRadius) '.nii'];
niiInfo.Filemoddate = datestr(datetime);
niiInfo.Description = ['Searchlight Analysis: ' niiName ' - radius: ' num2str(slRadius)];

%% Set up the searchlight
% Create a searchlight mask
maskSL = squeeze(std(betaMaps)) ~=0 & ~squeeze(isnan(std(betaMaps)));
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
    SL_Patts = betaMaps(:,slInds);
    % Calculate the Dissimilarity Matrix on the beta's
    RDM      = 1-corr(SL_Patts');
    % Use Spearman for now (maybe switch to Kendall's Tau Alpha later
    slMap(LinearInds(sl)) = corr(RDM(rdmIdx), modelRDM(rdmIdx), 'type','Spearman');
end
% convert zeros to NaNs
slMap(slMap == 0) = NaN;

% Fisher Z-transform the map
z_slMap = atanh(slMap);

% Save as a nifti
niftiwrite(z_slMap, niiInfo.Filename, niiInfo)
% niftiwrite(slMapMean, niiInfo.Filename, niiInfo)
disp(['Saved searchlight map of participant: ' num2str(subNum)])
