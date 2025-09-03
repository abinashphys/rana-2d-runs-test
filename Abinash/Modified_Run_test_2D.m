%% Modified MATLAB implementation of Bilol's 2D Runs Test
% Author: Modified by Abinash Das
% Date: 2025
% Based on original by Pedram Abdolghader
% 
% This script loads data from "Runs Stable Pulse Data" folder and runs
% the 2D runs test with proper file paths and comprehensive plotting

clear; close all; clc;

%% Configuration
config = struct();
config.data_folder = '../Runs Stable Pulse Data';
config.tbp_values = {'2_5', '5', '10'};
config.results_dir = 'results';
config.plots_dir = 'results/plots';

% Create results directories
if ~exist(config.results_dir, 'dir')
    mkdir(config.results_dir);
end
if ~exist(config.plots_dir, 'dir')
    mkdir(config.plots_dir);
end

%% Initialize results storage
results = struct();
results.tbp_data = [];

fprintf('=== Modified 2D Runs Test Analysis ===\n\n');

%% Process each TBP value
for tbp_idx = 1:length(config.tbp_values)
    tbp = config.tbp_values{tbp_idx};
    fprintf('Processing TBP = %s\n', tbp);
    
    % Construct file paths
    tbp_folder = fullfile(config.data_folder, sprintf('TBP_%s', tbp));
    
    if exist(tbp_folder, 'dir')
        % Load data files
        freq_file = fullfile(tbp_folder, sprintf('freq_%s.mat', tbp));
        time_file = fullfile(tbp_folder, sprintf('time_%s.mat', tbp));
        measured_file = fullfile(tbp_folder, sprintf('Isig_denoised_%s.mat', tbp));
        retrieved_file = fullfile(tbp_folder, sprintf('Isig_retrieved_%s.mat', tbp));
        Gout_file = fullfile(tbp_folder, sprintf('Gout_%s.mat', tbp));
        
        % Check if files exist
        if exist(measured_file, 'file') && exist(retrieved_file, 'file')
            % Load data
            freq_data = load(freq_file);
            time_data = load(time_file);
            measured_data = load(measured_file);
            retrieved_data = load(retrieved_file);
            Gout_data = load(Gout_file);
            
            % Extract data
            Isig_denoised = measured_data.Isig_denoised;
            Isig_retrieved = retrieved_data.Isig_retrieved;
            Gout = Gout_data.Gout;
            time = time_data.time(:);
            freq = freq_data.freq(:);
            
            fprintf('  Data loaded successfully\n');
            fprintf('  Trace size: %dx%d\n', size(Isig_denoised, 2), size(Isig_denoised, 3));
            fprintf('  Number of retrievals: %d\n', size(Isig_denoised, 1));
            
            % Test multiple retrievals
            num_retrievals = min(5, size(Isig_denoised, 1));
            
            for ret_idx = 1:num_retrievals
                fprintf('  Processing retrieval %d/%d: ', ret_idx, num_retrievals);
                
                % Extract traces
                X = squeeze(Isig_denoised(ret_idx, :, :));
                Y = squeeze(Isig_retrieved(ret_idx, :, :));
                G_error = Gout(ret_idx);
                
                % Run 2D runs test
                [num_components, p_value, conclusion] = run_2d_runs_test_analysis(X, Y, G_error, config, tbp, ret_idx);
                
                % Store results
                result_entry = struct();
                result_entry.tbp = tbp;
                result_entry.retrieval_idx = ret_idx;
                result_entry.g_error = G_error;
                result_entry.num_components = num_components;
                result_entry.p_value = p_value;
                result_entry.conclusion = conclusion;
                
                if isempty(results.tbp_data)
                    results.tbp_data = result_entry;
                else
                    results.tbp_data(end+1) = result_entry;
                end
                
                fprintf('G=%.4f, Runs=%d, p=%.3f, %s\n', G_error, num_components, p_value, conclusion);
            end
        else
            fprintf('  Error: Required data files not found\n');
        end
    else
        fprintf('  Error: TBP folder not found: %s\n', tbp_folder);
    end
    fprintf('\n');
end

%% Generate summary analysis
generate_summary_analysis(results, config);

%% Save results
save_results(results, config);

fprintf('=== Analysis Complete ===\n');
fprintf('Results saved to: %s/\n', config.results_dir);
fprintf('Plots saved to: %s/\n', config.plots_dir);

%% Helper Functions

