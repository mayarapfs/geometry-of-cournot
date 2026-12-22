# Data Sources, Licenses, and Download Instructions

The laboratory and Belgian coal inputs come from replication packages released under open
licenses that permit redistribution with attribution (**Open Data Commons Attribution
License 1.0** and **CC0 1.0**), so the exact files the scripts read are included in this
`data/` folder, unmodified from their original deposits. The Kenyan maize inputs are **not
included**, because their license could not be confirmed to permit redistribution:
download them from the authors' replication package as described in Section 1. Without
them, `run_all.sh` skips the maize programs and leaves the shipped `results/` and
`paper/figures/` in place. Full citations, persistent DOIs, license terms, and download
instructions appear below.

---

## 1. Kenyan maize markets (Section 4 & Appendix A)

- **Paper:** Lauren Falcao Bergquist and Michael Dinerstein (2020), "Competition and Entry
  in Agricultural Markets: Experimental Evidence from Kenya," *American Economic Review*
  110(12): 3705–3747.
- **Source & DOI:** AEA Data and Code Repository on openICPSR, Project 119743,
  https://doi.org/10.3886/E119743V1.
- **Not included in this repository.** Download openICPSR project 119743 from the DOI
  above (free registration required), unzip it, and place the files from its `temp/`
  folder so that these paths exist (the folder spelling matches the path used in
  `code/10_maize.py`):
  - `data/Berquist and Dinerstein (2020)/temp/trader_analysis_data_trim.csv`
  - `data/Berquist and Dinerstein (2020)/temp/mkt_week_derivatives.csv`
  - `data/Berquist and Dinerstein (2020)/temp/general_supply_estimates.csv`
  - `data/Berquist and Dinerstein (2020)/temp/simple_demand_estimates.csv`
  - `data/Berquist and Dinerstein (2020)/temp/simple_demand_bootstrap.csv`
  - `data/Berquist and Dinerstein (2020)/temp/general_demand_estimates.csv`
  - `data/Berquist and Dinerstein (2020)/temp/transaction_analysis_data.csv`
  - `data/Berquist and Dinerstein (2020)/temp/market_analysis_data_trim.csv`
  - `data/Berquist and Dinerstein (2020)/temp/bootstrap/demand_est/general_demand_bootstrap_estimates.csv`
- **Intermediate files written by `code/10_maize.py`:**
  - `data/maize/market_weeks.csv` and `data/maize/market_weeks_tested.csv` (one row per
    market-week; read by `code/11_maize_robustness.py`,
    `code/14_maize_general_demand_uncertainty.py`, and
    `additional_analyses/inverse_bounds/code/01_inverse_bounds.py`).
  These derived files are not included either; `code/10_maize.py` writes them once the
  files above are in place.

---

## 2. Belgian coal labor markets (Section 5)

- **Paper:** Vincent Delabastita and Michael Rubens (2025), "Colluding against Workers,"
  *Journal of Political Economy*.
- **Source & DOI:** Harvard Dataverse, https://doi.org/10.7910/DVN/FG1JSE.
- **License:** Creative Commons Zero 1.0 Universal (**CC0 1.0** Public Domain Dedication),
  https://creativecommons.org/publicdomain/zero/1.0/. Unrestricted redistribution permitted.
- **Included files (unmodified outputs of the authors' `dr_main.do`):**
  - `data/delabastita_rubens_2025/data/temp/tempap.dta`
  - `data/delabastita_rubens_2025/data/temp/bsestimates.dta`
- **Usage:** `code/16_coal_cartel.py` reads these two files and writes
  `results/coal_*` and `paper/figures/fig_coal.pdf`.
- **To download independently:** Download the Harvard Dataverse package above, run the
  authors' `dr_main.do` (or extract the two `.dta` files), and place them at the paths
  above. Use `tempap.dta`, not `data_cournot.dta` (the latter is overwritten by the final
  bootstrap draw).

---

## 3. Laboratory quantity-competition experiments (Appendix B & Appendix C)

- **Source:** Authors' replication files deposited at heiDATA (Heidelberg University
  Research Data Repository, https://heidata.uni-heidelberg.de).
- **License:** Open Data Commons Attribution License (**ODC-By**) v1.0,
  http://opendatacommons.org/licenses/by/1.0/ (as stated in each dataset's heiDATA terms),
  permitting redistribution with attribution to the original authors and DOIs.
- **Included files (unmodified, renamed for consistent script input):**

| File in `data/` | Paper | Data DOI |
|---|---|---|
| `hno2004_data_two_are_few.tab` | Huck, Normann, and Oechssler (2004), "Two Are Few and Four Are Many: Number Effects in Experimental Oligopolies," *Journal of Economic Behavior & Organization* | https://doi.org/10.11588/DATA/10017 |
| `ahow2010_data.dta` | Apesteguia, Huck, Oechssler, and Weidenholzer (2010), "Imitation and the Evolution of Walrasian Behavior: Theoretically Fragile but Behaviorally Robust," *Journal of Economic Theory* | https://doi.org/10.11588/DATA/10021 |
| `hno2002_data.xlsx` | Huck, Normann, and Oechssler (2002), "Stability of the Cournot Process: Experimental Evidence," *International Journal of Game Theory* | https://doi.org/10.11588/DATA/10014 |

- **To download independently:** Download the three files from their heiDATA DOIs above and
  save them in `data/` under the file names shown in the table.
