%% General Setup
subNum = 1:32;

Drc.base = '/projects/crunchie/frolichs/perpatt';
Drc.beha = '/perpatt_BEHA';
Drc.post = '/PP_post_sca_';
Drc.simi = '/PP_simi_sca_';
Drc.save = '/perpatt_analysis/behavioral';

self_rate = zeros(40, subNum(end));
othr_rate = zeros(40, subNum(end));
comb_rate = zeros(80, subNum(end));
simi_rate = zeros(40,40, subNum(end));

load([Drc.base, Drc.save, '/PP_adjectives_40.mat'], 'adjectives_80_to_40')
%% Loop over all participants
for iPar = subNum
    %% Calculate the explicit similarity ratings
    part = [Drc.simi, num2str(iPar)];
    dataSimi = load([Drc.base, Drc.beha, part, '/', part, '.mat'], 'd');
    
    rowStart = 2;
    for iCol = 1:39
        for iRow = rowStart:40
            simi_rate(iRow,iCol,iPar) = dataSimi.d.data{1}(dataSimi.d.data{1}(:,3) == iCol & dataSimi.d.data{1}(:,4) == iRow,5);
        end
        rowStart = rowStart + 1;
    end

    %% Get the self & other ratings
    part = [Drc.post, num2str(iPar)];
    dataRate = load([Drc.base, Drc.beha, part, '/', part '.mat'], 'd');
    
    self = sortrows(dataRate.d.data{1,1},3);
    self_rate(:,iPar) = self(logical(adjectives_80_to_40),4);
    
    othr = sortrows(dataRate.d.data{1,2},3);
    othr_rate(:,iPar) = othr(logical(adjectives_80_to_40),4);
    
    comb_rate(:,iPar) = [self_rate(:,iPar); othr_rate(:,iPar)];
    
end

%% Calculate the similarity based on self & other ratings
Simi.self = corr(self_rate', 'rows', 'pairwise');
Simi.othr = corr(othr_rate', 'rows', 'pairwise');
Simi.comb = corr(comb_rate', 'rows', 'pairwise');
figure; imagesc(Simi.self); title('Similarities from self ratings')
figure; imagesc(Simi.othr); title('Similarities from other ratings')
figure; imagesc(Simi.comb); title('Similarities from combination of self & other ratings')

%% Get the mean of the explicit similarity ratings
Simi.expl = mean(simi_rate,3);
figure; imagesc(Simi.expl); title('Mean of explicit similarity ratings');

%% Save the correlation matrices
% Simi.self = correlation over participant self-ratings (40x40)
% Simi.othr = correlation over participant other-ratings (40x40)
% Simi.comb = correlation over participant self- & other-ratings (80x80)
% Simi.expl = mean of explicit similarity ratings (40x40, only bottom half)

save([Drc.base, Drc.save, '/beha_simil'], 'Simi')
