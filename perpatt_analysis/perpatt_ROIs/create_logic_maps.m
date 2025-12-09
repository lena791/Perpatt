% Creating logical maps out of the nifti files
roi_base = 'E:\New data\perpatt\perpatt_analysis\perpatt_ROIs';

% Change this one to create a new logical ROI
roi_name = 'rv1.nii';

%% Create the logical map of the ROI
roi_dir = [roi_base '\' roi_name];
roiMask = spm_read_vols(spm_vol(roi_dir));
roiMask = logical(roiMask);
% Save with the same name but as .mat file
save([roi_base '\' strrep(roi_name, '.nii','.mat')],'roiMask')