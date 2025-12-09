% Script to run the perpatt_searchlight function using parallel processing
% Combine all options in a loop to run it all

%% Set up the parallel pool
% try
%     delete(workers);
% catch
% end
% workers=parpool(6);

%% Settings
addpath(genpath('D:\New data\perpatt\rsatoolbox-1'))
dirData  = 'E:\New data\perpatt\perpatt_analysis\RSA\itemBetaUnsmooth';
subjects = 1:32;
models   = {'rdmBig5','perleRDM'};
betaNum  = 40;
fs       = filesep;
slRadius = 5;
dir_base = 'E:\New data\perpatt\perpatt_analysis\RSA\Searchlight';
dir_2nd  = 'Unsmooth';
load('E:\New data\perpatt\perpatt_analysis\RSA\modelRDMs\modelRDM.mat', 'rdmBig5')
load('E:\New data\perpatt\perpatt_analysis\RSA\modelRDMs\perleRDM.mat', 'perleRDM')
allMod = cat(3,rdmBig5,perleRDM);
for iWho = 1:2
    % Loop over self and other beta images
    if iWho == 1
        betaIdx  = find([repmat([ones(1,40), zeros(1,46)],1,5), zeros(1,5)]);
        whatBeta = 'self';
    elseif iWho == 2
        betaIdx  = find([repmat([zeros(1,40), ones(1,40), zeros(1,6)],1,5), zeros(1,5)]);
        whatBeta = 'other';
    end

    for iMod = 1:size(models,2)
        modelRDM = allMod(:,:,iMod);
        niiName  = ['SL_' whatBeta '-Beta_' models{iMod}];
        
        %% Parallel Processing    
        for iSub = subjects
            perpatt_searchlight(iSub,dirData,betaIdx,betaNum,slRadius,modelRDM,niiName)
        end
% %         delete(workers);

    
        %% Calculate the 2nd level
        spm_jobman('initcfg');
        
        %% Prepare folders and paths
        con_dirs = [dir_base fs dir_2nd fs niiName '_rad' num2str(slRadius)]; %#ok<*SAGROW> 
        mkdir(con_dirs);
        for iSub = subjects
            %subNum = print_runName('Participant', iSub);
            subNum = sprintf('%02d', iSub);

            dir_sub = [dirData '\sub-' subNum];
            con_scans.sub{iSub, 1} = [dir_sub fs niiName '_rad' num2str(slRadius) '.nii'];
        end
        
        %% original script start here% List of open inputs
        % nrun = length(conNames); % enter the number of runs here
        jobs = {'D:\New data\perpatt\perpatt_analysis\standard\second_ck_v2_job.m'};
        inputs = cell(2, 1);
        
        inputs{1, 1} = cellstr(con_dirs); % Factorial design specification: Directory - cfg_files
        inputs{2, 1} = cellstr(con_scans.sub); % Factorial design specification: Scans - cfg_files
        
        spm('defaults', 'FMRI');
        spm_jobman('run', jobs, inputs{:});

    end % iMod
end % iWho
