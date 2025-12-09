s.netid='miriamw';

s.atype = 'mstarg_nofiltmask';
s.descrip = 'Target Mental States Study - 25 ms, 3 targs';

s.studydir = ['/jukebox/scratch/miriamw/mstarg_share/']; %[compj compf 'miriamw/ms/']; % study directory

% conditions
s.targets = {'SELF', 'CLOSE', 'FAR'};
s.ms = 1:25;
s.targnum = length(s.targets);
s.msnum = length(s.ms);
s.condnum = s.targnum*s.msnum;
s.pcs = 1:4;
s.pcnum = length(s.pcs);
s.inddiffs = {'ASQ','Lon','Anx','Int'}; % individual differences: ASQ, Loneliness, Anxiety, Intention

% paths and directories
s.glmdir=['analysis' filesep s.netid filesep 'glm' filesep 'glm_mvpa_nofilt' filesep];
s.glmmaskdir = ''; % set to '' if you do not want to use the masks
s.crossdir = ['crossbrain' filesep s.atype filesep];
s.mvpadir = ['mvpa' filesep s.atype filesep];
s.searchdir = ['searchlight' filesep s.atype filesep];
s.behavdir = ['behavioral' filesep];
s.rfxdir = ['rfx' filesep s.atype filesep];
s.anovadir = ['anova' filesep];

% subfolders
s.targdir= ['targs' filesep];
s.stabdir = ['stab' filesep];
s.repdir = ['rep' filesep];
s.indivdir = ['indiv' filesep];

% reference volume
s.refvol = [s.glmdir filesep 's03' filesep 'con_0002.nii'];

% fix spurious correlations
fsc.mult=3; %3
fsc.endi=220;%mult*(75-1); %220=mult*73
fsc.endj=223; %223=mult*73+mult

% contrast selections
s.conmult=3;
s.conoffset=0;

% searchlight
s.searchsize = 4; % searchlight radius (in voxels)

s.pkgdir = [filesep 'jukebox' filesep 'tamir' filesep 'pkg' filesep];
addpath([s.pkgdir 'spm12'])
addpath([s.pkgdir 'NIfTI'])
addpath([s.pkgdir 'MatlabTFCE'])
addpath([s.pkgdir 'MatlabTFCE' filesep 'parfor_progress'])
addpath([s.pkgdir 'PSNL_funcs'])
addpath([s.studydir s.anovadir])
addpath([s.studydir s.mvpadir])
addpath([s.studydir 'GLM'])
