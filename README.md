# H5N1 graphs and stats

This project includes all R code created by Rowan Green for the H5N1 DVG prevalence / host signature project.

## Scripts

### PICKLEREAD.ipynb

Purpose: Convert DVG breakpoint info from pkl file into csv files for working in R. Breakpoint positions are corrected to align with base reference A/cattle/Texas/24-008749-003/2024.

Location: HPC_Scripts/

Input: Data/FluDVG_FinalSamplesDict_22Sept25.pkl

Output: Data/PklOutput/

### ReceivePickle.R

Purpose: Receive output from PICKLEREAD.ipynb and make easy to work with .csv files for each segment

Location: HPC_Scripts/

Input: Data/PklOutput/

Output: Data/Deletions_Duplications/

### BatchJob_Ndel.sh

Purpose: To run DVGness_MP_template.R on HPC

Location: HPC_Scripts/

Input: Data/StartIndex.txt Data/EndIndex.txt HPC_Scripts/DVGness_MP_template.R

### DVGness_MP_template.R

Purpose: Calculate the number of reads carrying deletions containing each base in each sample. E.g. 30 reads carry deletions for position 30 of segment HA in sample SRR31597247. The highest 250bp rolling average for each segment in each sample is also calculated.

Location: HPC_Scripts/

Input: Data/Deletions_Duplications/

Output: Data/Ndeleted/ Data/Avg_Ndeleted/

### Template

Purpose:

Location:

Input:

Output:
