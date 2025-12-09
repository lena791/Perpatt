%% adapted 
close all
clear all

% Recipe_fMRI_searchlight
%
% Cai Wingfield 11-2009, 2-2010, 3-2010, 8-2010
%__________________________________________________________________________
% Copyright (C) 2010 Medical Research Council


%% folders, etc
fs          = filesep;
dir_base    = '/projects/crunchie/korn/HH_MonoRSA_TOOL_1'; % 'C:\HAMBURG\HH_MonoRSA_TOOL_1';
dir_model   = 'stats_b_5_s_40_hh_m_2';

%% Subjects
sub_vec        = 29:30; % [1:4,6:10,12:25,27:30];

%%%%%%%%%%%%%%%%%%%%
%% Initialisation %%
%%%%%%%%%%%%%%%%%%%%

toolboxRoot = [dir_base fs 'rsatoolbox']; addpath(genpath(toolboxRoot)); % Catch sight of the toolbox code
userOptions = defineUserOptions();

%% change userOptions
% fullBrainVols
userOptions.analysisName        = 'MonoRSA';
userOptions.rootPath            = [ dir_base fs 'ANA_8' ];
for i_sub = 1:length(sub_vec)
    userOptions.subjectNames{1,i_sub}   = ['s' num2str(sub_vec(i_sub))];
    % userOptions.subjectNames{1,2}   = 's2';
end
userOptions.betaPath            = [ dir_base fs 'DATA_1' fs dir_model fs '[[betaIdentifier]]' ];
userOptions.conditionLabels     = {};
for i_con = 1:80
    userOptions.conditionLabels     = [userOptions.conditionLabels, ['c' num2str(i_con)]];
end

% binaryMasks_nS
userOptions.maskPath            = [ dir_base fs 'MASK_1' fs dir_model ];
userOptions.maskNames           = {'mask'};

% models
% load data
% save( 'MonoRSA_search_data_v1', 'source', 'SE_r', 'OT_r', 'DE_r', 'AD_d' )
load( [dir_base fs 'SCRIPTS_1' fs  'MonoRSA_search_all_data_v1.mat'] )
% load( [dir_base fs 'SCRIPTS_1' fs  'MonoRSA_search_online_data_v1.mat'] )
% based on online & lab data with pos-neg are oringial
rawModels.modelRDMs1           = turne_r;
% self version 3 ( based on online data with turned around negative ratings  )
rawModels.modelRDMs2           = rater_r;
% glove
rawModels.modelRDMs3           = glove_r;
% Levenshtein
rawModels.modelRDMs4           = Leven;
% dlex
rawModels.modelRDMs5           = dlexD;


% fMRISearchlight
userOptions.voxelSize           = [3 3 3];
userOptions                     = rmfield(userOptions,'structuralsPath'); % remove structuralsPath
userOptions.searchlightRadius   = 15;

%%%%%%%%%%%%%%%%%%%%%%
%% Data preparation %%
%%%%%%%%%%%%%%%%%%%%%%

fullBrainVols   = fMRIDataPreparation( MonoRSA_betaCorrespondence_cwk_v1, userOptions );
binaryMasks_nS  = fMRIMaskPreparation( userOptions );

%%%%%%%%%%%%%%%%%%%%%
%% RDM calculation %%
%%%%%%%%%%%%%%%%%%%%%

% models          = constructModelRDMs( modelRDMs(), userOptions );
models          = constructModelRDMs( rawModels, userOptions );

%%%%%%%%%%%%%%%%%
%% Searchlight %%
%%%%%%%%%%%%%%%%%
tic
% fMRISearchlight( fullBrainVols, binaryMasks_nS, models, 'SPM', userOptions );
fMRISearchlight( fullBrainVols, binaryMasks_nS, models, MonoRSA_betaCorrespondence_cwk_v1, userOptions );
toc
% % post-processing
% bb = nMaps_nS.s1.mask;
% dd = rMaps_nS.modelRDMstest1.s1.mask;
% ee = double( dd > 0.25 );
% 
% % plotting
% title_line = 'test';
% plot_brain_slices_v3( ee, title_line )


