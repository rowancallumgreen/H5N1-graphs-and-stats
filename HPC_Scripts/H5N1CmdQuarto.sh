#!/bin/bash
#SBATCH --time=06:00:00                    # Request 6hr of runtime
#SBATCH --account=st-aleeks02-1          # Specify your allocation code
#SBATCH --job-name=quarto         # Specify the job name
#SBATCH --nodes=1                       # Defines the number of nodes for each sub-job.
#SBATCH --ntasks-per-node=4             # Defines tasks per node for each sub-job.
#SBATCH --mem=128G                        # Request 8 GB of memory
#SBATCH --output=LinkageArrayOutput/Q_%A_%a.out        # Redirects standard output to unique files for each sub-job.
#SBATCH --error=LinkageArrayOutput/Q_%A_%a.err         # Redirects standard error to unique files for each sub-job.
#SBATCH --mail-user=rowan.green@ubc.ca      # Email address for job notifications
#SBATCH --mail-type=ALL                 # Receive email notifications for all job events

module load gcc
module load r
quarto -v
quarto render H5N1_DVG_identity_2June_9.23.qmd


