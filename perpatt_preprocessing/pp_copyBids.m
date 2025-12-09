% copyBids(numPar, parBegin, parEnd)
% Copies all the files you need: func (minus dummy), anat, fmap to new folder
% Will output what participant and session is currently running
% If there are a third and fourth variable [parBegin parEnd] copyBids will run between
% these participants

function pp_copyBids(nPar, varargin)
% From Christoph
tran_fol = [ 8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	116
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    9	10	11	12	13	14	15	16
    13	14	15	16	17	18	19	20
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	16
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    17	18	19	20	21	22	23	24
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	106
    8	9	10	11	12	14	15	16
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	15
    8	9	10	11	12	13	14	106];

% Addition from Koen, ask Christoph if this is correct
tran_fol(25,3:8) = 11:16;

% Added for specific runs of participants
if nargin == 3
    if varargin{1} <= varargin{2}
        partLoop = varargin{1}:varargin{2};
    else
        error('For specific runs of participants the first argument must be smaller than the second')
    end
else
    partLoop = 1:nPar;
end

% Some standards
fs   = filesep;
dir_ses_orig = 'G:\perpatt_raw\PP_FMRI_RAW';
dir_ses_dest = 'G:\perpatt\perpatt_bids';
ori_name = 'PP_sub_';
ori_fold = 'ses_';
par_name = 'sub-';
ses_name = '_run-';

% Make the destination folder if it doesn't exist yet
if ~exist(dir_ses_dest, 'dir'); mkdir(dir_ses_dest); addpath(dir_ses_dest); end

% Loop over the participants, create a folder for the dummies and move them
% there. By checking with regexp you cannot accidentally delete them.
for iPar =  partLoop
    subNum = print_runName('Copying', iPar);
    
    %% Creating right path names etc
    dir_par_dest = [dir_ses_dest fs par_name subNum];
    dir_par_orig = [dir_ses_orig fs ori_name num2str(iPar)];
    
    mkdir(dir_par_dest)
    for iCreate = {'func', 'fmap', 'anat', 'fmap/fmap-01', 'fmap/fmap-02'}
        mkdir([dir_par_dest fs iCreate{1}])
    end
        
    %% Copying anatomical files
    disp('Copying anatomical files')
    dir_anat = dir([dir_par_orig fs ori_fold num2str(tran_fol(iPar,8)) fs 'sPRISMA*']);
    copyfile([dir_anat.folder fs dir_anat.name], [dir_par_dest fs 'anat'])

    
    %% Copying field map files
    disp('Copying field map files')
    for iFMap = 1:2
        dir_fmap = dir([dir_par_orig fs ori_fold num2str(tran_fol(iPar,iFMap)) fs 'sPRISMA*']);
        
        if size(dir_fmap,1) == 2
            copyfile([dir_fmap(1).folder fs dir_fmap(1).name], [dir_par_dest fs 'fmap' fs 'fmap-01'])
            copyfile([dir_fmap(1).folder fs dir_fmap(2).name], [dir_par_dest fs 'fmap' fs 'fmap-01'])
        else
            copyfile([dir_fmap(1).folder fs dir_fmap(1).name], [dir_par_dest fs 'fmap' fs 'fmap-02'])
        end
    end
    
    %% Copying EPI files
    for iEpi = 3:7
        % Create the directory
        sesNum = ['0' num2str(iEpi-2)];
        disp(['Session: ' sesNum])
        dir_sub = [par_name subNum ses_name sesNum];
        mkdir([dir_par_dest fs 'func' fs dir_sub])
        
        % I want to skip the first 2(!) dummy scans
        lExp  = '0000[3-9]|000[1-9][0-9]|00[1-3][0-9][0-9]|004[1-3][0-9]';
        lExp2 = '00000[3-9]|0000[1-9][0-9]|000[1-3][0-9][0-9]|0004[1-3][0-9]';
        expr = ['fPRISMA.*\-*-' lExp '-' lExp2 '-\d*\d*.nii$'];
        realScans = spm_select('List', [dir_par_orig fs ori_fold num2str(tran_fol(iPar,iEpi))], expr);
        
        copyOri = [repmat([dir_par_orig fs ori_fold num2str(tran_fol(iPar,iEpi)) fs], size(realScans,1), 1), realScans];
        
        for iCp = 1:size(realScans,1)
            copyfile(copyOri(iCp,:), [dir_par_dest fs 'func' fs dir_sub])
        end
    end
    disp('')
    
end