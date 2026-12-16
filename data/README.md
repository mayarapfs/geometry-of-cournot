# Data

No data file is distributed in the public repository (`.gitignore` leaves them out; the
copies in this folder on the author's computer are for running the programs). Nothing was collected for this paper: every
input comes from another paper's replication files or from a public source, and readers
are asked to download each one from its source, as below, and place it in this folder
under the file name shown. The programs in `code/` then read the files as they are.
`run_all.sh` skips any program whose inputs are missing and leaves the shipped
`results/` and `paper/figures/` in place.

## Laboratory experiments (appendices on experiments and simulations)

The three data sets are the authors' replication files, deposited at heiDATA, the data
repository of Heidelberg University (https://heidata.uni-heidelberg.de).

| Save as | Paper | Data DOI |
|---|---|---|
| `hno2004_data_two_are_few.tab` | Huck, Normann and Oechssler (2004), "Two Are Few and Four Are Many: Number Effects in Experimental Oligopolies", Journal of Economic Behavior and Organization | 10.11588/DATA/10017 |
| `ahow2010_data.dta` | Apesteguia, Huck, Oechssler and Weidenholzer (2010), "Imitation and the Evolution of Walrasian Behavior: Theoretically Fragile but Behaviorally Robust", Journal of Economic Theory | 10.11588/DATA/10021 |
| `hno2002_data.xlsx` | Huck, Normann and Oechssler (2002), "Stability of the Cournot Process: Experimental Evidence", International Journal of Game Theory | 10.11588/DATA/10014 |

The file names above are the names the programs expect; the names at the source differ
(for the first, the tab-delimited version of `data_two_are_few`; for the other two, the
Stata and Excel data files). The three DOIs resolve to heiDATA; the landing pages could not
be opened automatically when this file was written, so check the titles on arrival.

## Kenyan maize markets

Bergquist and Dinerstein (2020), "Competition and Entry in Agricultural Markets:
Experimental Evidence from Kenya", American Economic Review 110(12). Replication package:
openICPSR project 119743, linked from the article's page at the AEA. Download it, unzip
it, and place it here so that these files exist:

    data/Berquist and Dinerstein (2020)/temp/trader_analysis_data_trim.csv
    data/Berquist and Dinerstein (2020)/temp/mkt_week_derivatives.csv
    data/Berquist and Dinerstein (2020)/temp/general_supply_estimates.csv
    data/Berquist and Dinerstein (2020)/temp/simple_demand_estimates.csv
    data/Berquist and Dinerstein (2020)/temp/simple_demand_bootstrap.csv
    data/Berquist and Dinerstein (2020)/temp/general_demand_estimates.csv
    data/Berquist and Dinerstein (2020)/temp/transaction_analysis_data.csv
    data/Berquist and Dinerstein (2020)/temp/market_analysis_data_trim.csv
    data/Berquist and Dinerstein (2020)/temp/bootstrap/demand_est/general_demand_bootstrap_estimates.csv

(The folder name follows the spelling used in the programs.) The files are the authors'
outputs and are used as distributed; their MATLAB estimation was not rerun.
`10_maize.py` then writes `data/maize/market_weeks.csv` and
`data/maize/market_weeks_tested.csv` (one row per market and week), which
`11_maize_robustness.py` and `14_maize_general_demand_uncertainty.py` read. The last
re-implements the authors' MATLAB derivative step in Python to propagate the bootstrap
draws of the general demand parameters into the market-week slopes (about 20 minutes).

