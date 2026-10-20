# MockITS

## Introduction

This repository contains the study-specific preprocessing configuration, R project, processed abundance tables, statistical analyses, manuscript tables, and figures used for a fungal mock-community benchmark and stool DNA-extraction method comparison.

The workflow compares:

- paired-end (PE) and forward-read-only/single-end (SE) analysis;
- ITSxpress ITS2 extraction and Cutadapt primer trimming;
- UNITE classification before and after BLAST-assisted species rescue;
- a study-specific type-strain BLAST database for mock-community benchmarking;
- DNA-extraction kits using taxonomic composition, qPCR agreement, alpha diversity, PCoA, PERMANOVA, and PERMDISP.

The manuscript-facing R Markdown files are organized by figure and supplementary table. Their generated tables, figures, and editable PowerPoint files are written directly to `Rproj/Output/`.

## Analysis overview

```text
Raw FASTQ files
  |
  +-- ITSdetector Nextflow workflow
  |     +-- sample-sheet validation and raw-read QC
  |     +-- adapter/poly-G removal and Q30 filtering
  |     +-- ITSxpress or Cutadapt preprocessing
  |     +-- paired-end or forward-read-only analysis
  |     +-- QIIME 2 DADA2 denoising
  |     +-- UNITE v10 99% taxonomy classification
  |     +-- RefSeq ITS BLAST species rescue
  |     `-- mock type-strain CustomDB classification
  |
  +-- QIIME 2 feature tables and taxonomy tables
  |     `-- tracked abundance-table caches for R
  |
  `-- R Markdown manuscript workflow
        +-- Figure 2: mock benchmark and PERMANOVA
        +-- Figure 3: qPCR-ITS2 comparison
        +-- Figure 4: stool comparison and PERMANOVA
        `-- Supplementary Tables S1-S7
```

## Preprocessing

