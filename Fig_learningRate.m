function [LearningRateSE,LearningRateRE]=Fig_learningRate

sublist_name='sublist.txt';
sublist = textread(sublist_name,'%s','delimiter','\n');


nSubj = numel(sublist);

% --- DIRECTORY SETUP ---
model_name='RL_asymmetric_initial';%this is the winning model
dir_data=fullfile('modelData',model_name);
dir_fig = 'figures_manuscript';
% Create output directory if it does not exist
if ~exist(dir_fig, 'dir')
    mkdir(dir_fig);
end




%condition
type={'SE','RE'};

for s=1:nSubj
    for t=1:size(type,2)
        % load data
        filename=fullfile(dir_data,sprintf('mle_%s_%s_%s',type{t},model_name,sublist{s}));
        load(filename);

        switch type{t}
            case 'SE'
                LearningRateSE(s,:)=model_info.parameter;

            case 'RE'
                LearningRateRE(s,:)=model_info.parameter;
        end

    end
end


% --- FIGURE A: Beta (Self-efficacy vs Response-efficacy)
plotdata_A(1,1,:) = LearningRateSE(:,3); % SE Low
plotdata_A(1,2,:) = LearningRateSE(:,4); % SE High
plotdata_A(2,1,:) = LearningRateRE(:,3); % RE Low
plotdata_A(2,2,:) = LearningRateRE(:,4); % RE High

% 計算 SE 的 Low (col 3) vs High (col 4)
p_se_comp = signrank(LearningRateSE(:,3), LearningRateSE(:,4));
% 計算 RE 的 Low (col 3) vs High (col 4)
p_re_comp = signrank(LearningRateRE(:,3), LearningRateRE(:,4));

% 轉換 p 值為星號的匿名函式
getStars = @(p) repmat('*', 1, (p < .05) + (p < .01) + (p < .001));

stars_se = getStars(p_se_comp);
stars_re = getStars(p_re_comp);




%FIGURE A

figure
fig_setting_default

Subj_M_bar = nanmean(plotdata_A, 3);%mean
Subj_M_bar_se = nanstd(plotdata_A, 0, 3) / sqrt(nSubj);%standard error

hold on
b=bar(Subj_M_bar,'grouped');

% --- BAR STYLING ---
% Set face color to light gray [0.8 0.8 0.8] and edge to black
for k = 1:numel(b)
    b(k).FaceColor = [0.8, 0.8, 0.8];
    b(k).EdgeColor = 'k';
end
drawnow;


% Get the x coordinate of the bars
x_coords = [];
for i = 1:size(Subj_M_bar, 2)
    x_coords = [x_coords ; b(i).XEndPoints];
end


