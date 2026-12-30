# MATLAB-FWHM-Analysis

MATLAB-based batch calculation of full width at half maximum (FWHM) from histogram data.

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25291622.svg)](https://doi.org/10.5281/zenodo.25291622)

The DOI links to the archival record for this software. The code initially uploaded was incorrect; the current script is the intended FWHM analysis script.

## Features

- Batch processing of DAT files in a local folder.
- Restriction of the X-axis analysis range (default: 2.5 < X < 4.5).
- Shape-preserving piecewise cubic interpolation (PCHIP) to 2,000 points.
- Savitzky–Golay smoothing with a window of 21 points.
- Automatic identification of the maximum peak and half-maximum crossings.
- FWHM calculation by linear interpolation at the two half-maximum crossings.
- Numerical integration using the trapezoidal rule.
- Display of the original data, interpolated and smoothed curves, and half-maximum points.
- Export of per-file measurements, mean FWHM, and standard deviation.

## Requirements

- MATLAB R2018b or later (for `yline`).
- The script uses built-in MATLAB functions.

## Input data

Each `.dat` file should contain numeric data with at least two columns, with no text header:

- Column 1: X-Value
- Column 2: Histogram

The X values should be distinct and ordered, and sufficient data must fall within the selected X-axis range.

The example dataset in `example_data.zip` uses an earlier input format; extract and convert its files to numeric DAT files before using them with the current script.

## Usage

1. Download `batch_FWHM.m`.
2. Create a folder named `x25` in the MATLAB working directory and place the DAT files inside it.
3. Change `folderPath` in the script if using another input folder.
4. Adjust the X-axis range in `validIdx` if required.
5. Run the script in MATLAB. Figures are displayed interactively and numerical results are written to the `output` folder.

## Calculation method

The script retains data within the specified X-axis range, interpolates the histogram using PCHIP to 2,000 points, and applies Savitzky–Golay smoothing with a window of 21 points.

The half-maximum level is defined as 50% of the maximum value of the smoothed curve. The nearest crossings on either side of the peak are obtained by linear interpolation. FWHM is calculated as the absolute difference between the two crossing positions. If either crossing is missing, the FWHM is reported as NaN.

The area is obtained by trapezoidal integration of the interpolated and smoothed curve over the selected range. No baseline subtraction is applied.

## Output

- `output/origin_style_halfwidth.dat`: Tab-delimited per-file results, including the peak coordinates, half-maximum level, crossing positions, FWHM, and integrated area.
- `output/X25.dat`: Mean FWHM, standard deviation, and the peak height and FWHM of each processed file.
- MATLAB figures: Interactive visualizations of individual histograms and half-maximum crossings.

The summary uses MATLAB's default mean and standard deviation calculations, so missing FWHM values (NaN) propagate to the summary statistics.
