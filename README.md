# MockITS

Fungal mock-community 및 stool method-comparison 분석 자료입니다. 원본 Nextflow 결과와 논문용 R Markdown, 표/그림 산출물을 함께 보존합니다.

## 논문 분석 진입점

현재 논문 분석에는 아래 세 파일을 사용합니다. RStudio에서 `Rproj/Rproj.Rproj`를 열고 실행 환경에 맞게 원자료 경로와 패키지를 확인합니다.

- `Rproj/Fig2_benchmark_Q30_261018_permanova.Rmd`: Figure 2 mock benchmark, Genus/Species S1, Custom DB 성능 및 PERMANOVA
- `Rproj/01_fig3_NGS_qPCR_Comparison_v4_primary_ITSxSE_anova_fixed.rmd`: Figure 3 qPCR–ITS2 비교
- `Rproj/Fig4_Stool_method_comparison_261018.Rmd`: Figure 4 stool, UNITE-only alpha diversity/PCoA 및 Bray–Curtis/Jaccard PERMANOVA

구버전 및 시험용 R 스크립트는 정리하였습니다. `Script/`와 `nextflow/`의 원자료 전처리 및 Custom DB 생성 코드는 재현에 필요하므로 보존합니다. 입력 및 결과 데이터는 이번 정리에서 삭제하지 않았으며, 출력 폴더에는 이전 결과도 남아 있습니다.

### Output 정리 범위

분석 입력의 바이트 동일성을 확인하여 중복 캐시 8개를 추가로 통합하였습니다. 공통 feature counts와 sample depth 및 expected composition은 `Rproj/Output/fig4_pilot_all4_corrected4/tables/`에, 기존 fig2와 동일한 Custom DB taxonomy는 `Rproj/Output/fig3_ngs_qpcr_comparison/tables/figure3_taxonomy_all_customdb.tsv`에 보존합니다. Figure 3 및 보충자료 참조용 구버전 Rmd의 입력 경로를 해당 원본으로 연결했습니다. ASV 보충자료의 `mock_feature_table_asv_long_all_runs.tsv` 사본도 공통 feature counts로 통합했습니다. 전처리 실행별 QC/버전 이력 및 현재 스크립트가 별도 경로에 내보내는 PERMANOVA 결과는 보존합니다.

`nextflow/`의 Q20 YAML 8개도 정리하였습니다. 기존 `figure4_run_manifest.tsv`와 `run_figure4_all.sh`는 Q20 설정을 가리키는 과거 실행 자료이므로 현재 그대로 실행하면 안 됩니다. 보존한 Q30 YAML 4개 역시 내부 `run_label`은 Q20 명칭이고 primer가 최신 원고와 다르므로 최종 실행 provenance로 확정하지 않았습니다. 최종 전처리 재실행 전 실제 사용한 설정을 확인해야 합니다.

최종 분석에서 참조하지 않는 Q20 결과 4세트, 이전 Q30 결과 3세트, `Rproj/Output/fig4_pilot_all4_corrected/` 및 구버전 그림을 정리하였습니다. 최종 Q30 `top1_rescue` 4세트, `fig4_pilot_all4_corrected4` 입력 캐시, 최종 PERMANOVA 결과, qPCR 입력 및 Supplementary 관련 결과는 보존합니다. 현재 stool Rmd가 진단용으로 읽는 `rf_importance_combined.tsv`도 보존합니다. 출력 폴더가 파일명만으로 모두 최종 결과를 의미하는 것은 아닙니다.

### Supplementary 자료 생성 코드 보존

위 세 최종 Rmd의 Supplementary 집계 및 내보내기 청크도 보존합니다. 추가로 `Rproj/01_fig2_CompareMock_260727.Rmd`는 기존 `# Supple` 절의 genus bias 집계(`expectedpercent_ngs_bias.tsv`)를 보존하기 위해 복원하였습니다. 이 파일은 보충자료 코드 참조용이며, 포함된 구버전 RF/PERMANOVA와 기존 taxonomy 집계는 최종 논문 결과로 사용하지 않습니다. 수정된 S1 생성에는 반드시 최종 Figure 2 PERMANOVA Rmd를 사용합니다.

Stool은 kit당 독립 DNA extract가 1개이므로 kit R²는 기술적 효과 크기로 해석합니다. Mock kit 검정은 추출 단위와 replicate block을, workflow 검정은 extract 내 제한 순열을 반영합니다. Open-reference mock Bray–Curtis 모형의 음의 잔차 문제는 별도 점검이 필요하며, 파일 정리가 분석 재검증을 의미하지는 않습니다.

아래는 구버전 실행 방식의 기록입니다. 현재 논문 결과 재현에는 사용하지 마세요. `run_permanova.R`는 정리 대상에 포함되어 현재 저장소에는 없습니다. `.devcontainer/`도 전체 Rmd 의존성 설치를 보장하지 않습니다.

<details>
<summary>이전 실행 안내 및 설계 기록 (사용 중단)</summary>

## 원격에서 PERMANOVA 다시 실행하기 (이전 방식)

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

</details>
