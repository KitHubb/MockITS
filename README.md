# MockITS

Fungal mock-community 및 stool method-comparison 분석 자료입니다. 원본 Nextflow 결과와 논문용 R Markdown, 표/그림 산출물을 함께 보존합니다.

## 원격에서 PERMANOVA 다시 실행하기

[GitHub Codespaces에서 열기](https://codespaces.new/KitHubb/MockITS)로 원격 R 환경을 만들 수 있습니다. 저장소의 `.devcontainer/devcontainer.json`이 R 4.x와 `vegan` 패키지를 자동 설치합니다. Codespace 터미널에서 다음을 실행합니다.

```bash
Rscript Rproj/run_permanova.R
```

분석 결과는 `analysis-results/permanova/`에 생성됩니다.

- `permanova_R2.tsv`: marginal PERMANOVA 결과와 BH 보정 q-value
- `permdisp.tsv`: 각 변수의 multivariate dispersion 검정 결과
- `model_details.txt`: 실제 입력, 표본 수, 모형과 순열 설정
- `sessionInfo.txt`: R 및 패키지 버전

필요하면 아래처럼 실행 옵션을 바꿀 수 있습니다.

옵션 예시:

```bash
Rscript Rproj/run_permanova.R \
  --input=Rproj/Output/fig2/tables/benchmark_long_species.tsv \
  --output-dir=analysis-results/permanova \
  --variables=DNA_kit,Paired,Trimm,matrix_type \
  --strata=replicate \
  --permutations=9999 \
  --seed=123
```

필수 R 패키지는 `vegan` 하나입니다.

```r
install.packages("vegan", repos = "https://cloud.r-project.org")
```

## 분석 설계 메모

기존 `Rproj/01_fig2_CompareMock_260727.Rmd`에는 `strata = sample_id`가 사용되어 있습니다. `DNA_kit`은 각 `sample_id` 안에서 고정되어 있으므로 그 제한 순열로는 kit 효과를 직접 검정하기 어렵습니다. 재실행 스크립트는 기본적으로 `replicate`를 블록으로 사용하며, 최종 논문 분석 전에는 실험의 aliquot/반복 구조에 맞는 제한 순열 설계를 다시 확인해야 합니다.

PERMANOVA는 군집 중심의 차이와 그룹별 dispersion 차이를 구분하지 못할 수 있으므로, 스크립트가 같은 Bray-Curtis 거리에서 PERMDISP도 함께 기록합니다.

## 주요 파일

- `Rproj/Rproj.Rproj`: RStudio project
- `Rproj/run_permanova.R`: 독립 실행형 PERMANOVA/PERMDISP 분석
- `Rproj/01_fig2_CompareMock_260727.Rmd`: mock benchmark 및 기존 PERMANOVA 코드
- `Rproj/Supple_stool_method_comparison_260728.Rmd`: stool method comparison
- `Input/`: sample sheet, metadata, qPCR 및 reference 입력
- `Nextflow/` 및 `nextflow/`: pipeline 설정과 실행 manifest
- `Rproj/Output/`: 논문용 중간표 및 그림

원시 FASTQ와 QIIME2 binary artifact는 저장소 크기와 데이터 관리 때문에 Git에서 제외됩니다.
