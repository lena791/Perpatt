function compTime=ComputeOldMinNewERS_SLmaps(sj,radius)
%BetaIndices per condition
% Sc1to60_Enc1_Inds=1:60;
% Sc1to60_Enc2_Inds=61:120;
% Sc1to60_Enc3_Inds=121:180;
% Recongition Old1to60 Items=181:240
% PercSimSc1to60_Rec_Inds=241:300;
% ConcSimSc1to60_Rec_Inds=301:360;
% New_Sc1to60_Rec_Inds=361:420;
% SessionConstans=421:426;

addpath NiftiTools/
dataFolder='C:\Projects\Collabs\LarsValentina\NorMem_ExampleVPsForRSA\data\';
SubFolder='\oneGLMforRSA\';
%radius=1;

SJfolders=dir([dataFolder 'NOR*']);
%for sj=1:1%numel(SJfolders)
sj
tic
betaPath=[dataFolder,SJfolders(sj).name,SubFolder];
betaFiles=dir([betaPath, '*.nii']);
for b=1:numel(betaFiles)
    betaDat=load_nii([betaPath,betaFiles(b).name]);
    if b==1
        BetaMaps=zeros([numel(betaFiles),size(betaDat.img)],'single');
    end
    BetaMaps(b,:,:,:)= betaDat.img;
end
% we are only considering Enc3, Old and new trials
SelDat=BetaMaps([1:60 181:240 361:420],:,:,:);


%CondVect=repmat(1:60,1,3)';
%PartitionVect=[ones(60,1);ones(60,1)*2;ones(60,1)*3];

% only place SLs within the brain...
SLmask=squeeze(std(SelDat))~=0&~squeeze(isnan(std(SelDat)));
[SLindsLinear, LinearInds, NrOfValidVoxelsPerSL]=GenerateAll_SL_Inds(radius,SLmask);

toc
ERS_OldMinNewPerSL=NaN(size(SLmask),'single');
ERShypMat=eye(60);
for sl=1:numel(LinearInds)
    %tic
    slInds=SLindsLinear(:,sl);
    slInds=slInds(~isnan(slInds));
    SL_Patts=SelDat(:,slInds);
    OldRDM=corr(SL_Patts(1:60,:)', SL_Patts(61:120,:)');
    NewRDM=corr(SL_Patts(1:60,:)', SL_Patts(121:180,:)');
    OldERS=mean(OldRDM(ERShypMat==1))-mean(OldRDM(ERShypMat==0));
    NewERS=mean(NewRDM(ERShypMat==1))-mean(NewRDM(ERShypMat==0));
    ERS_OldMinNewPerSL(LinearInds(sl))=OldERS-NewERS;
    
    %tic
   % [d,Sig]=distanceLDC(SL_Patts,PartitionVect,CondVect);
    %ERS_OldMinNewPerSL(LinearInds(sl))=mean(d);
    %toc
end

save(['SL_OutputMaps\ERS_Enc3_OldMinNewPerSL_Rad' num2str(radius) '_SJ' num2str(sj) '.mat'],'ERS_OldMinNewPerSL','-v7.3');

nii_template=load_nii('beta_0001.nii');
nii_template.img=ERS_OldMinNewPerSL;
save_nii(nii_template,['SL_OutputMaps\ERS_Enc3_OldMinNewPerSL_Rad' num2str(radius) '_SJ' num2str(sj) '.nii']);
compTime=toc