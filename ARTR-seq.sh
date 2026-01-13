module load Anaconda3/2022.05
module load Bowtie2/2.4.4-GCC-11.2.0
module load STAR/2.7.9a-GCC-11.2.0
module load SAMtools/1.15.1-GCC-11.2.0
module load deepTools/3.5.1-foss-2021b
module load MACS2
conda init bash
source ~/.bashrc
eval "$(conda shell.bash hook)"
#conda create -n "cutadapt"
conda activate /home/kfang/.conda/envs/cutadapt_4.6
#conda install -c conda-forge -c bioconda -c defaults cutadapt

#cutadapt -j 16 --nextseq-trim=20 --action=trim -m 1\
#		-a AGATCGGAAGAGCACACGTCTGAACTCCAG \
#		-A AGATCGGAAGAGCGTCGTGTAGGGAAAGAG \
#		-o ${Trim_folder}/${name}_Trim_R1.fastq.gz -p ${Trim_folder}/${name}_Trim_R2.fastq.gz ${fastq_folder}/${sample}_R1_001.fastq.gz ${fastq_folder}/${sample}_R2_001.fastq.gz > ${Trim_folder}/log_Trim

cutadapt -j 16 --nextseq-trim=20 --action=trim -m 1\
                -u 10 \
                -U 10 \
                -o ${Trim_folder}/${name}_Trim_R1.fastq.gz -p ${Trim_folder}/${name}_Trim_R2.fastq.gz ${fastq_folder}/${sample}_R1_001.fastq.gz ${fastq_folder}/${sample}_R2_001.fastq.gz > ${Trim_folder}/log_Trim


bowtie2 --very-sensitive --threads 4 -x ${ref} -1 ${Trim_folder}/${name}_Trim_R1.fastq.gz -2 ${Trim_folder}/${name}_Trim_R2.fastq.gz -S ${Sam_folder}/${name}.sam
samtools view -b -f 0x2 -S ${Sam_folder}/${name}.sam | samtools sort -@ 4 -o ${Bam_folder}/${name}.sorted.bam
#samtools view -uf 0x2 ${Sam_folder}/${name}.sam | samtools sort -@ 4 -o ${Bam_folder}/${name}.sorted.bam
samtools index ${Bam_folder}/${name}.sorted.bam
bamCoverage --binSize 5 --extendReads --normalizeUsing CPM --blackListFileName ${mouse_blacklist} -b ${Bam_folder}/${name}.sorted.bam -o ${Bigwig_folder}/${name}.sorted.rpm.bw
macs2 callpeak -f BAMPE -g mm --keep-dup all -t ${Bam_folder}/${name}.sorted.bam --outdir ${MACS2_folder} -n ${name}_narrow 
