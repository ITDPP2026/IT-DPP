# IT-DPP

## Run your panel from Zenodo

1. Use RStudio with 64-bit R on Windows. Download the [ITDPP_0.3.7.zip package](./ITDPP_0.3.7.zip) and the [run_ITDPP_Zenodo.R script](./run_ITDPP_Zenodo.R). On each GitHub file page, click **Download raw file**. Keep the package zipped. The binary was built with R 4.5.2.
2. Choose and download one of the two panel files from this repository, either [`cepanel.txt`](./cepanel.txt) or [`cpanel.txt`](./cpanel.txt). Select the downloaded file when the script asks for the drug-pair panel. Each row contains the DrugBank ID of drug A, the DrugBank ID of drug B, and breast cancer evidence (`TRUE` or `FALSE`), in that order. Include both evidence classes.
3. Open `run_ITDPP_Zenodo.R` in RStudio and click **Source**. The script checks dependencies and prompts for the files below.

| When the R console says | Select |
| --- | --- |
| Select the Windows package ITDPP_0.3.7.zip. | The downloaded **ITDPP_0.3.7.zip**. This prompt appears only if version 0.3.7 needs installation. |
| Select the drug-pair panel (e.g. cpanel.txt). | Your **cepanel.txt** or **cpanel.txt** panel. |

The package reads the nine patient RDS files from Zenodo in memory on every run. It adjusts sensitivity scores for patient effects, applies SP/MAD logistic scaling, and matches cell-type proportions by spot. It uses the bundled drug-profile mapping. [Zenodo dataset](https://zenodo.org/records/14247036)

## Run with prepared data

Download [run_ITDPP.R](./run_ITDPP.R) and the same package ZIP. Place your panel and the following three files in one folder. The two spot tables can each be supplied as an RDS file.

| Script setting | Default filename | 
| --- | --- | 
| `sensitivity_name` | `sensitivity.rds` | 
| `cell_types_name` | `cell_types.rds` |
| `profile_name` | `min_Shannon_source.csv` | 

Open the script in RStudio. Set `mode <- "prepared"`, set `input_dir` to that folder, and update `panel_name`, `sensitivity_name`, `cell_types_name`, and `profile_name` to match your filenames. Click **Source**. If prompted to install ITDPP, select the package ZIP.

## Results

Both scripts print the results folder in the R console. Open `c_pair_metrics_ranked.txt` for the ranked pairs. The folder also contains DCG figures and summary tables.
