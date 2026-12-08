# MockITS

## Introduction

This repository contains the preprocessing scripts, processed abundance tables, and manuscript figures and tables used in this study.

The study compares fungal ITS analysis methods and DNA extraction kits using mock-community and human stool samples.

**Related publication:**

Kim SY et al. (2026). [Taxon-Specific Bias in DNA Extraction and ITS2 Amplicon Sequencing of the Human Gut Mycobiome Revealed by a Whole-Cell Fungal Mock Community](https://doi.org/10.4014/jmb.2611.11001). *Journal of Microbiology and Biotechnology*, 36(12): e2611001.

## Analysis overview

Raw sequencing reads were processed with [ITSdetector](https://github.com/KitHubb/ITSdetector) using four study-specific YAML files. The resulting profiles were compared by preprocessing method (ITSxpress or Cutadapt) and read strategy (paired-end or forward-read-only).

| Preprocessing | Read strategy | ITSdetector parameter file |
|---|---|---|
| ITSxpress | Paired-end | `Server/Nextflow/fig4_q30_PE_itsxpress_unite_blast_260725.yml` |
| ITSxpress | Forward-read-only | `Server/Nextflow/fig4_q30_SE_itsxpress_unite_blast_260725.yml` |
| Cutadapt | Paired-end | `Server/Nextflow/fig4_q30_PE_cutadapt_unite_blast_260725.yml` |
| Cutadapt | Forward-read-only | `Server/Nextflow/fig4_q30_SE_cutadapt_unite_blast_260725.yml` |

The final server results correspond to ITSdetector commit [`e6ab8d1`](https://github.com/KitHubb/ITSdetector/commit/e6ab8d1de103914360d441f5ae04561c62f89739).

```text
Raw FASTQ files
      |
      v
ITSdetector
  ├─ ITSxpress or Cutadapt
  ├─ paired-end or forward-read-only
  ├─ DADA2 feature-table generation
  ├─ UNITE taxonomy assignment
  ├─ BLAST-assisted taxonomy modification
  `─ mock type-strain CustomDB comparison
      |
      v
Abundance and taxonomy tables
      |
      v
R manuscript figures and supplementary tables
```

## Repository structure

`Server/` contains the upstream ITSdetector inputs, configuration, helper scripts, database, and server outputs. `Rproj/` contains the downstream R analyses and their results.

```text
MockITS/
├─ Server/
│  ├─ Input/                       # metadata, sample sheet, qPCR, references
│  ├─ Database/                    # mock type-strain BLAST database
│  ├─ Nextflow/                    # ITSdetector YAML and config files
│  ├─ Script/                      # server helper scripts
│  └─ Output/                      # ITSdetector results
│
├─ Rproj/
│  ├─ analysis/
│  │  ├─ final/                    # manuscript R Markdown files
│  │  └─ old/                      # earlier and exploratory analyses
│  ├─ results/
│  │  ├─ old/                      # intermediate tables and earlier outputs
│  │  └─ final/                    # final HTML, PPTX, and Tables S1-S7
│  └─ Rproj.Rproj
│
└─ README.md
```

Raw FASTQ files and QIIME 2 artifacts (`.qza` and `.qzv`) are kept locally and are not uploaded to GitHub. The intermediate abundance and taxonomy tables required for the downstream R analyses are retained in `Rproj/results/old/`.

The previous directory layout used by the archived R scripts is documented in `Rproj/analysis/old/README.md`.

## Figures and tables

| Manuscript item | R Markdown file | Main output |
|---|---|---|
| Preprocessing and abundance-table loading | `Rproj/analysis/final/00_Preprocessing_QZA_to_abundance.Rmd` | Intermediate tables in `Rproj/results/old/` |
| Figure 2 | `Rproj/analysis/final/01_Figure2_mock_benchmark_PERMANOVA.Rmd` | `Rproj/results/final/Figure2_manuscript.pptx` |
| Figure 3 | `Rproj/analysis/final/02_Figure3_qPCR_ITS2.Rmd` | `Rproj/results/final/Figure3_manuscript.pptx` |
| Figure 4 | `Rproj/analysis/final/03_Figure4_stool_PERMANOVA.Rmd` | `Rproj/results/final/Figure4_manuscript.pptx` |
| Supplementary Tables S1-S7 | `Rproj/analysis/final/04_Supplementary_tables_S1-S7.Rmd` | `Rproj/results/final/Table S1.xlsx` through `Table S7.xlsx` |

Rendered HTML reports are also stored in `Rproj/results/final/`. Table S8 was not generated in R and is not included in this workflow.


## Citation
Kim S, Rintarhat P, Kim HH, Yang JD, Lee MR, Cho Y, Jung WH, Park J.  Taxon-Specific Bias in DNA Extraction and ITS2 Amplicon Sequencing of the Human Gut Mycobiome Revealed by a Whole-Cell Fungal Mock Community.  J. Microbiol. Biotechnol. 2026;36:1-10.  https://doi.org/10.4014/jmb.2611.11001