% Plot the errorbars
errorbar(x_coords', Subj_M_bar, Subj_M_bar_se, 'k', 'linestyle', 'none', 'LineWidth', 1.5);

set(gca, 'XTick', [x_coords(1,1), x_coords(2,1), x_coords(1,2), x_coords(2,2)], ...
    'XTickLabel', {'Low', 'High', 'Low', 'High'}, ...
    'FontName', 'Times New Roman', 'FontSize', 14);
ylabel('Beta', 'FontName', 'Times New Roman', 'FontSize', 18);


%flexible y to draw significance
current_ymax = max(Subj_M_bar(:) + Subj_M_bar_se(:));
ylim([-0.1, current_ymax + 0.2]);
set(gca, 'Clipping', 'off');


h_line = current_ymax + 0.05;

% SE
if ~isempty(stars_se)
    line([x_coords(1,1) x_coords(2,1)], [h_line h_line], 'Color', 'k', 'LineWidth', 1);
    text(mean([x_coords(1,1) x_coords(2,1)]), h_line + 0.02, stars_se, ...
        'HorizontalAlignment', 'center', 'FontSize', 14, 'FontName', 'Times New Roman');
end

% RE
if ~isempty(stars_re)
    line([x_coords(1,2) x_coords(2,2)], [h_line h_line], 'Color', 'k', 'LineWidth', 1);
    text(mean([x_coords(1,2) x_coords(2,2)]), h_line + 0.02, stars_re, ...
        'HorizontalAlignment', 'center', 'FontSize', 14, 'FontName', 'Times New Roman');
end

%  (Self-efficacy / Response-efficacy)
text(mean([x_coords(1,1) x_coords(2,1)]), -0.2, 'Self-efficacy', ...
    'HorizontalAlignment', 'center', 'FontName', 'Times New Roman', 'FontSize', 14, 'FontWeight', 'bold');
text(mean([x_coords(1,2) x_coords(2,2)]), -0.2, 'Response-efficacy', ...
    'HorizontalAlignment', 'center', 'FontName', 'Times New Roman', 'FontSize', 14, 'FontWeight', 'bold');

hold off;


% --- SAVE FILE ---
outputfile = fullfile(dir_fig, 'Figure3a');

% REQUIREMENT:
% '-depsc': EPS format (vector/line art)
% '-r1200': 1200 DPI resolution (high quality for print)
% '-tiff':  Adds a preview for easier viewing in Word/PowerPoint
print(outputfile, '-depsc', '-r1200');
print(outputfile, '-dtiff', '-r1200');






%FIGURE B

figure;
fig_setting_default;

% Calculate Mean and SEM for Win (col 1) and Loss (col 2)
se_m = nanmean(LearningRateSE(:, [1, 2]), 1);
se_e = nanstd(LearningRateSE(:, [1, 2]), 0, 1) / sqrt(nSubj);
re_m = nanmean(LearningRateRE(:, [1, 2]), 1);
re_e = nanstd(LearningRateRE(:, [1, 2]), 0, 1) / sqrt(nSubj);



hold on;

xlim([0.7, 2.3]);
% SE Line: Dark Gray [0.3, 0.3, 0.3] with circle markers
p1 = errorbar([1, 2], se_m, se_e, '-o', 'Color', [0.3, 0.3, 0.3], ...
    'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', [0.3, 0.3, 0.3]);
% RE Line:  Gray [0.7, 0.7, 0.7] with square markers
p2 = errorbar([1, 2], re_m, re_e, '-s', 'Color', [0.7, 0.7, 0.7], ...
    'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', [0.7, 0.7, 0.7]);

% Axis Formatting
set(gca, 'XTick', [1, 2], 'XTickLabel', {'Win', 'Loss'}, ...
    'FontName', 'Times New Roman', 'FontSize', 14);


ylabel('Learning Rate', 'FontName', 'Times New Roman', 'FontSize', 18);
xlabel('Outcome', 'FontName', 'Times New Roman', 'FontSize', 14);
% --- DUMMY INVISIBLE PLOT FOR SPACING ---
p_space = plot(NaN, NaN, 'w', 'LineWidth', 0.01);
lgd = legend([p1, p_space, p2], {'Self-efficacy', '', 'Response-efficacy'}, ...
               'FontName', 'Times New Roman', 'FontSize', 14, 'Location', 'northeast');
legend boxoff;

hold off;

% --- SAVE FILE ---
outputfile = fullfile(dir_fig, 'Figure3b');

% REQUIREMENT:
% '-depsc': EPS format (vector/line art)
% '-r1200': 1200 DPI resolution (high quality for print)
% '-tiff':  Adds a preview for easier viewing in Word/PowerPoint
print(outputfile, '-depsc', '-r1200');
print(outputfile, '-dtiff', '-r1200');




%%%%% comparison %%%%%
fprintf('# comparison\n');
list_type={'SE','RE'};
list_Outcome={'Win','Loss'};
nVar = size(list_type,2)*size(list_Outcome,2);
factorNames = {'Type', 'Outcome'};
model_within = 'Type*Outcome';


groupData = NaN(nSubj, nVar);
list_var = cell(nVar,1);
var_type = cell(nVar,1);
var_Outcome = cell(nVar,1);
idx_var = 0;
for v = 1:size(list_type,2)
    for k = 1:size(list_Outcome,2)
        idx_var = idx_var + 1;
        switch idx_var
            case 1
                groupData(:,idx_var) = LearningRateSE(:,1);  %SE win
            case 2
                groupData(:,idx_var) = LearningRateSE(:,2);  %SE loss
            case 3
                groupData(:,idx_var) = LearningRateRE(:,1); %RE win
            case 4
                groupData(:,idx_var) = LearningRateRE(:,2); %RE loss
        end

        list_var{idx_var} = sprintf('V%d', idx_var);
        var_type{idx_var} = list_type{v};
        var_Outcome{idx_var} = list_Outcome{k};
    end
end
table_data = array2table(groupData, 'VariableNames', list_var);
table_within = table(var_type, var_Outcome, 'VariableNames', factorNames);

% ANOVA
rm = fitrm(table_data, sprintf('V1-V%d~1', nVar), 'WithinDesign', table_within);
anova_table = ranova(rm, 'WithinModel', model_within)

fprintf('\n');

