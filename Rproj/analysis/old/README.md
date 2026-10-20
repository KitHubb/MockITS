# Legacy analysis scripts

This directory preserves the exploratory and pre-manuscript R Markdown files
without rewriting their original analysis logic. They were written against the
project layout used before the October 2026 reorganization.

## Previous project layout

```text
MockITS/
├─ Database/
│  └─ mock_type_reference_blast/
├─ Input/
│  ├─ Mock_ATCC_typestrain/
│  ├─ qPCR/
│  ├─ metadata_mock_stool_and_mock_260724.tsv
│  └─ samplesheet_mock_stool_and_mock_260724.csv
├─ Output/
│  ├─ fig4_q30_PE_itsxpress_unite_blast_top1_rescue/
│  ├─ fig4_q30_SE_itsxpress_unite_blast_top1_rescue/
│  ├─ fig4_q30_PE_cutadapt_unite_blast_top1_rescue/
│  └─ fig4_q30_SE_cutadapt_unite_blast_top1_rescue/
├─ Script/
├─ nextflow/
└─ Rproj/
   ├─ *.Rmd
   └─ Output/
      ├─ manuscript intermediate tables
      ├─ exploratory figures and tables
      └─ manuscript PPTX and supplementary workbooks
```

The legacy Rmd files generally assumed that R was running from `Rproj/`:

- `../Input/...` referred to the former root-level `Input/` directory.
- `../Output/...` referred to the former root-level server output directory.
- `./Output/...` referred to the former `Rproj/Output/` directory.

## Current path mapping

| Previous location | Current location |
|---|---|
| `Database/` | `Server/Database/` |
| `Input/` | `Server/Input/` |
| `Output/` | `Server/Output/` |
| `Script/` | `Server/Script/` |
| `nextflow/` | `Server/Nextflow/` |
| `Rproj/Output/` intermediate files | `Rproj/results/old/` |
| `Rproj/Output/` final manuscript files | `Rproj/results/final/` |

These scripts are retained as analysis references. They are not guaranteed to
render from the current layout unless their legacy paths are mapped to the
locations above. The maintained manuscript workflow is in `../final/`.
