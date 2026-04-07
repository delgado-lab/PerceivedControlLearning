function confidence_rating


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

% --- DATA PROCESSING SECTION ---
nStim=2;
HitRate=zeros(nSubj,1);
SE_level=[0,1];
trial_sub_ratingSE=NaN(nSubj,nStim);
trial_sub_ratingRE=NaN(nSubj,nStim);

for s=1:nSubj

    % load individual file
    filename=fullfile(dir_data,sprintf('%s_StructData.mat',sublist{s}));
    load(filename);

    % Iterate through trials to calculate the mean hit rate and feedback for each condition.
    for se=1:size(SE_level,2)
        idx_SE=(StructData.pairSE==SE_level(se));
        HitRate(s,se)=mean(StructData.hit(idx_SE));
        Feedback(s,se)=mean(StructData.feedback(idx_SE));
    end

    % Process SE ratings: separate into Low (0) and High (1) and average
    SE_rating_normal=(StructData.ConfiSE);
    trial_sub_ratingSE((StructData.pairSE==0),1)=SE_rating_normal((StructData.pairSE==0));
    trial_sub_ratingSE((StructData.pairSE==1),2)=SE_rating_normal(StructData.pairSE==1);
    sub_rating_SE(s,:) = nanmean(trial_sub_ratingSE,1);

    % Process RE ratings: separate into Low (0) and High (1) and average
    RE_rating_normal=(StructData.ConfiRE);
    trial_sub_ratingRE((StructData.pairRE==0),1)=RE_rating_normal((StructData.pairRE==0));
    trial_sub_ratingRE((StructData.pairRE==1),2)=RE_rating_normal(StructData.pairRE==1);
    sub_rating_RE(s,:) = nanmean(trial_sub_ratingRE,1);

end

% Organize plotting data
plotdata(1,1,:)=[sub_rating_SE(:,1)];
plotdata(2,1,:)=[sub_rating_RE(:,1)];
plotdata(1,2,:)=[sub_rating_SE(:,2)];
plotdata(2,2,:)=[sub_rating_RE(:,2)];

% --- FIGURE PLOTTING SECTION ---
figure
fig_setting_default
% REQUIREMENT: White background (standard for publication)
set(gcf, 'Color', 'w');

Subj_M_bar=nanmean(plotdata,3);
Subj_M_bar_se=nanstd(plotdata,0,3)/sqrt(nSubj);

hold on
b = bar(Subj_M_bar, 'grouped');

% --- BAR STYLING ---
% Set face color to light gray [0.8 0.8 0.8] and edge to black
for k = 1:numel(b)
    b(k).FaceColor = [0.8,0.8,0.8];
    b(k).EdgeColor = 'k';
end
drawnow;

% --- GET COORDINATES ---
x = [];
nbars = size(Subj_M_bar, 2);
for i = 1:nbars
    x = [x ; b(i).XEndPoints];
end
% x matrix mapping:
% x(1,1)=SE Low | x(2,1)=SE High | x(1,2)=RE Low | x(2,2)=RE High

% Plot errorbars
errorbar(x', Subj_M_bar, Subj_M_bar_se, 'k', 'linestyle', 'none', 'LineWidth', 1.5);

% --- AXIS FORMATTING ---
% 1. X-Axis Ticks
set(gca, 'XTick', [x(1,1),x(2,1),x(1,2),x(2,2)], ...
    'XTickLabel', {'Low', 'High','Low', 'High'});

% 2. Y-Axis Label
ylabel('Confidence Rating', 'FontName', 'Times New Roman', 'FontSize', 18);

% 3. General Font Settings (REQUIREMENT: Supported Font)
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);

% 4. Y-Limit & Ticks
% We set the limit to 2.0 to ensure space for significance stars,
% but we only show ticks up to 1.5 for cleaner aesthetics.
ylim([-0.5, 2.0]);
set(gca, 'YTick', [-0.5, 0, 0.5, 1.0, 1.5]);
set(gca, 'Clipping', 'off'); % Ensures stars aren't cut off if they float high

