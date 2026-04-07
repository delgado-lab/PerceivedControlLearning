function [sse, model_var] = model_RL_asymmetric(param, data, idx_free, isSim)

% idx_free
if nargin<3
    idx_free = ones(size(param));
end

if nargin<4
    isSim = 0; %Fit data or simulation
end

% parameter
alpha_pos = param(1);
alpha_neg = param(2);
Ini_Stim1 = param(3);
Ini_Stim2 = param(4);

if idx_free(2)==0 %if idx_free(2)=0, Not separate fitting for pos or neg out
    alpha_neg = alpha_pos;
end

if idx_free(3)==0
    Ini_Stim1 = 0;
end

if idx_free(4)==0
    Ini_Stim2 = 0;
end

nBlock = numel(data);
sse = 0; %sum of square error
for b = 1:nBlock
    
    %%%%% outcome %%%%%
    trial_outcome = data{b}.trial_outcome;
    nTrial_total = size(trial_outcome,1);
    
    trial_subject_rating = data{b}.trial_rating;
    %trial_sub_rating=data{b}.trial_sub_rating;
    trial_pair_Stim = data{b}.trial_pair_Stim;
    list_Stim = data{b}.list_Stim;
    nStim = numel(list_Stim);
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%% model simulation %%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%

    Stim_rating = [Ini_Stim1,Ini_Stim2];
    
    trial_model_rating = NaN(nTrial_total, nStim);
    trial_pe = NaN(nTrial_total, 1); %Prediction error
    
    
    
    for t = 1:nTrial_total
        
        idx_Stim = find(~isnan(trial_pair_Stim(t,:))); %Which stimuli
        
        
        
        % outcome
        outcome = trial_outcome(t,idx_Stim);
        
        % PE & update
        if ~isnan(outcome)
            
            current_rating = Stim_rating(1,idx_Stim);
            PE = outcome - current_rating;
            trial_pe(t,1) = PE;
            if PE>=0
                alpha = alpha_pos;
            elseif PE<0
                alpha = alpha_neg;
            end
            update = alpha*PE;
            
            %Updating rating
            Stim_rating(1,idx_Stim)=Stim_rating(1,idx_Stim)+ update;
            trial_model_rating(t,idx_Stim) = Stim_rating(1,idx_Stim); %update after seeing the stim. model rating
            
        end
        
    end
    
    % SSE
    trial_model_rating=nansum(trial_model_rating,2);
    residual_rating=trial_subject_rating-trial_model_rating;
    
    sse=sse+sum(residual_rating.^2);
    
    
    % model_var
    model_var{b} = data{b};
    model_var{b}.Stim_rating = Stim_rating;
    model_var{b}.trial_subject_rating = trial_subject_rating;
    model_var{b}.trial_pe = trial_pe;
    model_var{b}.trial_model_rating = trial_model_rating;
    
end
model_var{1}.sse=sse;



