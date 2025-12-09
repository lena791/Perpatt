function tfce_targ(pfile)


s.subs = [3:6 8:11 13:14 16:23 25:34 37:40 42:44]; % vector of subjects to process (all)
disp(s.subs)
disp(pfile)
run(pfile)

%% settings
s.inputdir = [s.searchdir s.targdir];
s.savedir = [s.rfxdir s.targdir];

tic
%% load images
% disp('Starting analysis of overall space...')

% targimgs = cell([length(s.targets) 1]);
% for t = 1:length(s.targets)
%     f = 1;
%     for sub = s.subs
%         fname = [s.studydir s.inputdir 's' num2dubstr(sub) '_' s.atype '_' s.targets{t} '_mean.img'];
%         disp(['loading ' fname])
%         files(f) = dir(fname);
%         f = f+1;
%     end
%     fn = length(files);
%     for i = 1:fn
%         curnii = load_nii([s.studydir s.inputdir files(i).name]);        
%         svol = NaN(size(curnii.img));
%         spm_smooth(curnii.img, svol, 3);
%         svol(isnan(curnii.img)) = NaN;
%         if i == 1
%             bsize = size(curnii.img);
%             imgs = NaN([bsize fn]);
%         end
%         imgs(:,:,:,i) = svol;
%     end
%     mask = sum(imgs == 0 | isnan(imgs),4)==0;
%     imgs(~mask) = 0;

%     targimgs{t} = imgs;
%     disp(['target ' s.targets{t} ' (' num2str(t) '/' num2str(length(s.targets)) ') done'])
% end
% %% perform correction
% cd([s.studydir s.savedir])
% disp('running corrected one-way repeated measures ANOVA')
% pcorr = matlab_tfce('rm_anova1',1,targimgs,[],[],10000,2,.5,6,.1);  % matlab_tfce_rm_anova1(targimgs,10000,2,.5,6,.1);
% curnii.img = 1-pcorr;
% fname = [s.studydir s.savedir 'targ_' s.atype '_pcorr_tfce.nii'];
% save_nii(curnii,fname);
% disp(['saved ' fname])
% disp('Finished 1-way ANOVAs across targets.')
% toc
disp('Starting 1-way ANOVAs across targets per PC...')
for p = 2:4
    targimgs = cell([length(s.targets) 1]);
    for t = 1:length(s.targets)
        f = 1;
        for sub = s.subs
            files(f) = dir([s.studydir s.inputdir 's' num2dubstr(sub) '_' s.atype '_targ' s.targets{t} '_pc' num2dubstr(p) '.img']);
            f = f+1;
        end
        fn = length(files);
        for i = 1:fn
            curnii = load_nii([s.studydir s.inputdir files(i).name]);        
            svol = NaN(size(curnii.img));
            spm_smooth(curnii.img, svol, 3);
            svol(isnan(curnii.img)) = NaN;
            if i == 1
                bsize = size(curnii.img);
                imgs = NaN([bsize fn]);
            end
            imgs(:,:,:,i) = svol; 
            disp(['sub ' num2str(i) '/' num2str(length(s.subs))])
        end
        mask = sum(imgs == 0 | isnan(imgs),4)==0;
        imgs(~mask) = 0;
        
        targimgs{t} = imgs;
        disp(['target ' s.targets{t} ' (' num2str(t) '/' num2str(length(s.targets)) ') for pc ' num2str(p) '/4 done'])
    end
    
    %% perform targ correction
    pcorr = matlab_tfce('rm_anova1',1, targimgs,[],[],10000,2,.5,6,.1);

    curnii.img = 1-pcorr;
    fname = [s.studydir s.savedir 'targ_' s.atype '_pcorr_tfce_pc' num2dubstr(p) '.nii'];
    save_nii(curnii,fname);
    disp(['saved ' fname])

    toc
    cd(s.studydir)
end
disp('Finished 1-way ANOVAs across targets per PC.')

disp('\nfinished!')

