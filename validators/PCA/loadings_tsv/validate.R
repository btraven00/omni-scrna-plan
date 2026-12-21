#!/usr/bin/env Rscript
# loadings_tsv: a header row "gene_id, PC1..PCn", then one row per gene with a
# unique id and n finite numbers. Base R only.

args <- commandArgs(trailingOnly = TRUE)

validate_file <- function(path) {
  ok <- TRUE

  tryCatch({
    df <- read.table(path, header = TRUE, sep = "\t", check.names = FALSE,
                     quote = "", comment.char = "",
                     colClasses = c("character"), stringsAsFactors = FALSE)
    n <- ncol(df) - 1

    if (colnames(df)[1] != "gene_id") {
      stop(sprintf("first column is %s, expected gene_id", colnames(df)[1]))
    }
    if (n < 1 || !identical(colnames(df)[-1], paste0("PC", seq_len(n)))) {
      stop(sprintf("columns after gene_id must be PC1..PCn; got %s",
                   paste(head(colnames(df)[-1], 3), collapse = ", ")))
    }
    if (nrow(df) == 0) stop("empty file")
    if (ncol(df) < 10) stop("too few columns")
    if (anyDuplicated(df[[1]])) stop("duplicate gene_id values")
    # every row, not just the first; as.numeric gives NA (with a warning) for text
    pcs <- suppressWarnings(vapply(df[-1], as.numeric, numeric(nrow(df))))
    if (!all(is.finite(pcs))) stop("PC columns contain non-numeric, NA or infinite values")

  }, error = function(e) {
    message(sprintf("FAIL\t%s\t%s", path, e$message))
    ok <<- FALSE
  })

  if (ok) {
    message(sprintf("OK\t%s", path))
  }
  ok
}

ok <- vapply(args, validate_file, logical(1))
if (!all(ok)) quit(status = 1)
