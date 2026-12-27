# Financial_Crash_Landscape_Analysis_using_TDA
Topological Data Analysis of a Financial Time Series for insights from Landscapes for detecting Financial Crashes

The goal of this study was to replicate the results of the original paper by Gidea and Katz (2017) and draw special inferences on the usage of Topological Data Analysis (TDA) as a novel method to identify warning signs for impending nancial crashes. This was done by a multivariate time series analysis of four major US stock market indices, namely the S&P 500, Dow Jone Industrial Average (DJIA), NASDAQ, and Russell 2000. The usage of persistent homology to identify and quantify topological patterns is illustrated here. Persistence of detected transient loops are measured and then encoded into real-valued functions referred to as 'persistence landscapes'. Their temporal changes are quantied via their Lp norms.

## Preparing the four CSVs (optional, base R)

For readers looking for the data in [issue #3](https://github.com/Sidcito/Financial_Crash_Landscape_Analysis_using_TDA/issues/3), export daily
adjusted closes from a provider you have access to. Use the same date range
for all four series. These are common Yahoo Finance search symbols. Confirm
the index identity and adjustment method with your provider.

| Index | Symbol | Save as |
| --- | --- | --- |
| S&P 500 | `^GSPC` | `SP500.csv` |
| Dow Jones Industrial Average | `^DJI` | `DowJones.csv` |
| NASDAQ Composite | `^IXIC` | `Nasdaq.csv` |
| Russell 2000 | `^RUT` | `Russell2000.csv` |

Use comma-separated UTF-8 files with one row per trading date. Extra columns
are fine. A minimal synthetic example is:

```csv
Date,Adj Close
2008-09-12,100
2008-09-15,90
```

From the repository root, replace **only the four read.csv calls** with:

```r
source("inspect_indices.R")
indices <- inspect_indices("data")  # directory containing the CSVs
SP <- indices$SP
DJIA <- indices$DJIA
NASDAQ <- indices$NASDAQ
Russell <- indices$Russell
```

Keep the next cell's row reversals. The helper returns newest-first rows
so that Russell's date positions match the chronological merged data.
It accepts both `Adj Close` and `Adj.Close`. It stops on duplicate or invalid
dates, nonpositive or missing adjusted closes, and dates absent from only
some series. Review discrepancies at the source. No prices are filled and
no files are changed.

A shared gap is invisible to this check. Verify coverage separately, including
the example dates from 1997-01-02 to 2009-10-02 and enough earlier observations
for the rolling windows. The original data snapshot is not bundled here.

Run the synthetic checks with `Rscript --vanilla test_inspect_indices.R`.
