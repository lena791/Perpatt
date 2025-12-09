% spm12w r6225
% Parameters file for 1st level glm analysis and 2nd level rfx analysis
% Last updated: April, 2015
% =======1=========2=========3=========4=========5=========6=========7=========8

% User name
global realigns;
glm.username = 'miriamw';

% Paths and names
global owd;
owd = '/scratch/miriamw/mstarg_share/';
glm.study_dir = owd;
glm.prep_name = 'MVPA_prep';
glm.glm_name = 'glm_mvpa_nofilt';
glm.ons_dir  = 'MVPA';

% onsets
run_onsets = 0; % 1=yes, 0=no
glm.ons_fname = 'MSclass_mvpa_onsets.m';

% GLM Onsets File Specifications
glm.runsplit    = 0;   % Seperate GLM per run?
glm.design_only = 0;   % Design only (i.e., no data)
glm.outliers    = 0;   % Include outlier as nuissance in GLM  
glm.duration    = 0;   % Event/Block Duration (same units as glm.time). 
                       % Dur files will override.
glm.move = 1;

% bold stats
glm.tr = 2.25;
glm.nses = 12;
glm.nvols = ones(1,glm.nses)*209;
glm.hrf = 'hrf (with time and dispersion derivatives)';
glm.ra = realigns;

% GLM Conditions (seperate by commas)
targets = {'SELF', 'CLOSE', 'FAR'};
numms = 25;  % number of states
for i = 1:length(targets)
    for j = 1:numms
        glm.events{j+((i-1)*numms)} = ['tar' targets{i} '_ms' num2dubstr(j)];
    end
end
glm.blocks     = {};
glm.regressors = {};

% GLM Parametric modualtors - Special keyword: 'allthethings'
glm.parametrics = {}; 

% GLM Model Inclusions - 1=yes 0=no
glm.include_run = 1:glm.nses; % Specify run to model: 'all' or runs (e.g. [1,3])
glm.use_smooth  = 1;     % Run GLM on: 1 = smoothed, 2 = unsmoothed
glm.cleanupzip = 0;

% GLM Contrasts - Numeric contrasts should sum to zero unless vs. baseline
%               - String contrasts must match Condition names.
%               - String contrast direction determine by the placement of 'vs.'
%               - Special keywords: 'housewine' | 'fir_bins' | 'fir_hrf'
% Note that the housewine's allVSbaseline will skip pmods but is not savy
% to complex designs (i.e., where you want all conditions VS baseline but
% not your user supplied regressors under glm.regressors, so in those cases
% you should create your own allVSbaseline and refuse the housewine). 
glm.con.housewine = 'housewine';
% for i = 1:length(glm.events)
%     glm.con.(glm.events{i}) = glm.events{i};
% end

glm.rfx_name = 'rfx_mvpa';
glm.rfx_conds = {'allVSbaseline'};

% add paths
addpath([owd 'GLM'])
addpath /jukebox/tamir/pkg/PSNL_funcs;
addpath /jukebox/tamir/pkg/spm12w;
addpath /jukebox/tamir/pkg/spm12;
