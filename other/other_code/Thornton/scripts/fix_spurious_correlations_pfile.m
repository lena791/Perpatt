function cpm = fix_spurious_correlations_pfile(pfile)

disp(pfile)
run(pfile)

%% load data
load SPM % load design matrix from particular participant 
dm = SPM.xX.nKX; % extract design matrix from loaded object
[x,y]=size(dm);
disp(y)
%% calculate predicted pattern similarity matrix
cpm = zeros(75);
% loops cycle through each unique pair of meaningful regressors (but all
% regressors must be included in analysis)
% mult=1; %3
% endi=74;%mult*(75-1); %220=mult*73
% endj=75; %223=mult*73+mult
for i = 1:fsc.mult:fsc.endi
    for j = (i+fsc.mult):fsc.endj
        % calculate selector for two regressor in question
        sel = zeros(y,1);
        sel(i) = 1;
        sel(j) = 1;
        sel = sel==1;
        % extract part of design matrix that does not include these two
        pdm = dm(:,~sel);
        % regress out influence of rest of design matrix on the regressors
        [~,~,resid1] = regress(dm(:,i), pdm);
        [~,~,resid2] = regress(dm(:,j), pdm);
        % correlate their residuals (equivalent to partial correlation) and
        % store in object
        cpm(i,j) = corr(resid1,resid2);
    end
    disp(['finished comparing ms ' num2dubstr((i-1) / fsc.mult + 1) '/' num2str(length(1:fsc.mult:fsc.endi)) ' to all other mental states'])
end
%% ...
cpm = cpm(1:fsc.mult:fsc.endi,1:fsc.mult:fsc.endj);
cpm = [cpm;zeros(1,75)];

% transpose the cpm array to move values to lower triangular component
cpm = cpm';

% set diagonal to 0
cpm(logical(eye(size(cpm))))=0;

% use squareform to copy lower triangle into upper triangle (now cpm is a symmetrical matrix)
cpm = squareform(cpm); % vectorize
cpm = squareform(cpm); % matricize

sel=repmat([1,26,51],1,25) + sort(repmat(1:25,1,3)) - 1;
cpm=cpm(sel,sel);

% vectorize lower triangular component, and save
cpm = squareform(cpm);
% transpose so that cpm is a column vector rather than a row vector
cpm = cpm';
%size(cpm)
return

% amend other scripts (e.g. generate similarity) to import the cpm for each
% participant. Each time a 75x75 pattern dissimilarity matrix is calculated
% regress out the cpm before proceeding:
% [~,~,resid] = regress(dissmatrix,[ones(2775,1) cpm]);
% dissmatrix = resid;
