% This is per participant
function compTime=ComputeSelfOtherDistmaps(sj,radius)
%BetaIndices per condition
% Self=1:40, other 41:80

% addpath NiftiTools/
dataFolder ='/projects/crunchie/frolichs/perpatt/perpatt_analysis/first_level/all_trait_SO_v1/';
SJfolders  = dir([dataFolder 'sub*']);

tic
betaPath  = [dataFolder,SJfolders(sj).name];
betaFiles = dir([betaPath, '/beta*.nii']);

% Creates a 4D structure with the all Beta's (One Betamap is the values for
% whole brain 3D structure)
for b = 1:numel(betaFiles)
    betaDat = load_nii([betaPath '/' betaFiles(b).name]);
    if b == 1
        BetaMaps            = zeros([numel(betaFiles),size(betaDat.img)],'single');
        nii_template        = betaDat;
        nii_template.img(:) = 0;
    end
    BetaMaps(b,:,:,:) = betaDat.img;
end

% Average across sessions
SelDat = (BetaMaps(1:80,:,:,:)+BetaMaps(81:160,:,:,:)+BetaMaps(161:240,:,:,:)...
    +BetaMaps(241:320,:,:,:)+BetaMaps(321:400,:,:,:))/5;

% RDM contrast
% Diagonal also zero's
RDMctr                    = ones(80);
RDMctr(41:80,1:40)        = -1;
RDMctr(triu(ones(80))==1) = 0;

% Searchlight
% only place SLs within the brain, and discard SLs that are too small

% Standard Deviation over all Beta's, and then only select when there are
% no 0's or NaN's. This is just to create a mask.
SLmask = squeeze(std(SelDat)) ~=0 & ~squeeze(isnan(std(SelDat)));

[SLindsLinear, LinearInds, NrOfValidVoxelsPerSL] = GenerateAll_SL_Inds(radius,SLmask);
% Remove all SearchLights with less than 4 valid voxels
InvSLs                 = NrOfValidVoxelsPerSL < 4;
SLindsLinear(:,InvSLs) = [];
LinearInds(InvSLs)     = [];

SelfOtherDistMat=zeros(size(nii_template.img),'single');
% comp_RDM = zeros(80,80,numel(LinearInds));
for sl = 1:numel(LinearInds)
    slInds   = SLindsLinear(:,sl);
    slInds   = slInds(~isnan(slInds));
    % Get the avg. Betas (80) for all viable indices
    SL_Patts = SelDat(:,slInds);
    
    % Calculate the Dissimilarity Matrix on the 80 Beta's (80,80)
    RDM      = 1-corr(SL_Patts');
%     comp_RDM(:,:,sl) = RDM;
    %nii_template.img(LinearInds(sl))=mean(RDM(RDMctr==-1))-mean(RDM(RDMctr==1));
    
    % For each voxel in the masked area subtract the mean RDM of one condition
    % from mean of other
    % Can one compare with behavioral data here as well for instance?
    SelfOtherDistMat(LinearInds(sl)) = mean(RDM(RDMctr==-1))-mean(RDM(RDMctr==1));
end

SelfOtherDistMat = nii_template.img;
save(['SL_OutputMaps/SelfOtherDist_Rad' num2str(radius) '_SJ' num2str(sj) '.mat'],'SelfOtherDistMat','-v7.3');

compTime = toc;