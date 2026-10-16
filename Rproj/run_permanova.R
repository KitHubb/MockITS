#!/usr/bin/env Rscript

# Standalone, reproducible PERMANOVA/PERMDISP runner for the mock benchmark.

parse_args <- function(args) {
  defaults <- list(
    input = NULL,
    `output-dir` = NULL,
    variables = "DNA_kit,Paired,Trimm,matrix_type",
    strata = "replicate",
    permutations = "9999",
    seed = "123"
  )

  for (arg in args) {
    if (!startsWith(arg, "--") || !grepl("=", arg, fixed = TRUE)) {
      stop("Arguments must use --name=value syntax. Invalid argument: ", arg)
    }
    parts <- strsplit(sub("^--", "", arg), "=", fixed = TRUE)[[1]]
    key <- parts[[1]]
    value <- paste(parts[-1], collapse = "=")
    if (!key %in% names(defaults)) stop("Unknown argument: --", key)
    defaults[[key]] <- value
  }
  defaults
}

script_path <- function() {
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) == 0L) return(normalizePath(getwd(), mustWork = TRUE))
  normalizePath(sub("^--file=", "", file_arg[[1]]), mustWork = TRUE)
}

args <- parse_args(commandArgs(trailingOnly = TRUE))

# Prefer getwd() when launched from the repository root. On some Windows/R
# locale combinations, the --file path can be mangled when parent folders
# contain Korean characters even though getwd() remains usable.
if (file.exists(file.path(getwd(), "Rproj", "run_permanova.R"))) {
  project_dir <- normalizePath(getwd(), mustWork = TRUE)
} else {
  script_dir <- dirname(script_path())
  project_dir <- normalizePath(file.path(script_dir, ".."), mustWork = TRUE)
}

if (is.null(args$input)) {
  args$input <- file.path(project_dir, "Rproj", "Output", "fig2", "tables", "benchmark_long_species.tsv")
}
if (is.null(args$`output-dir`)) {
  args$`output-dir` <- file.path(project_dir, "analysis-results", "permanova")
}

input_path <- normalizePath(args$input, mustWork = TRUE)
output_dir <- args$`output-dir`
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

permutations <- suppressWarnings(as.integer(args$permutations))
seed <- suppressWarnings(as.integer(args$seed))
if (is.na(permutations) || permutations < 1L) stop("--permutations must be a positive integer")
if (is.na(seed)) stop("--seed must be an integer")

if (!requireNamespace("vegan", quietly = TRUE)) {
  stop("Package 'vegan' is required. Run install.packages('vegan').")
}

dat <- utils::read.delim(
  input_path,
  check.names = FALSE,
  stringsAsFactors = FALSE,
  na.strings = c("", "NA")
)

requested_vars <- trimws(strsplit(args$variables, ",", fixed = TRUE)[[1]])
requested_vars <- requested_vars[nzchar(requested_vars)]
strata_name <- trimws(args$strata)
use_strata <- nzchar(strata_name) && tolower(strata_name) != "none"

required <- unique(c(
  "run_id", "sample_id", "taxonomy_method", "taxon", "relative_abundance",
  requested_vars,
  if (use_strata) strata_name
))
missing_columns <- setdiff(required, names(dat))
if (length(missing_columns) > 0L) {
  stop("Input is missing required columns: ", paste(missing_columns, collapse = ", "))
}

dat$sample_method_id <- paste(dat$run_id, dat$sample_id, dat$taxonomy_method, sep = "__")
dat$relative_abundance <- suppressWarnings(as.numeric(dat$relative_abundance))
if (anyNA(dat$relative_abundance)) stop("relative_abundance contains missing or non-numeric values")

# Sum duplicate taxon rows, then construct samples x taxa without tidyverse dependencies.
community_long <- stats::aggregate(
  relative_abundance ~ sample_method_id + taxon,
  data = dat,
  FUN = sum,
  na.rm = TRUE
)
community_mat <- stats::xtabs(
  relative_abundance ~ sample_method_id + taxon,
  data = community_long,
  drop.unused.levels = TRUE
)
community_mat <- as.matrix(community_mat)

meta_columns <- unique(c("sample_method_id", requested_vars, if (use_strata) strata_name))
meta_raw <- dat[, meta_columns, drop = FALSE]

