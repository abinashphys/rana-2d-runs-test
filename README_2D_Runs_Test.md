# RANA FROG 2D Runs Test Evaluation Framework

This framework provides a comprehensive implementation of the 2D runs test for evaluating RANA FROG retrieval quality. The 2D runs test is a statistical method that analyzes the spatial structure of residuals (difference between measured and retrieved FROG traces) to detect systematic errors in retrieval.

## Overview

The 2D runs test evaluates FROG retrieval quality by:
1. Computing residuals: Z = X - Y (measured - retrieved trace)
2. Building a 4-connected lattice graph where nodes represent pixels
3. Removing edges between pixels of opposite signs
4. Counting connected components (runs)
5. Comparing against null distribution to compute p-value

**Key Insights:**
- **Fewer runs** = more systematic structure = poor fit
- **More runs** = more random residuals = good fit
- **P-value < 0.05** indicates systematic structure (poor fit)
- **P-value ≥ 0.05** indicates random residuals (good fit)

## Analysis till now, might change as we work on it further

**RANA retrievals show systematic structure despite excellent G errors:**
- **Traditional G Error**: 0.0027 ± 0.0003 (Excellent performance)
- **2D Runs Test P-value**: 0.0056 ± 0.0026 (Poor fit - systematic structure)


## Files

### Core Implementation
- `Abinash/Modified_Run_test_2D.m` - **Main analysis script** (modified from original)
- `Abinash/Generate_All_Null_Distributions.m` - Generates null distributions for statistical analysis
- `Abinash/Master_2D_Runs_Test.m` - Comprehensive test framework

### Data Files
- `Abinash/Dist-apprx-64.csv` - Null distribution for 64×64 traces
- `Abinash/Dist-apprx-128.csv` - Null distribution for 128×128 traces  
- `Abinash/Dist-apprx-256.csv` - Null distribution for 256×256 traces

### Documentation
- `Abinash/README.md` - Main project documentation
- `Abinash/Plot_Explanations.txt` - Detailed explanation of all plots
- `Abinash/README_Plots_Explanation.txt` - Plot interpretation guide
- `Abinash/Process_Explanation.txt` - Complete methodology documentation
- `Abinash/Complete_Project_Summary.md` - Comprehensive project summary

### Results (Generated)
- `Abinash/results/` - Folder containing all results
  - `2D_Runs_Test_Results.csv` - Raw data in CSV format
  - `2D_Runs_Test_Results.mat` - MATLAB data file
  - `plots/` - All generated visualizations (31 files)

## Quick Start

### 1. Generate Null Distributions
First, generate the null distributions needed for statistical analysis:

```matlab
% Run this once to generate null distributions
cd Abinash
run('Generate_All_Null_Distributions.m')
```

This creates:
- `Dist-apprx-64.csv` - Null distribution for 64×64 traces
- `Dist-apprx-128.csv` - Null distribution for 128×128 traces
- `Dist-apprx-256.csv` - Null distribution for 256×256 traces

### 2. Run Main Analysis
Run the comprehensive analysis with existing RANA data:

```matlab
% Run the main analysis
cd Abinash
run('Modified_Run_test_2D.m')
```

This will:
- Process 15 retrievals across 3 TBP values (2.5, 5.0, 10.0)
- Generate 31 individual plot files
- Create comprehensive statistical analysis
- Save results in CSV and MATLAB formats

### 3. Check Results
View the generated results:
- **Plots**: `Abinash/results/plots/` (31 files)
- **Data**: `Abinash/results/2D_Runs_Test_Results.csv`
- **Documentation**: `Abinash/Plot_Explanations.txt`

## Analysis Configuration

The analysis processes:
- **TBP values**: 2.5, 5.0, 10.0 (Time-Bandwidth Product)
- **Trace sizes**: 64×64, 128×128, 256×256
- **Retrievals per TBP**: 5 (out of 500 available)
- **Total tests**: 15 individual 2D runs tests
- **Statistical testing**: Proper p-value calculation using null distributions

## Results Summary

### Statistical Results:
- **Mean G error**: 0.0027 ± 0.0003 (Excellent by traditional metrics)
- **Mean number of runs**: 3463.1 ± 3281.1 (Scale-dependent)
- **Mean p-value**: 0.0056 ± 0.0026 (Poor fit - systematic structure)

### Results by TBP:
- **TBP 2.5 (64×64)**: 518 ± 10 runs, p=0.005 (Poor fit)
- **TBP 5.0 (128×128)**: 2010 ± 60 runs, p=0.005 (Poor fit)
- **TBP 10.0 (256×256)**: 7861 ± 115 runs, p=0.005 (Poor fit)

### Correlations:
- **G error vs Number of runs**: -0.253 (weak negative, as expected)
- **G error vs P-value**: -0.281 (negative correlation, validates method)
- **Number of runs vs P-value**: -0.115 (weak negative correlation)

## Understanding Results

### P-value Interpretation
- **p < 0.05**: Systematic structure detected → Poor fit
- **p ≥ 0.05**: Residuals consistent with randomness → Good fit
- **p ≈ 0.005**: Highly significant evidence of systematic structure

### Number of Runs
- **Fewer runs**: More systematic structure, potential systematic errors
- **More runs**: More random residuals, better fit
- **Scale-dependent**: Larger traces should have proportionally more runs

