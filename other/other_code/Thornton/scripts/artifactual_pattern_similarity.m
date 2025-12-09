%% load data
% sanity_check.m
cd('E:\Documents\MATLAB\ms2\stab_testing_1.4.17\contrasts\all_cons')
files = dir('*nii');
ncond = length(files);
for i = 1:ncond
    curnii = load_nii(files(i).name);
    if i == 1
        imgs = NaN([size(curnii.img) ncond]);
    end
    imgs(:,:,:,i) = curnii.img;
end

%% extract brain
mask = sum(isnan(imgs),4) ~= ncond;
nvox = sum(mask(:));
allbrain = NaN(nvox,ncond);
for i = 1:ncond
    curimg = imgs(:,:,:,i);
    allbrain(:,i) = curimg(mask);
end
%% correlate wholebrain patterns
cb = corr(allbrain);
imagesc(cb)
%%
%[~,~,stats] = ttest(imgs(:,:,:,1:25),imgs(:,:,:,26:50),'dim',4);
[~,~,stats] = ttest(imgs(:,:,:,26:50),imgs(:,:,:,51:75),'dim',4);
%%
imagesc(stats(:,:,40))
%%
outnii = curnii;
outnii.img = stats;
%save_nii(outnii,'self-close-ttest.nii')
save_nii(outnii,'close-far-ttest.nii')

%%
d = importdata('mental_states_scanner_v2_3.csv');
ons = str2double(d.textdata(:,1));
ons = ons(1:75);
b = zeros(460,1);

%%

load SPM
%%
dm = SPM.xX.nKX;
imagesc(dm);

%
imagesc(corr(dm(1:3:225,1:3:225)))
imagesc(corr(dm(1:225,1:225)))
%%
fake = randn(2508,10000);
betas = zeros(1000,75);
for i = 1:10000
    b = regress(fake(:,i),dm);
    betas(i,:) = b(1:3:225);
    disp(i)
end
%%
cbetas = corr(betas);
imagesc(cbetas,[-.15,.15])
%%
tmod = zeros(75);
tmod(1:25,1:25) = 1;
tmod(26:50,26:50) = 1;
tmod(51:75,51:75) = 1;

lt = tril(ones(75),-1)==1;

cfake = corr(tmod(lt),cbetas(lt));

%%
cb1 = corr(betas(1:5000,:));
cb2 = corr(betas(5001:10000,:));
corr(tmod(lt),cb1(lt))
corr(tmod(lt),cb2(lt))
corr(cb1(lt),cb2(lt))


%%
cdm =corr(dm(1:3:225,1:3:225));
[~,~,residuals] = regress(cbetas(lt),[ones(2775,1) cdm(lt)]);

corr(residuals,tmod(lt))

corr(cdm(lt),tmod(lt))

plot(cdm(lt).^2,cbetas(lt),'.')
corr(abs(cdm(lt)),cbetas(lt))

%% partial correlations
cpm = zeros(75);
for i = 1:3:220
    for j = (i+3):223
        sel = zeros(255,1);
        sel(i) = 1;
        sel(j) = 1;
        sel = sel==1;
        pdm = dm(:,~sel);
        [~,~,resid1] = regress(dm(:,i), pdm);
        [~,~,resid2] = regress(dm(:,j), pdm);
        cpm(i,j) = corr(resid1,resid2);
    end
    disp(i)
end
%%
rcpm = cpm(1:3:220,1:3:223);
rcpm = [rcpm;zeros(1,75)];
rcpm = rcpm';
imagesc(rcpm);

plot(rcpm(lt),cbetas(lt),'.')
corr(rcpm(lt),cbetas(lt))

%% 
fix = importdata('cpm_matrix.csv');
data = importdata('gcormat_all.csv');
%%

mdata = mean(data,2);
imagesc(squareform(mdata))
%% 
lt = tril(ones(75),-1)==1;
sel = repmat([1,26,51],1,25) + sort(repmat(1:25,1,3)) - 1;
rsel = [1:3:75 2:3:75 3:3:75];
tmod = zeros(75);
tmod(1:25,1:25) = 1;
tmod(26:50,26:50) = 1;
tmod(51:75,51:75) = 1;
tmod = tmod(sel,sel);
intsel = tril(tmod(rsel,rsel),-1)==1;
ontsel = tril(tmod(rsel,rsel)==0,-1);
    msmat = zeros(75);
    for m=1:25
        msmat((1:3)+(m-1)*3,(1:3)+(m-1)*3)=1;
    end
    msmat(eye(75)==1)=0;
%%
rfix = zeros(size(fix));
for i = 1:35
    fmat = squareform(fix(:,i));
    %fmat(ontsel) = mean(fmat(ontsel)); %experimental - mean replacement
    fmat = fmat(sel,sel);
    rfix(:,i) = squareform(fmat);