Raw reads were processed with the fungal ITS workflow [ITSdetector](https://github.com/KitHubb/ITSdetector). The study used the copy of ITSdetector located at `/home/ksy/projects/ITSdetector` on the analysis server. The main pipeline itself is therefore maintained in the ITSdetector repository; this repository stores the study-specific parameter files, server configuration, helper scripts, and published text outputs.

Four preprocessing combinations were retained:

| Analysis branch | Parameter file | Published output directory |
| --- | --- | --- |
| ITSxpress, paired-end | `Nextflow/fig4_q30_PE_itsxpress_unite_blast_260725.yml` | `Output/fig4_q30_PE_itsxpress_unite_blast_top1_rescue/` |
| ITSxpress, forward-read-only | `Nextflow/fig4_q30_SE_itsxpress_unite_blast_260725.yml` | `Output/fig4_q30_SE_itsxpress_unite_blast_top1_rescue/` |
| Cutadapt, paired-end | `Nextflow/fig4_q30_PE_cutadapt_unite_blast_260725.yml` | `Output/fig4_q30_PE_cutadapt_unite_blast_top1_rescue/` |
| Cutadapt, forward-read-only | `Nextflow/fig4_q30_SE_cutadapt_unite_blast_260725.yml` | `Output/fig4_q30_SE_cutadapt_unite_blast_top1_rescue/` |

### Recorded preprocessing parameters

The archived YAML and Nextflow configuration record the following settings:

| Step | Setting |
| --- | --- |
| Read cleanup | adapter trimming and poly-G trimming enabled |
| Quality filtering | Q30; minimum retained length 50 bp |
| ITSxpress | ITS2 region, fungal HMM (`F`), clustering identity 1.0 |
| Primer trimming | forward `GTGARTCATCGAATCTTTG`; reverse `TCCTCCGCTTATTGATATGC` |
| DADA2 | trim-left 0, trunc-length 0, maxEE 2 per read, truncQ 2, minimum overlap 12, consensus chimera removal |
| Primary taxonomy | UNITE v10, 99% dynamic classifier; QIIME confidence 0.7 |
| QIIME 2 | 2025.7.0 |
| Cutadapt | 5.2 |
| FastQC / MultiQC | 0.12.1 / 1.27.1 |

The software versions above are taken from the `versions.yml` files published with each final run.

### Re-running ITSdetector

Install Nextflow, Java, and Singularity, clone ITSdetector, and check out commit [`e6ab8d1`](https://github.com/KitHubb/ITSdetector/commit/e6ab8d1de103914360d441f5ae04561c62f89739), which contains the `species_missing_top1_rescue` implementation used for the final July 2026 runs.

```bash
git clone https://github.com/KitHubb/ITSdetector.git
cd ITSdetector
git checkout e6ab8d1
```

Update the absolute container and database paths in `Nextflow/nextflow_260724.config`. The `fastq_1` and `fastq_2` entries in `Input/samplesheet_mock_stool_and_mock_260724.csv` must also point to locally available raw reads.

Run each of the four YAML configurations separately. The example below makes the BLAST reconciliation mode explicit because it is the mode recorded in the final output reports.

```bash
PROJECT=/path/to/260724_GutMyco_Fungal_Mock_Paper
ITSDETECTOR=/path/to/ITSdetector
PARAMS="$PROJECT/Nextflow/fig4_q30_PE_itsxpress_unite_blast_260725.yml"
OUTDIR="$PROJECT/Output/fig4_q30_PE_itsxpress_unite_blast_top1_rescue"
WORKDIR=/path/to/nextflow_work/fig4_q30_PE_itsxpress

nextflow -C "$PROJECT/Nextflow/nextflow_260724.config" \
  run "$ITSDETECTOR/main.nf" \
  -params-file "$PARAMS" \
  --input "$PROJECT/Input/samplesheet_mock_stool_and_mock_260724.csv" \
  --outdir "$OUTDIR" \
  --blast_refseq_enabled true \
  --blast_reconcile_mode species_missing_top1_rescue \
  -work-dir "$WORKDIR" \
  -resume
```

Repeat the command with the other three parameter files and matching output directories listed above.

> **Archived runner note:** `Nextflow/run_figure4_all.sh`, `Script/run_figure4_all.sh`, and `Nextflow/figure4_run_manifest.tsv` retain earlier server paths and Q20 run labels. They are provenance records, not the recommended current entry point. The retained YAML filenames and `quality_cutoff: 30` define the archived Q30 runs, although comments and internal `run_label` values still contain older Q20 wording. Confirm the primer sequences against the final library-preparation protocol before a new raw-read analysis.

## BLAST-assisted taxonomy modification

### Which BLAST workflow was used?

The final fungal outputs in this repository were generated by the BLAST module embedded in the server copy of **ITSdetector**. They were **not** generated by running [qiime2_blast_nf](https://github.com/KitHubb/qiime2_blast_nf) as a separate downstream workflow.

This is supported by the retained provenance:

- MultiQC source paths point to `/home/ksy/projects/ITSdetector/work/`;
- the study configuration uses the ITSdetector BLAST container path;
- the helper scripts call `/home/ksy/projects/ITSdetector/bin/select_blast_hits.py` and `build_blast_taxonomy.py`;
- all four final `taxonomy_blast_report.tsv` files record `species_missing_top1_rescue`.

`qiime2_blast_nf` is a separate reusable BLAST workflow and now shares several helper-script implementations with ITSdetector, but it should be cited as related software rather than as the command used to create these study outputs.

The final outputs correspond to ITSdetector commit [`e6ab8d1`](https://github.com/KitHubb/ITSdetector/commit/e6ab8d1de103914360d441f5ae04561c62f89739), the last July 2026 commit and the commit that introduced `species_missing_top1_rescue`. The retained `Script/bin/build_blast_taxonomy.py` includes one later compatibility-only rewrite, changing `{"TaxID", *RANKS}` to `set(["TaxID"] + RANKS)`. These expressions are equivalent and do not alter the taxonomy result. For the closest reproducible code state, use `e6ab8d1` together with the helper-script copies retained in this repository.

### UNITE plus RefSeq ITS species rescue

The primary taxonomy was first assigned with the UNITE classifier. Native `blastn` was then run against the fungal RefSeq ITS database configured in `Nextflow/nextflow_260724.config`.

The retained configuration and final reports show the following decision process:

1. Retrieve up to 20 BLAST targets for each ASV.
2. Retain up to five ranked candidates after applying candidate thresholds of identity >=99%, query coverage >=80%, and E-value <=1e-10.
3. Preserve an existing resolved UNITE species assignment.
4. For a missing or placeholder-like UNITE species, require the final species thresholds: identity >=99%, query coverage >=99%, E-value <=1e-10, and agreement with the assigned genus.
5. Use the top-ranked qualifying species under `species_missing_top1_rescue`. In this mode, top1 is retained even when the first two candidates have equal scores but different species; the ambiguity remains recorded in the evidence table.
6. Retain ASVs without a qualifying BLAST species as their original UNITE assignment.

The auditable outputs are stored under each run's:

```text
taxonomy_blast/<preprocessing>/<read-mode>/unite_ver10_99/
├── blast_candidates_top5.tsv
├── blast_hits_raw.tsv
├── blast_taxonomy.tsv
├── taxonomy_blast.tsv
├── taxonomy_blast_changed.tsv
├── taxonomy_blast_evidence.tsv
├── taxonomy_blast_qiime.tsv
├── taxonomy_blast_report.tsv
└── taxonomy_normalized.tsv
```

### Mock type-strain CustomDB

A separate study-specific BLAST database was built for evaluating recovery of the ten expected mock-community fungi. This is not the same as the RefSeq rescue described above.

- Reference FASTA: `Input/Mock_ATCC_typestrain/mock_fungi_type_reference_ITS.fasta`
- Formatted database and taxonomic mapping: `Database/mock_type_reference_blast/`
- Stepwise runner: `Script/run_customdb_step.sh`
- Supporting code: `Script/bin/select_blast_hits.py`, `Script/bin/build_blast_taxonomy.py`, and `Script/make_customdb_taxonomy.py`

The custom search used `blastn`, word size 7, dust filtering disabled, up to ten targets, and an E-value ceiling of 1000. The stepwise helper then ranked the hits and converted the selected type-strain assignment into the taxonomy table used for mock benchmarking.

The server-specific paths in `Script/customdb_common.sh` and `Script/run_customdb_step.sh` must be edited before use elsewhere. `Script/run_customdb_besthit_taxonomy.sh` is an incomplete archived command record and should not be used as the reproducible entry point.

## Downstream R analysis

### Core manuscript files

| File | Purpose |
| --- | --- |
| `Rproj/00_Preprocessing_QZA_to_abundance.Rmd` | Documents QIIME 2 artifact loading and verifies the tracked abundance-table cache |
| `Rproj/01_Figure2_mock_benchmark_PERMANOVA.Rmd` | Mock-community taxonomic benchmark, accuracy metrics, CustomDB comparison, PERMANOVA, PERMDISP, and Figure 2 PowerPoint |
| `Rproj/02_Figure3_qPCR_ITS2.Rmd` | Primary ITSxpress-SE qPCR/NGS comparison, sensitivity analyses, and Figure 3 PowerPoint |
| `Rproj/03_Figure4_stool_PERMANOVA.Rmd` | Stool alpha/beta diversity, PCoA, Bray-Curtis/Jaccard PERMANOVA and PERMDISP, and Figure 4 PowerPoint |
| `Rproj/04_Supplementary_tables_S1-S7.Rmd` | Copies the approved manuscript workbook formats and records the analysis source for Supplementary Tables S1-S7 |

The older R Markdown files remain as analysis history. For manuscript reproduction, use the numbered files above.

All intermediate tables required by the numbered manuscript scripts are stored
directly in `Rproj/Output/`. The manuscript scripts do not read from the legacy
analysis subdirectories. File prefixes identify the consumer:

- `figure2_*`: mock-community abundance, taxonomy, depth, and benchmark caches;
- `figure3_*`: CustomDB taxonomy and paired NGS-qPCR caches;
- `figure4_*`: stool abundance, taxonomy, and genus/species caches;
- `table_s1_*`, `table_s2_*`, `table_s5_*`, and `table_s7_*`: retained source
  tables used to verify the corresponding supplementary workbooks.

The unprefixed TSV files in `Rproj/Output/` are results regenerated by the
numbered scripts. `Table S1.xlsx` through `Table S7.xlsx` are the approved
manuscript-formatted workbooks; Table S8 is not generated by this R workflow.

### R packages

The manuscript scripts use the following packages:

```r
install.packages(c(
  "tidyverse", "ggplot2", "ggh4x", "vegan", "permute",
  "patchwork", "scales", "RColorBrewer", "officer", "rvg",
  "openxlsx", "rmarkdown", "remotes", "BiocManager"
))

BiocManager::install("phyloseq")
remotes::install_github("jbisanz/qiime2R")
remotes::install_github("JBUH-skin-microbiome/jbsmRpackage")
```

`qiime2R` is loaded by the preprocessing Rmd; QZA contents are read only when the excluded QZA files are mounted under `Output/`. The figure scripts use `jbsmRpackage` for the laboratory plotting style.

### Rendering order

Open `Rproj/Rproj.Rproj`, or start R with `Rproj/` as the working directory. The scripts use paths relative to that directory.

```r
setwd("Rproj")

rmarkdown::render(
  "00_Preprocessing_QZA_to_abundance.Rmd",
  output_dir = "Output"
)
rmarkdown::render(
  "01_Figure2_mock_benchmark_PERMANOVA.Rmd",
  output_dir = "Output"
)
rmarkdown::render(
  "02_Figure3_qPCR_ITS2.Rmd",
  output_dir = "Output"
)
rmarkdown::render(
  "03_Figure4_stool_PERMANOVA.Rmd",
  output_dir = "Output"
)
rmarkdown::render(
  "04_Supplementary_tables_S1-S7.Rmd",
  output_dir = "Output"
)
```

Figures 2-4 are exported as editable PowerPoint files through `officer` and `rvg`:

```text
Rproj/Output/Figure2_manuscript.pptx
Rproj/Output/Figure3_manuscript.pptx
Rproj/Output/Figure4_manuscript.pptx
```

The supplementary-table script expects the approved `Table S1.xlsx` through `Table S7.xlsx` manuscript templates. By default it reads the laboratory manuscript directory. On another computer, set the template directory before rendering:

```r
Sys.setenv(
  MOCKITS_MANUSCRIPT_TABLE_DIR = "/path/to/manuscript/table/templates"
)
```

Table S8 is not generated by R and is intentionally outside this workflow.

## Statistical design notes

- Mock benchmark analyses use 12 independent mock DNA extracts: three extraction kits by four replicate blocks.
- Workflow effects are permuted within DNA extracts, while kit effects move whole extracts within replicate blocks.
- Stool analyses distinguish DNA-extract units from multiple bioinformatic profiles generated from the same extract.
- PERMANOVA results are accompanied by PERMDISP checks because differences in dispersion can affect PERMANOVA interpretation.
- Figure 3 uses the ITSxpress-SE CustomDB result as its primary NGS readout and retains the other preprocessing combinations for sensitivity analyses.

## Repository structure

```text
MockITS/
├── Input/
│   ├── metadata_mock_stool_and_mock_260724.tsv
│   ├── samplesheet_mock_stool_and_mock_260724.csv
│   ├── Mock_ATCC_typestrain/       # ten-species mock reference FASTA
│   `-- qPCR/                       # Figure 3 qPCR input
├── Database/
│   `-- mock_type_reference_blast/  # formatted mock type-strain BLAST DB
├── Nextflow/
│   ├── nextflow_260724.config      # containers, databases, resources, defaults
│   ├── fig4_q30_*.yml              # four study parameter sets
│   ├── figure4_run_manifest.tsv    # archived earlier run manifest
│   `-- run_figure4_all.sh           # archived earlier runner
├── Script/
│   ├── bin/                        # BLAST hit selection/taxonomy helpers
│   ├── customdb_common.sh          # server-specific CustomDB paths
│   ├── run_customdb_step.sh        # stepwise CustomDB workflow
│   `-- make_customdb_taxonomy.py   # QIIME-style taxonomy conversion
├── Output/
│   `-- fig4_q30_*_top1_rescue/     # four ITSdetector published result trees
├── Rproj/
│   ├── 00_Preprocessing_QZA_to_abundance.Rmd
│   ├── 01_Figure2_mock_benchmark_PERMANOVA.Rmd
│   ├── 02_Figure3_qPCR_ITS2.Rmd
│   ├── 03_Figure4_stool_PERMANOVA.Rmd
│   ├── 04_Supplementary_tables_S1-S7.Rmd
│   ├── Rproj.Rproj
│   `-- Output/                     # R input caches and manuscript outputs
`-- README.md
```

## Data availability and repository limits

Raw FASTQ files, QIIME 2 binary artifacts (`.qza` and `.qzv`), container images, Nextflow work directories, and large generated HTML reports are intentionally excluded from Git.

The repository does retain:

- sample metadata and the qPCR input table;
- study-specific Nextflow parameter files and configuration;
- plain-text QC summaries and software versions;
- exported FASTA and taxonomy evidence tables;
- analysis-ready abundance-table caches under `Rproj/Output/`;
- R Markdown analysis code and manuscript-facing outputs.

Consequently, the manuscript-level R analyses can be rerun from the tracked abundance tables without downloading the original QZA files. A complete raw-read-to-QZA rerun additionally requires the raw FASTQ files, UNITE classifier, RefSeq ITS BLAST database, NCBI taxdump, containers, and ITSdetector workflow described above.

## Citation

Citation information will be added after publication of the associated manuscript.
