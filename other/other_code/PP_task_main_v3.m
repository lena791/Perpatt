%% PerPatt main task
% v2: 2018.11.21 by christoph.w.korn@gmail.com
% source: adapted from
% - EP_task_main_v2

clear


%% subject input
sub_str 	= input('participant number? ','s');
ses_str 	= input('session number? ','s');
sca_str 	= input('in scanner? 0=no or 1=yes (2=test)? ','s');
sub_num 	= str2double( sub_str );
ses_num 	= str2double( ses_str );
sca_num  	= str2double( sca_str );



%% folder to change
if sca_num == 0
    dir_base    = 'C:\HAMBURG\PerPatt\PerPatt_task_2';
elseif sca_num == 1
    dir_base    = 'D:\korn\PerPatt_task_2';
elseif sca_num == 2
    dir_base    = 'D:\korn\PerPatt_task_2';
end
fs = filesep;
cd( dir_base )


%% create folder
fpath = ['PP_data_sub_' sub_str '_ses_' ses_str];
if exist(fpath,'dir') == 7
    disp('Folder already exists! Check variables again! aborting...');
    clear
    return;  % abort experiment, rather than overwrite existing data!!!
else
    mkdir(fpath);
end % if exist(fpath,'dir') == 7


%% create randomization of list variations
% determine based on subject number
d.list_order = [1,2,3,4,5;
    5,4,3,2,1;
    1,3,5,2,4;
    4,2,5,3,1;
    4,2,3,1,5;
    5,1,3,2,4];
d.list_modu = mod( sub_num, 6 ) + 1; % beccause 6 possible combinations SPECIFIED
d.list_take = d.list_order( d.list_modu, : );


%% create randomization of sessions & load video & audio list
% from: PP_list_v5
if ses_num == 0
    L  = load( 'PP_list_in_v3_0.mat' );
else
    L  = load(['PP_list_in_v3_' num2str( d.list_take( ses_num ) ) '.mat']);
end
load( 'PP_adjectives_40.mat' )
self_other{1,1} = 'Du';
self_other{2,1} = 'Die andere Person';
table_use  = L.table_sor;
n_sti      = size( table_use, 1 );


%% create taks variables
d.clock_time        = clock;
d.t_response        = 1.500; % in secs   
d.t_confirm         = 0.250;
d.t_trial           = 5.0; % 4.5; % 5.0;      
d.t_prefix          = 0.250; 
d.t_word            = 2.750; 
d.n_dummy           = 3;
if ses_num == 0 % training
    d.n_tri         = 10; % this includes null-events
else
    d.n_tri         = n_sti; % this includes null-events
end
if sca_num == 2
    d.n_tri         = 6; % this includes null-events
end
d.data              = zeros( d.n_tri, 15 );
% pre-set timing vector
d.t_trial_1000      = d.t_trial*1000;
d.t_trial_1000_tot  = d.t_trial_1000*d.n_tri;
d.t_trial_vec       = 0:d.t_trial_1000:d.t_trial_1000_tot;
d.t_trial_vec       = d.t_trial_vec / 1000;


% try
    
    
    %% psychtoolbox settings
