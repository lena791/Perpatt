function generate_cpms(pfile)
% generate_cpms.m
disp('generate_cpms.m')
run(pfile)

s.subs=[3:6 8:11 13:14 16:23 25:34 37:40 42:44];

disp(s.subs)
disp(pfile)


s.all = 1:(s.msnum*s.targnum); % vector of all conditions
s.savedir = s.glmdir;

%% auxiliarity function calls

% preallocate matrix
cpmmat = NaN(length(s.all)*(length(s.all)-1)/2,length(s.subs));

%% main analysis loop
tic
sn=1; % subject index
for sub = s.subs
    subid = ['s' num2dubstr(sub)];
    cd([s.studydir s.glmdir subid]);
    disp(['running fix_spurious_correlations on subject ' subid ' in folder:'])
    disp(pwd)
    cpm = fix_spurious_correlations_pfile(pfile);
    disp('finished running fix_spurious_correlations')
    cpmmat(:,sn)=cpm;
    sn = sn + 1;
    disp(['Done with subject ' num2str(sn-1) '/' num2str(length(s.subs))])
    toc
end
fname = [s.studydir s.savedir 'cpm_matrix.csv'];
csvwrite(fname, cpmmat);
disp(['saved ' fname])
return
