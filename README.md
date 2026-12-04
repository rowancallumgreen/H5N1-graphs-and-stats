# H5N1 graphs and stats

This project includes all R code created by Rowan Green for the H5N1 DVG prevalence / host signature project.

## Scripts

### PICKLEREAD.ipynb

Purpose: Convert DVG breakpoint info from pkl file into csv files for working in R. Breakpoint positions are corrected to align with base reference A/cattle/Texas/24-008749-003/2024.

Location: HPC_Scripts/

Input: Data/FluDVG_FinalSamplesDict_22Sept25.pkl

Output: Data/PklOutput/

### ReceivePickle.R

Purpose: Receive output from PICKLEREAD.ipynb and make easy to work with .csv files for each segment.

Location: HPC_Scripts/

Input: Data/PklOutput/

Output: Data/Deletions_Duplications/

### BatchJob_Ndel.sh

Purpose: To run DVGness_MP_template.R on HPC by making multiple subscripts to parallelise.

Location: HPC_Scripts/

Input:

-   Data/StartIndex.txt

-   Data/EndIndex.txt

-   HPC_Scripts/DVGness_MP_template.R

### DVGness_MP_template.R

Purpose: Calculate the number of reads carrying deletions containing each base in each sample. E.g. 30 reads carry deletions for position 30 of segment HA in sample SRR31597247. The highest 250bp rolling average for each segment in each sample is also calculated.

Location: HPC_Scripts/

Input: Data/Deletions_Duplications/

Output:

-   Data/Ndeleted/

-   Data/Avg_Ndeleted/

### H5N1_linkageBatchJob.sh

Purpose: Run Batch_template_H5_linkage.R on HPC parallelising by making multiple copies of Batch_template_H5_linkage.R to take different file sets.

Location: HPC_Scripts/

Input:

-   Data/H5_batch_starts.txt

-   Data/H5_batch_ends.txt

-   HPC_Scripts/Batch_template_H5_linkage.R

### Batch_template_H5_linkage.R

Purpose: Take ViReMa output with ReadEntry option turned on and transform it into workable csv files. Note: Recombination junction positions are relative to the sample specific reference, *not* corrected to align with base reference A/cattle/Texas/24-008749-003/2024, this only has an effect in a small subset of samples.

Location: HPC_Scripts/

Input: Data/IntraBED_ReadEntry_3Nov25/

Output: Data/ReadData/H5N1_read_data\_\*.csv

### Prep_DVGabundance_measures.qmd

Purpose: Calculate DVG abundance measure on a per segment scale. Preps raw and adjusted metrics used in paper as well as extra metrics not used in the final manuscript.

Location: Quarto_R_scripts/

Input:

-   Data/Avg_Ndeleted/Avg_Ndeleted_all.csv

-   Data/FluDVG_Dataset_Report_22Sept25_HostGroups.tsv

-   Data/H5N1_base_reference.csv

-   Data/100_depth_SRAs.txt

-   Data/FluDVG_CoverageStats.txt

Output: Data/FluDVG_Dataset_Report_22Sept25_HostGroups_4DVGmethods.csv

### H5N1_DVG_abundance.qmd

Purpose: Produce figures 3-5 and supplementary related to DVG abundance including beta regression model.

Location: Quarto_R_scripts/

Input:

-   Data/FluDVG_Dataset_Report_22Sept25_HostGroups_4DVGmethods.csv

-   Data/H5N1_base_reference.csv

-   Data/Alnaji2019_plasmid/SRR8748891_ViReMa_1_fuzz0_50freqGit_18Jun2026/SRR8748891_ViReMa_1.coverage-stats.txt

-   Alnaji2019_plasmid/SRR8748891_ViReMa_2_fuzz0_50freqGit_18Jun2026/SRR8748891_ViReMa_2.coverage-stats.txt

-   Alnaji2019_plasmid/BEDFiles/

-   Data/Juncs_mincount5/

-   Data/sequence.fasta

Output:

-   Data/100_depth_SRAs.txt

-   Output_Figs_etc/Supp_DelVG_abundance_metrics.png

-   Data/TableS1_alnaji_plasmid_control.csv

-   Output_Figs_etc/VGAM_Breakpoint_Model.png

-   Output_Figs_etc/Fig6_BreakPointPlot.pdf

-   Output_Figs_etc/DVG_abundance_groups_over_30.png

-   Output_Figs_etc/Fig3_MultMethods.pdf

-   Output_Figs_etc/Fig4_BetaRegression.pdf

-   Output_Figs_etc/covLength.png

### H5N1CmdQuarto.sh

Purpose: Run H5N1_DVG_identity.qmd on the HPC

Location: HPC_Scripts/

Input: Quarto_R_scripts/H5N1_DVG_identity.qmd

### H5N1_DVG_identity.qmd

Purpose: Make figures related to individual DVG identity including filtering based on linkage (\>1 recombination event carried on 1 read pair). Main output is figure 2. This script can be run locally with a set of smaller pilot test files or on an HPC with the full files contained in Data/ReadData/.

Location: Quarto_R_scripts/

Input:

-   file.csv (concatenate all files in Data/ReadData/ to reproduce this file or use the small pilot file Data/file_250k.csv)

-   Data/FluDVG_Dataset_Report_22Sept25_HostGroups.tsv

-   Data/H5N1_base_reference.csv

-   Data/SNP_counts/

-   Data/100_depth_SRAs.txt

Output:

-   Output_Figs_etc/H5N1_DVG_identity_output/PaperText.csv

-   Output_Figs_etc/H5N1_DVG_identity_output/VariantQuantiles_DelVG_SNP.csv

-   Output_Figs_etc/H5N1_DVG_identity_output/Figures_H5N1_Identity.RData

### H5N1_figures_identity.qmd

Purpose: Take figure data saved by H5N1_DVG_identity.qmd and output into final manuscript figure 2 & associated sup figs.

Location: Quarto_R_scripts/

Input: Data/Figures_H5N1_Identity.RDataFigures_H5N1_Identity.RData

Output:

-   Output_Figs_etc/Figure2Full_heatmap_over5reads_unlinked.pdf

-   Output_Figs_etc/F_linkage-all-5panel.summary.png

-   Output_Figs_etc/DI_enrichment.png

-   Output_Figs_etc/SupHorns.png
