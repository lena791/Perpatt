%% Rewrite of old analysis by Christoph
% original script: PP_firstlevel_1_1_1
clear 
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks';
sub      = 1:32;
% conNames = {'only_self','only_other','self-other','other-self'};
conNames = {'self-other','pos-neg','interact','selfpos','selfneg','othrpos','othrneg'};
% spm fmri

%% Contrasts
% self and other separately and subtracted from eachother
% selfCon = [0 1 zeros(1,8)];
% othrCon = [0 0 0 1 zeros(1,6)];
% sMoCon  = [0 1 0 -1 zeros(1,6)];
% oMsCon  = [0 -1 0 1 zeros(1,6)];
% conMat  = repmat([selfCon; othrCon; sMoCon; oMsCon],1,5);

self_other = [1 1 -1 -1 zeros(1,6)];
pos_neg    = [1 -1 1 -1 zeros(1,6)];
interact   = [1 -1 -1 1 zeros(1,6)];
idvCon     = [eye(4) zeros(4,6)];
conMat     = repmat([self_other; pos_neg; interact; idvCon],1,5);

%% Run over participants
for n = sub
    subNum = print_runName('Participant', n);
    
    jobs{1}.stats{1}.con.spmmat = {[dir_base fs 'idv_ratings\sub-' subNum '\SPM.mat']};
    for iCon = 1:length(conNames)
        jobs{1}.stats{1}.con.consess{iCon}.tcon.name    = conNames{iCon};
        jobs{1}.stats{1}.con.consess{iCon}.tcon.convec  = conMat(iCon,:);
        jobs{1}.stats{1}.con.consess{iCon}.tcon.sessrep = 'none';
    end
    jobs{1}.stats{1}.con.delete = 1;
    
    outputDir = [dir_base fs 'idv_ratings_23.03.2023\sub-' subNum];
    mkdir(outputDir);
    cd(outputDir);

    % save and run job
    save contrasts.mat jobs
    spm_jobman('run','contrasts.mat');
    clear jobs
end % end subject