end
imagesc(corr(data,rfix))


%%
dfix = zeros(size(data));
for i = 1:35
    [~,~,dfix(:,i)] = regress(data(:,i),[ones(2775,1) rfix(:,i)]);
end

% fisherz =@(r) .5.*log((1+r)./(1-r));
% dfix = zeros(size(data));
% for i = 1:35
%     [~,~,dfix(:,i)] = regress(-fisherz(1-data(:,i)),[ones(2775,1) fisherz(rfix(:,i))]);
% end

%%
uncor = corr(tmod(lt),-data);
mean(uncor)/std(uncor)

fcor = corr(tmod(lt),-dfix);
mean(fcor)/std(fcor)

%% white matter data
data = importdata('avgdis_targsel_wm.csv');
dfix = zeros(size(data));
for i = 1:35
    [~,~,dfix(:,i)] = regress(data(:,i),[ones(2775,1) rfix(:,i)]);
end
% for i = 1:35
%     [~,~,dfix(:,i)] = regress(data(:,i),[ones(2775,1) mean(rfix,2)]);
% end
%%
uncor = corr(tmod(lt),-data);
mean(uncor)/std(uncor)

fcor = corr(tmod(lt),-dfix);
mean(fcor)/std(fcor)
%mean(dfix(tmod(lt)==1,:))-mean(dfix(tmod(lt)==0,:))
%%
rbetas = zeros(35,2);
for i = 1:35
    bs = regress(data(:,i),[ones(2775,1) tmod(lt) msmat(lt)]);
    rbetas(i,:) = bs(2:3);
end
mean(rbetas)./std(rbetas)
[~,p] = ttest(rbetas(:,2))
%%
plot(rfix(tmod(lt)==1,1),data(tmod(lt)==1,1),'.g')
hold on
plot(rfix(tmod(lt)==0,1),data(tmod(lt)==0,1),'.b')
figure
plot(rfix(tmod(lt)==1,1),dfix(tmod(lt)==1,1),'.g')
hold on
plot(rfix(tmod(lt)==0,1),dfix(tmod(lt)==0,1),'.b')
hold off
%%
corr(rfix(tmod(lt)==1,1),dfix(tmod(lt)==1,1))
mean(dfix(tmod(lt)==0,:)) - mean(dfix(tmod(lt)==1,:))
mean(rfix(tmod(lt)==0,:)) - mean(rfix(tmod(lt)==1,:))
%%
plot(mean(rfix(tmod(lt)==1,:),2),mean(data(tmod(lt)==1,:),2),'.g')
hold on
plot(mean(rfix(tmod(lt)==0,:),2),mean(data(tmod(lt)==0,:),2),'.b')
figure
plot(mean(rfix(tmod(lt)==1,:),2),mean(dfix(tmod(lt)==1,:),2),'.g')
hold on
plot(mean(rfix(tmod(lt)==0,:),2),mean(dfix(tmod(lt)==0,:),2),'.b')
hold off

%%
resm = squareform(mean(dfix,2));
%resm = squareform(dfix(:,8));
imagesc(resm(rsel,rsel))

%%
resm1 = mean(dfix(:,1:17),2);
resm2 = mean(dfix(:,18:35),2);
plot(resm1,resm2,'.')
corr(resm1,resm2)
%%
resm1 = squareform(resm1);
resm2 = squareform(resm2);
resm1 = resm1(rsel,rsel);
resm2 = resm2(rsel,rsel);
plot(resm1(intsel),resm2(intsel),'.')
corr(resm1(intsel),resm2(intsel))
%%
sbetas = zeros(75,75);
for j = 1:10
    fake = randn(2508,100) + repmat(randn(2508,1),1,100);
    betas = zeros(100,75);
    for i = 1:100
        b = regress(fake(:,i),dm);
        betas(i,:) = b(1:3:225);
        disp(i)
    end
    cbetas = corr(betas);
    sbetas = sbetas + cbetas;
end
sbetas(eye(75)==1) = 1;
dissmatrix = squareform(1 - sbetas)';
%%
dissmatrix = squareform(1 - cbetas)';
[~,~,resid] = regress(dissmatrix,[ones(2775,1) cpm]);
dissmatrix = resid;

%% check if it works
lt = tril(ones(75),-1)==1;

tmod = zeros(75);
tmod(1:25,1:25) = 1;
tmod(26:50,26:50) = 1;
tmod(51:75,51:75) = 1;

corr(cbetas(lt),tmod(lt))
corr(cbetas(lt),cpm)
corr(dissmatrix,tmod(lt))

%%
[~,~,x] = regress(mean(dfix,2),[ones(2775,1) mean(rfix,2)]);
imagesc(squareform(x))
corr(mean(data,2),tmod(lt))
corr(mean(dfix,2),tmod(lt))
corr(x,tmod(lt))