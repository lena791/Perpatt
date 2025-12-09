%% Create contrasts for each beta separately
clear 
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\RSA';
sub      = 1:32;
conMat   = eye(435);
% spm fmri

%% Run over participants
for n = sub
    subNum = print_runName('Participant', n);
    
    jobs{1}.stats{1}.con.spmmat = {[dir_base fs 'itemBetaUnsmooth\sub-' subNum '\SPM.mat']};
    for iCon = 1:length(conMat)
        jobs{1}.stats{1}.con.consess{iCon}.tcon.name    = ['con_' strValwZeros(iCon,4)];
        jobs{1}.stats{1}.con.consess{iCon}.tcon.convec  = conMat(iCon,:);
        jobs{1}.stats{1}.con.consess{iCon}.tcon.sessrep = 'none';
    end
    jobs{1}.stats{1}.con.delete = 1;

    outputDir = [dir_base fs 'itemBetaUnsmooth\sub-' subNum];
%     mkdir(outputDir)
    cd(outputDir);

    % save and run job
    save contrasts.mat jobs
    spm_jobman('run','contrasts.mat');
    clear jobs
end % end subject
