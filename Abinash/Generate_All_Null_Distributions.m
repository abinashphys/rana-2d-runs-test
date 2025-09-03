%% Generate null distributions for 2D Runs Test for all required sizes
% Author: Based on Pooya Abdolghader's Gen2D_Null.m
% Modified for multiple sizes: 64x64, 128x128, 256x256

clear; close all; clc;

%% Configuration
sizes = [64, 128, 256];  % Trace sizes to generate distributions for
R = 200;                 % Number of samples (higher = better but slower)

fprintf('=== Generating Null Distributions for 2D Runs Test ===\n');
fprintf('Sizes to generate: %s\n', mat2str(sizes));
fprintf('Samples per size: %d\n\n', R);

%% Generate distributions for each size
for size_idx = 1:length(sizes)
    trace_size = sizes(size_idx);
    rows = trace_size;
    cols = trace_size;
    
    fprintf('Generating null distribution for %dx%d matrices...\n', rows, cols);
    
    runs_list = zeros(R, 1);
    all_rand_sign_matrices = zeros(rows, cols, R);
    
    % Generate R random samples
    for k = 1:R
        % Create random ±1 matrix
        rand_sign_matrix = randi([0, 1], rows, cols) * 2 - 1;
        all_rand_sign_matrices(:,:,k) = rand_sign_matrix;
        
        % Build 4-connected lattice graph
        G = graph();
        nodes = reshape(1:rows*cols, rows, cols);
        
        % Add edges between same-sign neighbors
        for i = 1:rows
            for j = 1:cols
                curr = nodes(i,j);
                % Horizontal edge
                if j < cols && rand_sign_matrix(i,j) == rand_sign_matrix(i,j+1)
                    G = addedge(G, curr, nodes(i,j+1));
                end
                % Vertical edge
                if i < rows && rand_sign_matrix(i,j) == rand_sign_matrix(i+1,j)
                    G = addedge(G, curr, nodes(i+1,j));
                end
            end
        end
        
        % Count connected components (runs)
        component_ids = conncomp(G);
        runs_list(k) = max(component_ids);
        
        % Progress indicator
        if mod(k, 50) == 0
            fprintf('  Completed %d/%d samples\n', k, R);
        end
    end
    
    % Save to CSV file in the expected format
    filename = sprintf('Dist-apprx-%d.csv', trace_size);
    csvwrite(filename, [(1:R)', runs_list]);
    
    % Display statistics
    fprintf('  Saved to: %s\n', filename);
    fprintf('  Mean runs: %.2f\n', mean(runs_list));
    fprintf('  Std runs: %.2f\n', std(runs_list));
    fprintf('  Min runs: %d\n', min(runs_list));
    fprintf('  Max runs: %d\n', max(runs_list));
    
    % Generate histogram
    figure;
    histogram(runs_list, 'BinMethod', 'sturges');
    xlabel('Number of Runs');
    ylabel('Frequency');
    title(sprintf('Null Distribution (%dx%d matrices)', trace_size, trace_size));
    grid on;
    
    % Save histogram
    saveas(gcf, sprintf('Null_Distribution_%dx%d.png', trace_size, trace_size));
    
    fprintf('  Histogram saved\n\n');
end

fprintf('=== All null distributions generated successfully! ===\n');
fprintf('Files created:\n');
for size_idx = 1:length(sizes)
    fprintf('  - Dist-apprx-%d.csv\n', sizes(size_idx));
    fprintf('  - Null_Distribution_%dx%d.png\n', sizes(size_idx), sizes(size_idx));
end
