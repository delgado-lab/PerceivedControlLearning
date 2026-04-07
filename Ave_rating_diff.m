function Ave_rating_diff

sublist_name='sublist.txt';
sublist = textread(sublist_name,'%s','delimiter','\n');


nSubj = numel(sublist);

% --- DIRECTORY SETUP ---
dir_data='organized';
dir_fig = 'figures_manuscript';
% Create output directory if it does not exist
if ~exist(dir_fig, 'dir')
    mkdir(dir_fig);
end


% --- 2. PARAMETERS ---
SE_level=[0,1]; % 0 = Low SE, 1 = High SE
RE_level=[0,1]; % 0 = Low RE, 1 = High RE
nTrials=160;

SE_Win_Data = NaN(nSubj, 1);
SE_Loss_Data = NaN(nSubj, 1);
RE_Win_Data = NaN(nSubj, 1);
RE_Loss_Data = NaN(nSubj, 1);

% --- 3. DATA PROCESSING LOOP ---
for s=1:nSubj
    
    % Load individual subject data
    filename=fullfile(dir_data,sprintf('%s_StructData',sublist{s}));
   
        load(filename);
        data=StructData;
   
    
    % --- PROCESS SELF-EFFICACY (SE) ---
    % Step 1: Calculate mean for Low and High conditions SEPARATELY.
    % This ensures equal weight even if trial numbers differ.
    se_cond_win_means = NaN(1, 2);
    se_cond_loss_means = NaN(1, 2);
    
    for se=1:size(SE_level,2)
        idx_SE=(data.pairSE==SE_level(se));
        curr_Outcome = data.feedback(idx_SE);
        curr_Confi = data.ConfiSE(idx_SE);
        
        % Calculate Win Rating Difference (Current - Previous)
        win_idx = find(curr_Outcome==1);
        win_idx(1) = []; % Remove first trial (cannot calculate diff)
        if ~isempty(win_idx)
            diffs = curr_Confi(win_idx) - curr_Confi(win_idx-1);
            se_cond_win_means(se) = mean(diffs); % Mean for this specific condition
        end
        
        % Calculate Loss Rating Difference
        loss_idx = find(curr_Outcome==0);
        loss_idx(1) = [];
        if ~isempty(loss_idx)
            diffs = curr_Confi(loss_idx) - curr_Confi(loss_idx-1);
            se_cond_loss_means(se) = mean(diffs); % Mean for this specific condition
        end
    end
    
    % Step 2: Average the Low and High means to get the Subject Mean
    SE_Win_Data(s) = nanmean(se_cond_win_means);
    SE_Loss_Data(s) = nanmean(se_cond_loss_means);
    
    
    % --- PROCESS RESPONSE-EFFICACY (RE) ---
    % Same logic as SE above
    re_cond_win_means = NaN(1, 2);
    re_cond_loss_means = NaN(1, 2);
    
    for re=1:size(RE_level,2)
        idx_RE=(data.pairRE==RE_level(re));
        curr_Outcome = data.feedback(idx_RE);
        curr_Confi = data.ConfiRE(idx_RE);
        
        % Win
        win_idx = find(curr_Outcome==1);
        win_idx(1) = [];
        if ~isempty(win_idx)
            diffs = curr_Confi(win_idx) - curr_Confi(win_idx-1);
            re_cond_win_means(re) = mean(diffs);
        end
        
        % Loss
        loss_idx = find(curr_Outcome==0);
        loss_idx(1) = [];
        if ~isempty(loss_idx)
            diffs = curr_Confi(loss_idx) - curr_Confi(loss_idx-1);
            re_cond_loss_means(re) = mean(diffs);
        end
    end
    
    RE_Win_Data(s) = nanmean(re_cond_win_means);
    RE_Loss_Data(s) = nanmean(re_cond_loss_means);
    
end

% --- 4. GENERATE FIGURES ---

% Prepare Data: [Win Column, Loss Column]
Data_SE = [SE_Win_Data, SE_Loss_Data];
Data_RE = [RE_Win_Data, RE_Loss_Data];

% Plot Figure 5 (Self-Efficacy)
PlotPerBarStats(Data_SE, fullfile(dir_fig, 'Figure1b_SE'));

% Plot Figure 6 (Response-Efficacy)
PlotPerBarStats(Data_RE, fullfile(dir_fig, 'Figure1b_RE'));

end

function PlotPerBarStats(DataMatrix, OutputPath)
    % Function to plot bars with statistics
    
    figure;
    fig_setting_default
    set(gcf, 'Color', 'w'); % Set background to white
    
    [nSubj, nConds] = size(DataMatrix);
    
    % Calculate Group Mean and Standard Error (SEM)
    Means = nanmean(DataMatrix, 1);
    SEMs = nanstd(DataMatrix, 0, 1) / sqrt(nSubj);
    
    hold on;
    
    % --- Draw Bars ---
    % Color: Light Gray [0.8 0.8 0.8]
    % Edge: None (No outline)
    % Width: 0.8 (Standard width)
    b = bar(Means, 'FaceColor', [0.8, 0.8, 0.8], 'EdgeColor', 'k', 'BarWidth', 0.8);
    
    drawnow;
    
    % --- Draw Error Bars ---
    x_pos = b.XEndPoints;
    errorbar(x_pos, Means, SEMs, 'k', 'linestyle', 'none', 'LineWidth', 1.5);
    
    % --- Statistics (Wilcoxon Signed Rank) ---
    for i = 1:nConds
        % Test if the bar is significantly different from 0
        p = signrank(DataMatrix(:, i)); 
        
        % Determine stars based on p-value
        if p < 0.001
            sig_str = '***';
        elseif p < 0.01
            sig_str = '**';
        elseif p < 0.05
            sig_str = '*';
        else
            sig_str = '';
        end
        
        % Add stars to the plot
        if ~isempty(sig_str)
            if Means(i) >= 0
                % If bar is positive, put star above
                y_star = Means(i) + SEMs(i) + 0.01; 
                text(x_pos(i), y_star, sig_str, ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'bottom', ...
                    'FontSize', 14, 'FontName', 'Times New Roman');
            else
                % If bar is negative, put star below
                y_star = Means(i) - SEMs(i) - 0.01; 
                text(x_pos(i), y_star, sig_str, ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'top', ...
                    'FontSize', 14, 'FontName', 'Times New Roman');
            end
        end
    end
    
    % --- Formatting ---
  
    
    % Set Fonts and Labels
    set(gca, 'XTick', [1, 2], 'XTickLabel', {'Win', 'Loss'});
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
    ylabel('Ave Rating Difference', 'FontName', 'Times New Roman', 'FontSize', 18);
    
    % Set Limits
    xlim([0, 3]);       % Center the bars
    ylim([-0.2, 0.2]);  % Fixed Y-range
    
    set(gca, 'Clipping', 'off'); % Allow text outside axes
    
    % --- Export ---
    set(gcf, 'Units', 'Inches');
    set(gcf, 'Position', [1 1 5 4]); % Size: 5x4 inches
    set(gcf, 'PaperPositionMode', 'Auto');
    
    hold off;
    
    % Save as EPS with 1200 DPI resolution
    print(OutputPath, '-depsc', '-r1200');
    print(OutputPath, '-dtiff', '-r1200');
end