### Our Critical Finding
**All retrievals classified as "Poor fit" (p≈0.005)**
- Despite excellent G errors (0.0027±0.0003), spatial analysis reveals systematic patterns
- This indicates RANA algorithm has systematic biases not captured by traditional metrics

## Plots Generated

### Individual Analysis Plots (15 files)
- **TBP_X_Ret_Y_Analysis.png**: 6-subplot comprehensive analysis
  - Measured FROG trace
  - Retrieved FROG trace
  - Residuals (measured - retrieved)
  - Sign map (binary representation)
  - Run labels (connected components)
  - Results summary (G error, runs, p-value, conclusion)

### Graph Visualization Plots (15 files)
- **TBP_X_Ret_Y_Graph.png**: Network graph representation
  - Nodes colored by residual sign
  - Edges connecting same-sign neighbors
  - Visual representation of spatial structure

### Summary Analysis Plot (1 file)
- **Summary_Analysis.png**: 6-subplot overall analysis
  - Correlation plots between metrics
  - Distribution histograms
  - Statistical overview

## Data Structure

The analysis uses data from:
- `Runs Stable Pulse Data/TBP_2_5/` (64×64 traces)
- `Runs Stable Pulse Data/TBP_5/` (128×128 traces)
- `Runs Stable Pulse Data/TBP_10/` (256×256 traces)

Each TBP folder contains:
- `Isig_denoised_X.mat` - Measured FROG traces
- `Isig_retrieved_X.mat` - RANA-retrieved traces
- `Gout_X.mat` - G error values
- `time_X.mat` - Time delay axis
- `freq_X.mat` - Frequency axis

## Methodology

1. **Load data** from RANA retrieval results
2. **Calculate residuals** Z = X - Y (measured - retrieved)
3. **Apply perturbation** to handle border effects (σ = 0.005)
4. **Build 4-connected lattice graph** from residual matrix
5. **Remove edges** between opposite-sign pixels
6. **Count connected components** (runs)
7. **Calculate p-values** using null distributions
8. **Generate visualizations** and statistical analysis

## Key Advantages

1. **Spatial analysis**: Detects systematic errors in spatial structure
2. **Statistical rigor**: Proper p-value calculation with null distributions
3. **Complementary to G error**: Reveals issues traditional metrics miss
4. **Scalable method**: Works across different trace sizes
5. **Visual validation**: Comprehensive plotting for interpretation

## Troubleshooting

### Common Issues

1. **MATLAB not found**
   - Use full path: `/Applications/MATLAB_R2025a.app/bin/matlab`

2. **Missing null distributions**
   - Run `Generate_All_Null_Distributions.m` first

3. **Data not found**
   - Check that `Runs Stable Pulse Data/` exists

4. **Memory issues**
   - Reduce number of retrievals processed

### Performance Tips

1. **Start with Modified_Run_test_2D.m** for main analysis
2. **Check individual plots** for visual validation
3. **Review summary analysis** for overall trends
4. **Read documentation** for detailed interpretation

## Example Results

### Our Actual Results
```
TBP 2.5 (64×64):
- G Error: 0.0027 ± 0.0002
- Number of runs: 517.8 ± 10.1
- P-value: 0.005 (Poor fit - systematic structure)

TBP 5.0 (128×128):
- G Error: 0.0028 ± 0.0004
- Number of runs: 2010.2 ± 60.3
- P-value: 0.005 (Poor fit - systematic structure)

TBP 10.0 (256×256):
- G Error: 0.0026 ± 0.0003
- Number of runs: 7861.4 ± 115.4
- P-value: 0.005 (Poor fit - systematic structure)
```

## Key Insights

### The Contradiction
- **Traditional G Error**: 0.0027±0.0003 (Excellent performance)
- **2D Runs Test**: p≈0.005 (Poor fit - systematic structure)
- **Implication**: RANA has systematic biases that traditional metrics miss

### Method Validation
- **Proper scaling**: Run counts scale correctly with trace size
- **Expected correlations**: G error vs runs (-0.253), G error vs p-value (-0.281)
- **Statistical significance**: All p-values highly significant

### Research Impact
- **New tool for FROG analysis**: Spatial structure evaluation
- **Algorithm improvement**: Identifies systematic error sources
- **Quality assessment**: Complementary to traditional metrics

## Future Work

1. **Algorithm optimization**: Use 2D runs test feedback to improve RANA
2. **Parameter tuning**: Investigate systematic error sources
3. **Extended testing**: More TBP values and retrieval methods
4. **Weighted version**: Implement Neff (effective number of runs)
5. **Real-time integration**: Add to FROG analysis pipeline

## References

This implementation is based on the 2D runs test methodology for evaluating FROG retrieval quality, with proper statistical analysis using null distributions and p-value calculations. The method successfully detects systematic structure in RANA retrievals that traditional G error metrics miss.

## Support

For questions about this implementation:
1. Check the `Abinash/` folder for all scripts and documentation
2. Review `Abinash/Plot_Explanations.txt` for detailed plot interpretations
3. Read `Abinash/Complete_Project_Summary.md` for comprehensive overview
4. Examine `Abinash/results/2D_Runs_Test_Results.csv` for raw data

The framework is designed to be modular and extensible, providing valuable spatial analysis capabilities that complement traditional FROG retrieval evaluation metrics.