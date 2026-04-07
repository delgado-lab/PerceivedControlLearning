# PerceivedControlLearning


Figure 2A depict scripts titled "confidence_rating.m". The script is responsible for categorizing confidence ratings into low and high levels for both self-efficacy and response-efficacy conditions with statistical comparisons.
Figure 2B depict scripts titled "Ave_rating_diff.m". The script calculates the average rating differences for win and loss outcomes across self-efficacy and response-efficacy conditions, verifying statistical significance against zero.

Model:
"run_model_learning.m": This script utilizes reinforcement model to fit three types of models, including the RL_symmetric, RL_asymmetric,and RL_asymmetric_initial. It incorporates "model_RL_asymmetric.m" for this purpose.

Model Comparison:
"AIC.m": This script conducts model comparison among the three aforementioned models using the AIC (table1).
"group_mle_condition.m": This script examines how participants weigh the SE and RE components under the SERE model.

Figure 3 depict scripts titled "Fig_learningRate.m". The script generates both Figure 3A and 3B by processing reinforcement learning parameters.It categorizes beta weights into efficacy levels with automated signrank significance mapping for Figure 3A, while simultaneously plotting learning rate trajectories across outcomes using SEM-based error bars for Figure 3B."
Figure 4 depict scripts titled "PCA_correlation.m". The script perform PCA analysis and plot the correlation between PC1 scores (Self-efficacy Coping) and Learning Rate (RE win), and between PC2 scores (Achievement Motivation) and Learning Rate (RE loss).


