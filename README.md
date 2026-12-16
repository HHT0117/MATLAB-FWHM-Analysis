# MATLAB-FWHM-Analysis

MATLAB-based batch calculation of full width at half maximum (FWHM) from histogram data.
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25291622.svg)](https://doi.org/10.5281/zenodo.25291622)
## Features

- Batch processing of TXT files contained in a ZIP archive.
- Automatic identification of the maximum peak.
- Determination of half-maximum crossing points using linear interpolation.
- FWHM calculation without smoothing or baseline subtraction.
- Optional restriction of the X-axis analysis range.
- Automatic export of numerical results and visualization plots.
- Detection of tied maxima and missing half-maximum crossings.

## Requirements

- MATLAB R2016b or later
- No additional MATLAB toolboxes required

## Input data

The input ZIP archive should contain TXT files with two comma-separated columns and a header row:

- X-Value
- Histogram

An example dataset is provided in `example_data.zip`.

## Usage

1. Download `batch_FWHM.m` and `example_data.zip`.
2. Open the MATLAB script.
3. Run the script and select the input ZIP file.
4. The calculated FWHM values and visualization plots will be automatically saved in a newly generated output folder.

## Calculation method

The half-maximum level is defined as 50% of the maximum histogram value. The nearest half-maximum crossings on either side of the global maximum are determined by linear interpolation.

FWHM is calculated as the difference between the two crossing positions.

## Output

- `FWHM_results.csv`: Summary of the calculated FWHM values, peak positions, half-maximum levels, crossing positions, and calculation status.
- PNG files: Visualization of individual histograms and calculated FWHM values.