%     AssertOpenGL;
    waitframes  = 1;
    background  = [128, 128, 128];
    black       = [	 1,   1,   1];
    blue        = [  1,   1, 255];
    red         = [255,   1,   1];
    % Open onscreen window:
    if sca_num == 0
        screen = 2;
    elseif sca_num == 1
        screen = max(Screen('Screens'));
    elseif sca_num == 2
        screen = 1;
    end
    win         = Screen('OpenWindow', screen, background);
    HideCursor
    % Select specific text font, style and size:
    Screen('TextFont',  win, 'Courier New'); % 'Lucida Console'
    Screen('TextSize',  win, 48);
    Screen('TextStyle', win, 1);
    % Initial display and sync to timestamp:
    Screen('Flip',win);
    % Get the size of the on screen window in pixels
    [Xpixels, Ypixels]	= Screen('WindowSize', win);
    dotCenter           = [Xpixels / 2, Ypixels / 2];
    upup_pos            = dotCenter(1,2); % dotCenter(1,2)-0.05*Ypixels;
    upmo_pos            = dotCenter(1,2)-0.10*Ypixels;
    down_pos            = dotCenter(1,2)+0.05*Ypixels;
    left_pos            = dotCenter(1,1)-0.20*Xpixels;
    righ_pos            = dotCenter(1,1)+0.20*Xpixels;
    % Query the frame duration
    ifi = Screen('GetFlipInterval', win);
    % Playbackrate defaults to 1:
    rate = 1;
    % Convert decoded video frames into textures:
    dontfetch = 0;
    % Hide the mouse cursor:
    HideCursor;
    % Clear screen to background color:
    Screen('FillRect', win, background);    
    
    
    %% key codes
    KbName('UnifyKeyNames');
    if sca_num == 0
        k.left  = KbName('LeftArrow');
        k.righ  = KbName('RightArrow');
    elseif sca_num == 1
        k.left  = KbName('3#');
        k.righ  = KbName('1!');
    elseif sca_num == 2
        k.left  = KbName('LeftArrow');
        k.righ  = KbName('RightArrow');
    end
    k.trig  = KbName('5%');
    k.twoo  = KbName('2@');
    k.four  = KbName('4$');
    % arrangement of keys in a diamond
    %   2
    % 3   1
    %   4
    
    
    %% draw initial screen
    DrawFormattedText(win, 'Das Experiment beginnt gleich.',  'center', 'center');
    Screen('Flip', win);
    
    
    %% WaitForDummyScans(n)
    if sca_num == 1 && ses_num > 0
        pulse=0;
        while pulse < d.n_dummy
            [keyIsDown, ~, keyCode] = KbCheck(-1);
            if keyIsDown
                if find(keyCode) == k.trig
                    WaitSecs(0.1);
                    keyIsDown   = [];
                    keyCode     = [];
                    pulse       = pulse+1;
                    fprintf('This was scanner pulse number: %d \n', pulse);
                end
            end
        end
    else
        WaitSecs( 1 );
    end % if sca_num == 1 || ses_num > 0    
    
    
    %% main loop
    i_sti = 1;
    t0_absolute     = GetSecs;
    t0_absolute_vec = t0_absolute + d.t_trial_vec(2:end);
    
    for i_tri = 1:d.n_tri
        
        d.data(i_tri,1) = i_tri;
        d.data(i_tri,2) = i_sti; % null-event yes or no
        t0              = GetSecs;
        d.data(i_tri,3) = t0; % trial start
        
        if table_use(i_tri,1) == 0 
            % null event
            % do nothing and directly go to fixation
        else
            
            %% pre-fixation
            DrawFormattedText(win, '+', 'center', 'center', black);
            Screen('Flip', win);           
            
            d.data(i_tri,4) = table_use(i_tri,1); % adj id
            d.data(i_tri,5) = table_use(i_tri,2); % self-other
            d.data(i_tri,6) = table_use(i_tri,3); % order        
            
            WaitSecs('UntilTime', t0 + d.t_prefix);
            
            
            %% show adjecitve
            DrawFormattedText(win, [adjectives_40{table_use(i_tri,1),1} '?'],  'center', upup_pos);
            DrawFormattedText(win, [self_other{table_use(i_tri,2),1}],  'center', upmo_pos);
            Screen('Flip', win);   
            
            WaitSecs('UntilTime', t0 + d.t_prefix + d.t_word);
            
            left_right = rand(1)<0.5;
            d.data(i_tri,7) = left_right;
            
            %% draw question & get response
            respToBeMade    = true;
            tStart          = GetSecs;
            vbl             = Screen('Flip', win);
            response        = 0;
            while respToBeMade == true
                
                % Draw the word
                DrawFormattedText(win, [adjectives_40{table_use(i_tri,1),1} '?'],  'center', upup_pos);
                DrawFormattedText(win, [self_other{table_use(i_tri,2),1}],  'center', upmo_pos);                
                if left_right == 0
                    DrawFormattedText(win, 'Ja'  , left_pos, down_pos);
                    DrawFormattedText(win, 'Nein', righ_pos, down_pos);
                elseif left_right == 1
                    DrawFormattedText(win, 'Nein', left_pos, down_pos);
                    DrawFormattedText(win, 'Ja'  , righ_pos, down_pos);
                end
                % Flip to the screen
                vbl = Screen('Flip', win, vbl + (waitframes - 0.5) * ifi);
                
                % Check the keyboard. The person should press the
                [keyIsDown, secs, keyCode] = KbCheck;
                if keyCode( k.left )
                    response = 1;
                    respToBeMade = false;
                    DrawFormattedText(win, [adjectives_40{table_use(i_tri,1),1} '?'],  'center', upup_pos);
                    DrawFormattedText(win, [self_other{table_use(i_tri,2),1}],  'center', upmo_pos);
                    if left_right == 0
                        DrawFormattedText(win, 'Ja'  , left_pos, down_pos, blue);
                        DrawFormattedText(win, 'Nein', righ_pos, down_pos, black);
                        d.data(i_tri, 8) = 1;
                    else
                        DrawFormattedText(win, 'Nein', left_pos, down_pos, blue);
                        DrawFormattedText(win, 'Ja'  , righ_pos, down_pos, black);
                        d.data(i_tri, 8) = 2;
                    end
                elseif keyCode( k.righ )
                    response = 2;
                    respToBeMade = false;
                    DrawFormattedText(win, [adjectives_40{table_use(i_tri,1),1} '?'],  'center', upup_pos);
                    DrawFormattedText(win, [self_other{table_use(i_tri,2),1}],  'center', upmo_pos);  
                    if left_right == 0
                        DrawFormattedText(win, 'Nein', righ_pos, down_pos, blue);
                        DrawFormattedText(win, 'Ja'  , left_pos, down_pos, black);
                        d.data(i_tri, 8) = 2;
                    else
                        DrawFormattedText(win, 'Ja'  , righ_pos, down_pos, blue);
                        DrawFormattedText(win, 'Nein', left_pos, down_pos, black);
                        d.data(i_tri, 8) = 1;
                    end
                end % if keyCode( k.n1 )
                
                tCheck = GetSecs;
                rtCheck = tCheck - tStart;
                if rtCheck > ( d.t_response ) % / 1000
                    if response == 0
                        response = NaN;
                        respToBeMade = false;
                        DrawFormattedText(win, 'Zu langsam!', 'center', 'center', red);
                    end
                end
                
            end % while respToBeMade == true
            
            tEnd    = GetSecs;
            rt      = tEnd - tStart;
            rt_wait = d.t_response - rt;
            d.data(i_tri, 9) = tEnd;
            d.data(i_tri,10) = response;
            d.data(i_tri,11) = rt;
            Screen('Flip', win);
            WaitSecs( rt_wait + d.t_confirm  ); % / 1000
            
            i_sti = i_sti + 1;
            
        end % if vid_table_use_list(i_tri,1) == 0 
        
        %% fixation
        DrawFormattedText(win, '+', 'center', 'center', black);
        Screen('Flip', win);
        t6               = GetSecs;
        d.data(i_tri,12) = t6;   
        WaitSecs('UntilTime', t0_absolute_vec(i_tri));
        % WaitSecs('UntilTime', t0 + d.t_trial);
        t7               = GetSecs;
        d.data(i_tri,13) = t7;
        d.data(i_tri,14) = t0_absolute_vec(i_tri);
        
    end % for i_tri = 1:d.n_tri
    
    
% catch
%     % Error handling: Close all windows and movies, release all ressources.
%     ShowCursor;
%     sca;
%     psychrethrow(psychlasterror);
% end;


%% save
cd( [dir_base fs fpath] );
save( fpath );
cd ..


%% end screen
DrawFormattedText(win, 'Vielen Dank!', 'center', 'center');
Screen('Flip', win);
KbStrokeWait;


%% de-initializethings
ShowCursor
Screen('Close', win);
