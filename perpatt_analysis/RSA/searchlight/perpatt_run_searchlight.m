% Script to run the perpatt_searchlight function using parallel processing
%% Settings
addpath(genpath('E:\New data\perpatt\rsatoolbox-1'))
subjects = 1:32;
dirData  = 'E:\New data\perpatt\perpatt_analysis\RSA\itemBetaUnsmooth';
fs       = filesep;
% Self
betaIdx  = find([repmat([ones(1,40), zeros(1,46)],1,5), zeros(1,5)]);
% Other
betaIdx  = find([repmat([zeros(1,40), ones(1,40), zeros(1,6)],1,5), zeros(1,5)]);
betaNum  = 40;
slRadius = 5;

% load('C:\frolichs\perpatt\perpatt_analysis\RSA\modelRDMs\expl_simi_separate.mat')
% modelRDM = perleRDM;
% SL_#model name#_RDM_#betas used#Beta
% niiName  = 'SL_Expl-RDM_othr-Betas';
% load('G:\New data\perpatt\perpatt_analysis\RSA\modelRDMs\big5_interconnections.mat', 'modelRDM_improved')
% modelRDM = modelRDM_improved;
% betaIdx  = find([repmat([ones(1,40), zeros(1,46)],1,5), zeros(1,5)]);
% niiName  = 'SL_self-Beta_perleRecodeRDM';
   
for iWho = 1:2
%     load('C:\frolichs\perpatt\perpatt_analysis\RSA\modelRDMs\expl_simi_separate.mat')
    load('E:\New data\perpatt\perpatt_analysis\RSA\modelRDMs\perleRecodeRDM.mat', 'perleRecodeRDM')
    %load('E:\New data\perpatt\perpatt_analysis\RSA\modelRDMs\modelRDM.mat', 'rdmBig5')
    modelRDM = perleRecodeRDM;
    if iWho == 1
        betaIdx  = find([repmat([ones(1,40), zeros(1,46)],1,5), zeros(1,5)]);
        niiName  = 'SL_self-Beta_perleRecodeRDM';
    elseif iWho == 2
        betaIdx  = find([repmat([zeros(1,40), ones(1,40), zeros(1,6)],1,5), zeros(1,5)]);
        niiName  = 'SL_other-Beta_perleRecodeRDM';
    end

    %% Parallel Processing
    tic
    try
        delete(workers);
    catch
    end
    workers=parpool(6);
    
    parfor iSub = subjects
%         modelRDM = simi_rate(:,:,iSub);
        perpatt_searchlight(iSub,dirData,betaIdx,betaNum,slRadius,modelRDM,niiName)
    end
    delete(workers);
    
    
    %% 2nd lvl contrast
    spm_jobman('initcfg');
    
    dir_base = 'E:\New data\perpatt\perpatt_analysis\RSA\Searchlight\';
    
    dir_2nd  = 'Unsmooth';
    mkdir([dir_base fs dir_2nd]);
    
    % Prepare folders and paths
    con_dirs = [dir_base fs dir_2nd fs niiName]; %#ok<*SAGROW> 
    mkdir(con_dirs);
    for iSub = subjects
        subNum = sprintf('%02d', iSub);

        dir_sub = [dirData '\sub-' subNum];
        con_scans.sub{iSub, 1} = [dir_sub fs niiName '_rad' num2str(slRadius) '.nii'];
    end
    
    % original script start here% List of open inputs
    jobs = {'E:\New data\perpatt\perpatt_analysis\standard\second_ck_v2_job.m'};
    inputs = cell(2, 1);
    
    inputs{1, 1} = cellstr(con_dirs); % Factorial design specification: Directory - cfg_files
    inputs{2, 1} = cellstr(con_scans.sub); % Factorial design specification: Scans - cfg_files
    
    spm('defaults', 'FMRI');
    spm_jobman('run', jobs, inputs{:});
end
