function run_GLM_pfile(subs,pfile)
% declare the project folder global to pass to other scripts
global owd
% declare the realignment matrix variable global to pass to other scripts
global realigns

run(pfile)
if subs==9999
	run_subs=[3:6 8:11 13:14 16:23 25:34 37:40 42:44];
else
	run_subs=subs;
end
disp(subs)
disp(pfile)

prep_dir=['prep' filesep glm.prep_name]; %['prep' filesep 'MVPA_prep' filesep];
ons_dir=['auxil' filesep 'onsets' filesep glm.ons_dir filesep];

cd(owd)
cd(prep_dir)
sn = length(run_subs);
subs = {};
for i=1:sn
    snum=run_subs(i);
    substr = ['s' num2dubstr(snum)];
    subs{i} = substr;
    datafiles = dir([substr filesep 'epi_r*.nii*']);            
    for j = 1:length(datafiles)
        runstr = datafiles(j).name(6:7);
        parfile = dir([substr filesep '*RUN' runstr '*.par']);
        d = importdata([substr filesep parfile.name]); 
        realign{i}{j} = d;
        disp(['loaded file ' parfile.name])
    end
    disp(['finished loading files for subject ' substr])
end

if run_onsets
    % create onset files
    disp(['running onsets with ' glm.ons_fname]);
    run(glm.ons_fname);
end

cd([owd 'GLM'])
for s = 1:length(subs)
    disp(['starting spm12w_glm_compute on subject' subs{s}])
    realigns = realign{s};
    spm12w_glm_compute('sid',subs{s},'glm_file',pfile);
    disp(['spm12w_glm_compute finished for sub ' subs{s}])
end

for s = 1:length(subs)
    disp(['starting spm12w_glm_contrast on subject' subs{s}])
    spm12w_glm_contrast('sid',subs{s},'glm_file',pfile);
    disp(['spm12w_glm_contrast finished for sub ' subs{s}])
    mask_contrasts(subs{s},pfile)
end

return
