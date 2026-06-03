#!/bin/bash
#SBATCH --time=02:00:00                    # Request 2hr of runtime
#SBATCH --account=st-aleeks02-1          # Specify your allocation code
#SBATCH --job-name=H5_linkage         # Specify the job name
#SBATCH --nodes=1                       # Defines the number of nodes for each sub-job.
#SBATCH --ntasks-per-node=4             # Defines tasks per node for each sub-job.
#SBATCH --mem=8G                        # Request 8 GB of memory
#SBATCH --output=NdelArrayOutput/H5linkage_%A_%a.out        # Redirects standard output to unique files for each sub-job.
#SBATCH --error=NdelArrayOutput/H5linkage_%A_%a.err         # Redirects standard error to unique files for each sub-job.
#SBATCH --mail-user=rowan.green@ubc.ca      # Email address for job notifications
#SBATCH --mail-type=ALL                 # Receive email notifications for all job events
#SBATCH --array=1-217

module load gcc
module load r

# Read the corresponding line from the lookup tables
START=$(sed -n "${SLURM_ARRAY_TASK_ID}p" StartIndex.txt)
END=$(sed -n "${SLURM_ARRAY_TASK_ID}p" EndIndex.txt)

cp DVGness_MP_template.R Batch_"$START"_"$END"_H5_Ndel.R 
sed -i "s/Start<-1/Start<-$START/" Batch_"$START"_"$END"_H5_Ndel.R
sed -i "s/End<-10/End<-$END/" Batch_"$START"_"$END"_H5_Ndel.R
Rscript --vanilla Batch_"$START"_"$END"_H5_Ndel.R

