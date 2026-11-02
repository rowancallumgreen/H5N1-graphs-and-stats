#!/bin/bash
#SBATCH --time=0-02:00:00                    # Request 2hr of runtime
#SBATCH --account=st-aleeks02-1          # Specify your allocation code
#SBATCH --job-name=flu_5_array         # Specify the job name
#SBATCH --nodes=1                       # Defines the number of nodes for each sub-job.
#SBATCH --ntasks-per-node=8             # Defines tasks per node for each sub-job.
#SBATCH --mem=8G                        # Request 8 GB of memory    
#SBATCH --output=ArrayOutput/array_%A_%a.out        # Redirects standard output to unique files for each sub-job.
#SBATCH --error=ArrayOutput/array_%A_%a.err         # Redirects standard error to unique files for each sub-job.
#SBATCH --mail-user=rowan.green@ubc.ca      # Email address for job notifications
#SBATCH --mail-type=ALL                 # Receive email notifications for all job events

cd /scratch/st-aleeks02-1/Rowan/Alnaji2019_plasmid
source /arc/project/st-aleeks02-1/rgreen06/miniconda3/etc/profile.d/conda.sh
conda activate fludvg_P

 
# Now you can use $INPUT_FILENAME in your job
./FluDVG_batch_working_18Jun2026.sh -p V -t 8 SRR8748891  PR8.fasta
