src_dir = 'G:\Perpatt_Preprocessed';
dst_dir = 'F:\PerPatt_clean';
fs      = filesep;
nPar = 32;

for iP = 2:nPar
    subNum = print_runName('',iP);
    part_fold = ['sub-' subNum];
    for iR = 1:5
        runNum = print_runName('run',iR);
        src = dir([src_dir fs part_fold fs 'func' fs part_fold '_run-' runNum fs '*.txt']);
        dst = [dst_dir fs part_fold fs part_fold '_run-' runNum];

        copyfile([src.folder fs src.name], dst)

    end
end