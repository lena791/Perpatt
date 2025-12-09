%% adapted from SE_RSA_v2 & getonsets_monopoly_RSA_5_40_hh_1_uni
clear all
close all
fs                  = filesep;
dir_base            = 'G:\HH_ZURICH_1\HH_MONOPOLY_RSA';
dir_analysis_base   = 'ANALSYS_1';

number_of_analysis_behaviour    = '5';
number_of_analysis_scanner      = '40_hh';
number_of_analysis_model        = '2';
which                           = '3'; % '2';
vers                            = '1';

dir_analysis        = ['analysis_behaviour_' number_of_analysis_behaviour '_scanner_' number_of_analysis_scanner '\'];
scanData            = [dir_base fs dir_analysis_base fs dir_analysis];

sub = [1:4,6:10,12:25,27:30];

addpath('G:\HH_ZURICH_1\HH_MONOPOLY_RSA\MonoRSA_scripts')

% get RSA data
cd('G:\HH_ZURICH_1\HH_MONOPOLY_RSA\ANALSYS_1\PATT_1')
load( ['RES_MonoRSA_' number_of_analysis_scanner '_v_' vers '_con_' which '.mat'] )


for n = 1:length(sub)
    
    sub_string = num2str(sub(n));
    filename_analyis = ['RSA_ana_b_'  number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_s_' sub_string ];
    cd(scanData);
    clear  'RSA';
    load(filename_analyis, 'RSA');
    
    % first ratings ordered according to adjectives in list
    %     FIRST_s(:,n) = RSA.es_s_ff(:,8); % first ratings unconverted negative
    %     FIRST_o(:,n) = RSA.es_o_ff(:,8); % first ratings unconverted negative
    FIRST_s(:,n) = RSA.es_s_ff(:,9); % first ratings CONverted negative
    FIRST_o(:,n) = RSA.es_o_ff(:,9); % first ratings CONverted negative
    %     FIRST_s(:,n) = RSA.es_s_ff(:,61); % desirability ratings
    %     FIRST_o(:,n) = RSA.es_o_ff(:,61); % desirability ratings
    DESIR(:,n) = RSA.es_s_ff(:,61); % desirability ratings
    
end

%% NEO
load( 'adj_NEO_v1.mat' )
%
% FIRST_s_con = [FIRST_s, NEO];
% FIRST_o_con = [FIRST_o, NEO];
%
% FIRST_s_con_sort = sortrows( FIRST_s_con, 28 );
% FIRST_o_con_sort = sortrows( FIRST_o_con, 28 );
%
% FIRST_s = FIRST_s_con_sort(:,1:27);
% FIRST_o = FIRST_o_con_sort(:,1:27);

load('FIRST_s_con_v1.mat')
load('FIRST_s_pil_v1.mat')
load('FIRST_s_BO_ex_v1.mat')
load('ML_profiles_data_v3')

BEER_s_ex_2_con = BEER_s_ex_2;
BEER_s_ex_2_con(41:80,:) = 9-BEER_s_ex_2_con(41:80,:);
FIRST_s_all = [FIRST_s, FIRST_s_pilo, BEER_s_ex_2_con];
figure
imagesc(FIRST_s_all)

[SE_r, SE_p] = corr( FIRST_s_all', 'rows', 'complete' );
% [SE_r, SE_p] = corr( FIRST_s', 'rows', 'complete' );
[OT_r, OT_p] = corr( FIRST_o', 'rows', 'complete' );
[DE_r, DE_p] = corr( DESIR',   'rows', 'complete' );

SE_d = 1-SE_r;
OT_d = 1-OT_r;
DE_d = 1-DE_r;

[SE_r_pos, SE_p_pos] = corr( FIRST_s(  1:40, : )', 'rows', 'complete' );
[OT_r_pos, OT_p_pos] = corr( FIRST_o(  1:40, : )', 'rows', 'complete' );

SE_d_pos = 1-SE_r_pos;
OT_d_pos = 1-OT_r_pos;

[SE_r_neg, SE_p_neg] = corr( FIRST_s( 41:80, : )', 'rows', 'complete' );
[OT_r_neg, OT_p_neg] = corr( FIRST_o( 41:80, : )', 'rows', 'complete' );

SE_d_neg = 1-SE_r_neg;
OT_d_neg = 1-OT_r_neg;

SE_d_plot = SE_d;
for i_h =1:79
    SE_d_plot(i_h,i_h:80) = 2;
end
figure
imagesc(SE_d_plot)
colormap( 'gray' )

figure
imagesc(OT_d)
colormap( 'gray' )


%% plots from matlab
ADJ = load( 'adj_dist_letters_v1.mat' );
adj_quer = ADJ.adjective';
[Y,eigvals] = cmdscale(SE_d);
figure
which_points = 1:80;
col_vec = {'b','g','r','k','m','c'};
for i_c = 1:6
    which_take = NEO == i_c;
    % pos_neg = [zeros(40,1)+1; ones(40,1)+1];
    % for i_c = 1:2
    %     which_take = pos_neg == i_c;
    plot(Y(which_take,1),Y(which_take,2),['o', col_vec{ i_c}])
    hold on
end
% text(Y(which_points,1),Y(which_points,2),adj_quer( [which_points] ))
% text(Y(:,1)+25,Y(:,2),cities)


%% extract lower triangle
L_big = tril(ones(size(SE_r)),-1);
SE_r_tri = SE_r( L_big==1 );
OT_r_tri = OT_r( L_big==1 );
DE_r_tri = DE_r( L_big==1 );

L_small = tril(ones(size(SE_r_pos)),-1);
SE_r_tri_pos = SE_r_pos( L_small==1 );
OT_r_tri_pos = OT_r_pos( L_small==1 );

SE_r_tri_neg = SE_r_neg( L_small==1 );
OT_r_tri_neg = OT_r_neg( L_small==1 );
% Fisher

% Kendall for comparison
[KenSO_a,       KenSO_p]        = corr( SE_r_tri,       OT_r_tri,       'type', 'Kendall', 'rows', 'complete' );
[KenSO_a_pos,   KenSO_p_pos]    = corr( SE_r_tri_pos,   OT_r_tri_pos,   'type', 'Kendall', 'rows', 'complete' );
[KenSO_a_neg,   KenSO_p_neg]    = corr( SE_r_tri_neg,   OT_r_tri_neg,   'type', 'Kendall', 'rows', 'complete' );

figure
scatter( SE_r_tri, OT_r_tri )
figure
scatter( SE_r_tri_pos, OT_r_tri_pos )
figure
scatter( SE_r_tri_neg, OT_r_tri_neg )

% BLUB
%% Now comparison with the masks
for i_mas = 1:mask_size
    clear BA_Y_take
    BA_Y_take = BA_Y_mas{i_mas};
    BA_Y_tri(:,i_mas) = BA_Y_take( L_big==1 );
    [KenS_fmri_s(i_mas,1), KenS_fmri_s(i_mas,2)] = corr( SE_r_tri, BA_Y_tri(:,i_mas), 'type', 'Kendall', 'rows', 'complete' );
    [KenS_fish_s(i_mas,1), KenS_fish_s(i_mas,2)] = corr( fisher_z_cwk(SE_r_tri), fisher_z_cwk(BA_Y_tri(:,i_mas)), 'type', 'Kendall', 'rows', 'complete' );
    
    [KenS_fmri_o(i_mas,1), KenS_fmri_o(i_mas,2)] = corr( OT_r_tri, BA_Y_tri(:,i_mas), 'type', 'Kendall', 'rows', 'complete' );
    [KenS_fish_o(i_mas,1), KenS_fish_o(i_mas,2)] = corr( fisher_z_cwk(OT_r_tri), fisher_z_cwk(BA_Y_tri(:,i_mas)), 'type', 'Kendall', 'rows', 'complete' );
    
    if i_mas == 1
        BA_Y_take_feed = BA_Y_mas{i_mas};
    end
end


%% for each mask take only pos or neg
for i_mas = 1:mask_size
    clear BA_Y_take BA_Y_take_pos BA_Y_take_neg
    BA_Y_take_pos = BA_Y_mas{i_mas}(  1:40,  1:40 );
    BA_Y_take_neg = BA_Y_mas{i_mas}( 41:80, 41:80 );
    
    BA_Y_tri_pos(:,i_mas) = BA_Y_take_pos( L_small==1 );
    [KenS_fmri_s_pos(i_mas,1), KenS_fmri_s_pos(i_mas,2)] = corr( SE_r_tri_pos, BA_Y_tri_pos(:,i_mas), 'type', 'Kendall', 'rows', 'complete' );
    [KenS_fmri_o_pos(i_mas,1), KenS_fmri_o_pos(i_mas,2)] = corr( OT_r_tri_pos, BA_Y_tri_pos(:,i_mas), 'type', 'Kendall', 'rows', 'complete' );
    
    BA_Y_tri_neg(:,i_mas) = BA_Y_take_neg( L_small==1 );
    [KenS_fmri_s_neg(i_mas,1), KenS_fmri_s_neg(i_mas,2)] = corr( SE_r_tri_neg, BA_Y_tri_neg(:,i_mas), 'type', 'Kendall', 'rows', 'complete' );
    [KenS_fmri_o_neg(i_mas,1), KenS_fmri_o_neg(i_mas,2)] = corr( OT_r_tri_neg, BA_Y_tri_neg(:,i_mas), 'type', 'Kendall', 'rows', 'complete' );
    
end


%% load adj_dist_letters_v1
ADJ = load( 'adj_dist_letters_v1.mat' );
adj_dist_tri = ADJ.adj_dist( L_big==1 );
for i_mas = 1:mask_size
    clear BA_Y_take
    BA_Y_take = BA_Y_mas{i_mas};
    BA_Y_tri(:,i_mas) = BA_Y_take( L_big==1 );
    [KenS_fmri_adj(i_mas,1), KenS_fmri_adj(i_mas,2)] = corr( adj_dist_tri, BA_Y_tri(:,i_mas), 'type', 'Kendall', 'rows', 'complete' );
    if i_mas == 6
        BA_Y_take_vis = BA_Y_mas{i_mas};
    end
end

adj_dist_plot = ADJ.adj_dist;
for i_h =1:79
    adj_dist_plot(i_h,i_h:80) = 14;
end
figure
imagesc(adj_dist_plot)
colormap( 'gray' )


[KenSO_adj(1,1), KenSO_adj(1,2)] = corr( SE_r_tri, adj_dist_tri, 'type', 'Kendall', 'rows', 'complete' );
[KenSO_adj(2,1), KenSO_adj(2,2)] = corr( OT_r_tri, adj_dist_tri, 'type', 'Kendall', 'rows', 'complete' );


%% plots from matlab
adj_quer = ADJ.adjective';
SE_d = 1-SE_r;
[Y,eigvals] = cmdscale(SE_d);
figure
which_points = 1:80;
plot(Y(which_points,1),Y(which_points,2),'.')
text(Y(which_points,1),Y(which_points,2),adj_quer( [which_points] ))
% text(Y(:,1)+25,Y(:,2),cities)

BA_Y_take_feed( isnan( BA_Y_take_feed ) ) = 1;
BA_Y_take_feed_d = 1-BA_Y_take_feed;
[Y,eigvals] = cmdscale(BA_Y_take_feed_d);
figure
which_points = 1:80;
plot(Y(which_points,1),Y(which_points,2),'.')
text(Y(which_points,1),Y(which_points,2),adj_quer( [which_points] ) )

BA_Y_take_vis( isnan( BA_Y_take_vis ) ) = 1;
BA_Y_take_vis_d = 1-BA_Y_take_vis;
[Y,eigvals] = cmdscale(BA_Y_take_vis_d);
figure
which_points = 1:80;
plot(Y(which_points,1),Y(which_points,2),'.')
text(Y(which_points,1),Y(which_points,2),adj_quer( [which_points] ))


%% do a regression over subjects
SE_r_tri_fish = fisher_z_cwk( SE_r_tri );
DE_r_tri_fish = fisher_z_cwk( DE_r_tri );
D_SE_r_tri = 1-SE_r_tri;
ones_b = ones( size(SE_r_tri_fish,1), 1 );
OT_r_tri_fish = fisher_z_cwk( OT_r_tri );
for i_mas = 1:10 % 1:10 % 1:9 % 1:mask_size
    for i_sub = 1:size( L.c_Y_mas{i_mas}, 3)
        patt_sub                    = squeeze( L.c_Y_mas{i_mas}(:,:,i_sub) );
        patt_sub_tri(:,i_sub)       = patt_sub( L_big==1 );
        patt_sub_tri_fish(:,i_sub)  = fisher_z_cwk( patt_sub_tri(:,i_sub) );
        D_patt_sub_tri(:,i_sub)     = 1-patt_sub_tri(:,i_sub);
        [b_s( i_sub, : ),bint,r,rint,stats] = regress( D_patt_sub_tri(:,i_sub), [ones_b, zscore(D_SE_r_tri), zscore(adj_dist_tri)] );
        [b_o( i_sub, : ),bint,r,rint,stats] = regress( patt_sub_tri_fish(:,i_sub), [ones_b, OT_r_tri_fish, adj_dist_tri, DE_r_tri_fish] );
        if i_sub == 1 && i_mas == 1
            D_patt_sub_tri_plot = 1-patt_sub;
            for i_h =1:80
                D_patt_sub_tri_plot(i_h,i_h:80) = 2;
            end
            figure
            imagesc(D_patt_sub_tri_plot)
            colormap( 'gray' )
        end
    end
    which_b = 2;
    [t_b(i_mas,1), t_b(i_mas,2)] = ttest( b_s(:,which_b) );
    [s_b(i_mas,1), s_b(i_mas,2)] = signtest( b_s(:,which_b) );
    [t_b(i_mas,3), t_b(i_mas,4)] = ttest( b_o(:,which_b) );
    [s_b(i_mas,3), s_b(i_mas,4)] = signtest( b_o(:,which_b) );
    b_s_collect{i_mas} = b_s;
end

figure
errorbar( mean(b_s_collect{ 1}(:,[2:3])), std(b_s_collect{ 1}(:,[2:3]))/sqrt(size(b_s,1)) )
hold on
errorbar( mean(b_s_collect{ 7}(:,[2:3])), std(b_s_collect{ 7}(:,[2:3]))/sqrt(size(b_s,1)), 'r' )

%% save for searchlight
source = 'ratings_RSA_from_fMRI_v2_NEO_plot_v3_search';
% SE_d = 1-SE_r;
% OT_d = 1-OT_r;
% DE_d = 1-DE_r;
AD_d = ADJ.adj_dist;
save( 'MonoRSA_search_data_v1', 'source', 'SE_r', 'OT_r', 'DE_r', 'AD_d' )



%% plots from RSA toolbox
%
% userOptions.conditionLabels = adjective';
%
% userOptions.conditionColours( 1:40,1:3)  = repmat( [1 0.500000000000000 0], 40, 1);
% userOptions.conditionColours(41:80,1:3)  = repmat([0 1 0], 40, 1);
% userOptions.conditionColours(81:end,:) = [];
%
% userOptions.conditionLabels = adjective(  1:80 )';
% MDSConditions(wrapAndNameRDMs( SE_d ,{'self'}), userOptions,struct('titleString','self',...
%     'fileName','self','figureNumber',100));
%
% MDSConditions(wrapAndNameRDMs( OT_d ,{'other'}), userOptions,struct('titleString','other',...
%     'fileName','other','figureNumber',101));
%
% userOptions.conditionLabels = adjective(  1:40 )';
% MDSConditions(wrapAndNameRDMs( SE_d_pos ,{'self'}), userOptions,struct('titleString','self',...
%     'fileName','self','figureNumber',100));
%
% userOptions.conditionLabels = adjective( 41:80 )';
% MDSConditions(wrapAndNameRDMs( SE_d_neg ,{'self'}), userOptions,struct('titleString','self',...
%     'fileName','self','figureNumber',100));