function [num_components, p_value, conclusion] = run_2d_runs_test_analysis(X, Y, G_error, config, tbp, ret_idx)
    % Run 2D runs test analysis on a single trace pair
    
    % Perturb retrieved trace for robustness
    sigma = 0.005;
    Y1 = Y + sigma * randn(size(Y));
    
    % Compute residuals
    Z = X - Y1;
    
    % Get trace dimensions
    [rows, cols] = size(Z);
    
    % Build 4-connected lattice graph
    num_nodes = rows * cols;
    nodes = reshape(1:num_nodes, rows, cols);
    G = graph();
    
    % Add horizontal edges
    for i = 1:rows
        for j = 1:(cols-1)
            G = addedge(G, nodes(i,j), nodes(i,j+1));
        end
    end
    
    % Add vertical edges
    for i = 1:(rows-1)
        for j = 1:cols
            G = addedge(G, nodes(i,j), nodes(i+1,j));
        end
    end
    
    % Remove edges between nodes of opposite signs
    node_sign = Z(:) > 0;
    E = G.Edges.EndNodes;
    keep = node_sign(E(:,1)) == node_sign(E(:,2));
    G = rmedge(G, E(~keep,1), E(~keep,2));
    
    % Count connected components
    component_ids = conncomp(G);
    num_components = max(component_ids);
    
    % Load null distribution and compute p-value
    null_file = sprintf('Dist-apprx-%d.csv', rows);
    if exist(null_file, 'file')
        null_dist = readmatrix(null_file);
        null_components = null_dist(:, 2);
        null_components = null_components(~isnan(null_components));
        
        R = length(null_components);
        p_value = (sum(null_components < num_components) + 1) / (R + 1);
    else
        fprintf('Warning: Null distribution file not found: %s\n', null_file);
        p_value = 0.5;  % Placeholder
    end
    
    % Determine conclusion
    if p_value < 0.05
        conclusion = 'Poor fit';
    else
        conclusion = 'Good fit';
    end
    
    % Generate plots for this trace
    generate_trace_plots(X, Y, Z, G, component_ids, config, tbp, ret_idx, G_error, num_components, p_value);
end

function generate_trace_plots(X, Y, Z, G, component_ids, config, tbp, ret_idx, G_error, num_components, p_value)
    % Generate comprehensive plots for a single trace
    
    % Main analysis plot
    fig1 = figure('Position', [100, 100, 1200, 800]);
    
    % Measured trace
    subplot(2, 3, 1);
    imagesc(X);
    colorbar;
    title(sprintf('Measured FROG Trace\nTBP=%s, Ret=%d', tbp, ret_idx));
    axis image;
    
    % Retrieved trace
    subplot(2, 3, 2);
    imagesc(Y);
    colorbar;
    title(sprintf('Retrieved FROG Trace\nTBP=%s, Ret=%d', tbp, ret_idx));
    axis image;
    
    % Residuals
    subplot(2, 3, 3);
    imagesc(Z);
    colorbar;
    title(sprintf('Residuals (Measured - Retrieved)\nTBP=%s, Ret=%d', tbp, ret_idx));
    axis image;
    
    % Sign map
    subplot(2, 3, 4);
    Z_sign = sign(Z);
    imagesc(Z_sign);
    colorbar;
    title('Sign of Residuals');
    axis image;
    
    % Run labels
    subplot(2, 3, 5);
    L = reshape(component_ids, size(Z));
    imagesc(L);
    colorbar;
    title(sprintf('Run Labels (K = %d runs)', num_components));
    axis image;
    
    % Results summary
    subplot(2, 3, 6);
    axis off;
    if p_value < 0.05
        conclusion_text = 'Poor fit';
    else
        conclusion_text = 'Good fit';
    end
    
    text_str = {
        sprintf('TBP: %s', tbp);
        sprintf('Retrieval: %d', ret_idx);
        sprintf('G Error: %.4f', G_error);
        sprintf('Number of Runs: %d', num_components);
        sprintf('P-value: %.4f', p_value);
        sprintf('Conclusion: %s', conclusion_text);
    };
    text(0.1, 0.8, text_str, 'FontSize', 12, 'VerticalAlignment', 'top');
    
    % Save plot
    plot_filename = sprintf('TBP_%s_Ret_%d_Analysis.png', tbp, ret_idx);
    saveas(fig1, fullfile(config.plots_dir, plot_filename));
    close(fig1);
    
    % Graph visualization plot
    fig2 = figure('Position', [200, 200, 800, 600]);
    
    % Generate 2D layout
    [rows, cols] = size(Z);
    [x, y] = meshgrid(1:cols, 1:rows);
    X_coords = x(:);
    Y_coords = y(:);
    
    % Define colors: blue for positive, red for negative/zero
    node_sign = Z(:) > 0;
    cmap = zeros(length(node_sign), 3);
    cmap(node_sign > 0, :) = repmat([0 0 1], sum(node_sign > 0), 1);  % Blue
    cmap(node_sign <= 0, :) = repmat([1 0 0], sum(node_sign <= 0), 1);  % Red
    
    % Plot graph
    plot(G, 'XData', X_coords, 'YData', Y_coords, ...
         'NodeColor', cmap, ...
         'MarkerSize', 1, ...
         'EdgeColor', [0.5 0.5 0.5], ...
         'LineWidth', 0.5);
    axis ij; axis image off;
    title(sprintf('Graph of Same-Sign Connected Pixels\nTBP=%s, Ret=%d, Runs=%d', tbp, ret_idx, num_components));
    
    % Save graph plot
    graph_filename = sprintf('TBP_%s_Ret_%d_Graph.png', tbp, ret_idx);
    saveas(fig2, fullfile(config.plots_dir, graph_filename));
    close(fig2);
end

