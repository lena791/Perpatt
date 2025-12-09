addpath NiftiTools
%load FaceSceneCVmahDists_SL.mat
nii_template=load_nii('beta_0001.nii')
OPpath='SL_Tmaps/'
IPpath='SL_OutputMaps/'
InputFileNameStr='SelfOtherDist_Rad4_SJ';
for sj=1:32
    sj
    load([IPpath InputFileNameStr num2str(sj) '.mat']);
    if sj==1
        AllDistMaps=zeros([32 size(SelfOtherDistMat)],'single');
    end
    AllDistMaps(sj,:,:,:)=SelfOtherDistMat;
end



%fisher transform 
AllDistMaps=atanh(AllDistMaps);

% remove areas with extreme standard deviations across Sjs(usually the brain edges
STDs=std(squeeze(AllDistMaps));
STDs(STDs==0)=NaN;
MedianSTD=median(STDs(~isnan(STDs(:))));
ExclVoxelSTDthr=MedianSTD*3;
AllDistMaps(:,STDs>ExclVoxelSTDthr)=0;

% compute and save second-level  t-test results
[h p ci stats]=ttest(AllDistMaps);
nii_template.img=squeeze(stats.tstat);
nii_template.img(isnan(nii_template.img))=0;
save_nii(nii_template,[OPpath 'SelfOtherDist_Rad4.nii']);


% %% use NE to look at tmaps
% opengl hardwarebasic
% addpath /projects/crunchie/Alink/RSA_DataAnalysis_Shared/NeuroElf_v11_7052
% neuroelf_gui