% --- SIGNIFICANCE MARKERS ---
% Define fixed heights relative to the visual Y-limit
h_layer1 = 1.35; % Within-group brackets (***)
h_layer2 = 1.60; % Between-group bracket (***)

% 1. SE Group (Left pair: Low vs High)
line([x(1,1) x(2,1)], [h_layer1 h_layer1], 'Color', 'k', 'LineWidth', 1);
text(mean([x(1,1) x(2,1)]), h_layer1 + 0.05, '***', ...
    'HorizontalAlignment', 'center', 'FontSize', 14, 'FontName', 'Times New Roman');

% 2. RE Group (Right pair: Low vs High)
line([x(1,2) x(2,2)], [h_layer1 h_layer1], 'Color', 'k', 'LineWidth', 1);
text(mean([x(1,2) x(2,2)]), h_layer1 + 0.05, '***', ...
    'HorizontalAlignment', 'center', 'FontSize', 14, 'FontName', 'Times New Roman');

% 3. Between Groups (SE vs RE)
center_SE = mean([x(1,1) x(2,1)]);
center_RE = mean([x(1,2) x(2,2)]);
line([center_SE center_RE], [h_layer2 h_layer2], 'Color', 'k', 'LineWidth', 1);
text(mean([center_SE center_RE]), h_layer2 + 0.05, '***', ...
    'HorizontalAlignment', 'center', 'FontSize', 14, 'FontName', 'Times New Roman');

% NOTE: Labels "Self-efficacy" and "Response-efficacy" removed as requested.

% --- EXPORT SETTINGS (CRITICAL FOR COMPLIANCE) ---
% REQUIREMENT: Max size 7.2 x 6 inches.
% We set it to 5x4 inches to be safe.
set(gcf, 'Units', 'Inches');
set(gcf, 'Position', [1 1 5 4]);
set(gcf, 'PaperPositionMode', 'Auto');

hold off

% --- SAVE FILE ---
outputfile = fullfile(dir_fig, 'Figure1a');

% REQUIREMENT:
% '-depsc': EPS format (vector/line art)
% '-r1200': 1200 DPI resolution (high quality for print)
% '-tiff':  Adds a preview for easier viewing in Word/PowerPoint
print(outputfile, '-depsc', '-r1200');
print(outputfile, '-dtiff', '-r1200');

%%%%% Comparison Statistics (ANOVA) %%%%%
fprintf('# comparison\n');
% Define variables for ANOVA
list_Level={'50%','90%'};
list_type={'SE','RE'};
nVar = size(list_Level,2)* size(list_type,2);
factorNames = {'Level','Type'};
model_within = 'Level*Type';

% Reshape data for table
groupData = NaN(nSubj, nVar);
list_var = cell(nVar,1);
var_Level = cell(nVar,1);
var_type = cell(nVar,1);
idx_var = 0;
for v = 1:size(list_Level,2)
    for k = 1:size(list_type,2)
        idx_var = idx_var + 1;
        switch idx_var
            case 1
                groupData(:,idx_var) = sub_rating_SE(:,1);
            case 2
                groupData(:,idx_var) = sub_rating_RE(:,1);
            case 3
                groupData(:,idx_var) = sub_rating_SE(:,2);
            case 4
                groupData(:,idx_var) = sub_rating_RE(:,2);
        end
        list_var{idx_var} = sprintf('V%d', idx_var);
        var_Level{idx_var} = list_Level{v};
        var_type{idx_var} = list_type{k};
    end
end
table_data = array2table(groupData, 'VariableNames', list_var);
table_within = table( var_Level, var_type, 'VariableNames', factorNames);

% Run ANOVA if toolbox is available
if exist('fitrm','file')
    rm = fitrm(table_data, sprintf('V1-V%d~1', nVar), 'WithinDesign', table_within);
    anova_table = ranova(rm, 'WithinModel', model_within)
else
    fprintf('Statistics Toolbox not found. Skipping ANOVA.\n');
end
fprintf('\n');
end