function generate_summary_analysis(results, config)
    % Generate summary analysis across all TBP values
    
    if isempty(results.tbp_data)
        fprintf('No data to analyze\n');
        return;
    end
    
    % Extract data
    tbp_values = {results.tbp_data.tbp};
    g_errors = [results.tbp_data.g_error];
    num_components = [results.tbp_data.num_components];
    p_values = [results.tbp_data.p_value];
    
    % Summary plot
    fig = figure('Position', [100, 100, 1200, 800]);
    
    % G error vs Number of runs
    subplot(2, 3, 1);
    scatter(g_errors, num_components, 50, 'filled');
    xlabel('G Error');
    ylabel('Number of Runs');
    title('G Error vs Number of Runs');
    grid on;
    
    % G error vs P-value
    subplot(2, 3, 2);
    scatter(g_errors, p_values, 50, 'filled');
    xlabel('G Error');
    ylabel('P-value');
    title('G Error vs P-value');
    grid on;
    
    % Number of runs vs P-value
    subplot(2, 3, 3);
    scatter(num_components, p_values, 50, 'filled');
    xlabel('Number of Runs');
    ylabel('P-value');
    title('Number of Runs vs P-value');
    grid on;
    
    % Distribution of G errors
    subplot(2, 3, 4);
    histogram(g_errors, 10, 'FaceColor', [0.2, 0.6, 0.8]);
    xlabel('G Error');
    ylabel('Frequency');
    title('Distribution of G Errors');
    grid on;
    
    % Distribution of number of runs
    subplot(2, 3, 5);
    histogram(num_components, 10, 'FaceColor', [0.8, 0.4, 0.4]);
    xlabel('Number of Runs');
    ylabel('Frequency');
    title('Distribution of Number of Runs');
    grid on;
    
    % Distribution of p-values
    subplot(2, 3, 6);
    histogram(p_values, 10, 'FaceColor', [0.4, 0.8, 0.4]);
    xlabel('P-value');
    ylabel('Frequency');
    title('Distribution of P-values');
    grid on;
    
    % Save summary plot
    saveas(fig, fullfile(config.plots_dir, 'Summary_Analysis.png'));
    close(fig);
    
    % Print summary statistics
    fprintf('\n=== Summary Statistics ===\n');
    fprintf('Total tests: %d\n', length(results.tbp_data));
    fprintf('Mean G error: %.4f ± %.4f\n', mean(g_errors), std(g_errors));
    fprintf('Mean number of runs: %.1f ± %.1f\n', mean(num_components), std(num_components));
    fprintf('Mean p-value: %.3f ± %.3f\n', mean(p_values), std(p_values));
    
    % Correlation analysis (manual calculation)
    g_runs_corr = corrcoef(g_errors, num_components);
    g_runs_corr = g_runs_corr(1,2);
    
    g_p_corr = corrcoef(g_errors, p_values);
    g_p_corr = g_p_corr(1,2);
    
    runs_p_corr = corrcoef(num_components, p_values);
    runs_p_corr = runs_p_corr(1,2);
    
    fprintf('\nCorrelations:\n');
    fprintf('  G error vs Number of runs: %.3f\n', g_runs_corr);
    fprintf('  G error vs P-value: %.3f\n', g_p_corr);
    fprintf('  Number of runs vs P-value: %.3f\n', runs_p_corr);
    
    % Analysis by TBP
    unique_tbp = unique(tbp_values);
    fprintf('\nAnalysis by TBP:\n');
    for i = 1:length(unique_tbp)
        tbp_mask = strcmp(tbp_values, unique_tbp{i});
        tbp_g = g_errors(tbp_mask);
        tbp_runs = num_components(tbp_mask);
        tbp_p = p_values(tbp_mask);
        
        fprintf('  TBP %s:\n', unique_tbp{i});
        fprintf('    G error: %.4f ± %.4f\n', mean(tbp_g), std(tbp_g));
        fprintf('    Number of runs: %.1f ± %.1f\n', mean(tbp_runs), std(tbp_runs));
        fprintf('    P-value: %.3f ± %.3f\n', mean(tbp_p), std(tbp_p));
        fprintf('    Number of tests: %d\n', sum(tbp_mask));
    end
end

function save_results(results, config)
    % Save results to files
    
    % Save MATLAB data
    results_file = fullfile(config.results_dir, '2D_Runs_Test_Results.mat');
    save(results_file, 'results');
    
    % Save CSV data
    csv_file = fullfile(config.results_dir, '2D_Runs_Test_Results.csv');
    
    % Create table
    data_table = table();
    for i = 1:length(results.tbp_data)
        data_table.tbp{i} = results.tbp_data(i).tbp;
        data_table.retrieval_idx(i) = results.tbp_data(i).retrieval_idx;
        data_table.g_error(i) = results.tbp_data(i).g_error;
        data_table.num_components(i) = results.tbp_data(i).num_components;
        data_table.p_value(i) = results.tbp_data(i).p_value;
        data_table.conclusion{i} = results.tbp_data(i).conclusion;
    end
    
    writetable(data_table, csv_file);
end