# A sample_method_id must map to exactly one value for every metadata field.
inconsistent <- vapply(
  setdiff(meta_columns, "sample_method_id"),
  function(column) {
    counts <- tapply(meta_raw[[column]], meta_raw$sample_method_id, function(x) length(unique(x[!is.na(x)])))
    any(counts > 1L)
  },
  logical(1)
)
if (any(inconsistent)) {
  stop("Metadata values are inconsistent within sample_method_id for: ", paste(names(inconsistent)[inconsistent], collapse = ", "))
}

meta <- meta_raw[!duplicated(meta_raw$sample_method_id), , drop = FALSE]
rownames(meta) <- meta$sample_method_id
meta <- meta[rownames(community_mat), , drop = FALSE]

nonzero <- rowSums(community_mat, na.rm = TRUE) > 0
if (any(!nonzero)) {
  warning("Dropping ", sum(!nonzero), " all-zero community rows")
  community_mat <- community_mat[nonzero, , drop = FALSE]
  meta <- meta[rownames(community_mat), , drop = FALSE]
}

complete_columns <- unique(c(requested_vars, if (use_strata) strata_name))
complete_rows <- stats::complete.cases(meta[, complete_columns, drop = FALSE])
if (any(!complete_rows)) {
  warning("Dropping ", sum(!complete_rows), " rows with missing model metadata")
  community_mat <- community_mat[complete_rows, , drop = FALSE]
  meta <- meta[rownames(community_mat), , drop = FALSE]
}

model_vars <- requested_vars[vapply(requested_vars, function(x) length(unique(meta[[x]])) > 1L, logical(1))]
dropped_vars <- setdiff(requested_vars, model_vars)
if (length(model_vars) == 0L) stop("No requested model variable has more than one observed level")
if (nrow(community_mat) < 3L) stop("At least three non-empty samples are required")

distance_object <- vegan::vegdist(community_mat, method = "bray")
model_formula <- stats::as.formula(paste("distance_object ~", paste(model_vars, collapse = " + ")))
strata_vector <- if (use_strata) as.factor(meta[[strata_name]]) else NULL

set.seed(seed)
permanova <- vegan::adonis2(
  formula = model_formula,
  data = meta,
  permutations = permutations,
  by = "margin",
  strata = strata_vector
)

permanova_out <- data.frame(
  Variable = rownames(permanova),
  permanova,
  row.names = NULL,
  check.names = FALSE
)
permanova_out <- permanova_out[!permanova_out$Variable %in% c("Residual", "Total"), , drop = FALSE]
names(permanova_out)[names(permanova_out) == "Pr(>F)"] <- "p_value"
permanova_out$q_value <- stats::p.adjust(permanova_out$p_value, method = "BH")

# PERMDISP checks whether apparent location effects may also reflect dispersion.
dispersion_rows <- lapply(model_vars, function(variable) {
  group <- as.factor(meta[[variable]])
  fit <- vegan::betadisper(distance_object, group = group)
  set.seed(seed)
  test <- vegan::permutest(fit, permutations = permutations, strata = strata_vector)
  tab <- as.data.frame(test$tab)
  data.frame(
    Variable = variable,
    Df = tab$Df[[1]],
    F = tab$F[[1]],
    p_value = tab$`Pr(>F)`[[1]],
    stringsAsFactors = FALSE
  )
})
dispersion_out <- do.call(rbind, dispersion_rows)
dispersion_out$q_value <- stats::p.adjust(dispersion_out$p_value, method = "BH")

utils::write.table(
  permanova_out,
  file.path(output_dir, "permanova_R2.tsv"),
  sep = "\t", quote = FALSE, row.names = FALSE, na = "NA"
)
utils::write.table(
  dispersion_out,
  file.path(output_dir, "permdisp.tsv"),
  sep = "\t", quote = FALSE, row.names = FALSE, na = "NA"
)

details <- c(
  paste0("input: ", input_path),
  paste0("samples_used: ", nrow(community_mat)),
  paste0("taxa_used: ", ncol(community_mat)),
  paste0("formula: ", deparse(model_formula)),
  paste0("requested_variables: ", paste(requested_vars, collapse = ",")),
  paste0("dropped_single_level_variables: ", if (length(dropped_vars)) paste(dropped_vars, collapse = ",") else "none"),
  paste0("strata: ", if (use_strata) strata_name else "none"),
  paste0("permutations: ", permutations),
  paste0("seed: ", seed),
  "distance: Bray-Curtis",
  "adonis2_by: margin"
)
writeLines(details, file.path(output_dir, "model_details.txt"))
utils::capture.output(sessionInfo(), file = file.path(output_dir, "sessionInfo.txt"))

cat("PERMANOVA completed. Results written to:", output_dir, "\n")
print(permanova_out)
