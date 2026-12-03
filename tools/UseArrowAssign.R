# Replace `=` assignment with `<-` in R files. It uses R's own parser, so named
# arguments such as f(x = 1) and comparisons with `==` are never touched.
# Run from the package root:
#   Rscript tools/UseArrowAssign.R            # every file in R/
#   Rscript tools/UseArrowAssign.R R/Foo.R    # named files only
Args <- commandArgs(trailingOnly = TRUE)
Files <- if (length(Args)) {
  Args
} else {
  list.files("R", "\\.[Rr]$", full.names = TRUE)
}
Total <- 0L
for (File in Files) {
  Lines <- readLines(File, warn = FALSE, encoding = "UTF-8")
  Data <- getParseData(parse(File, keep.source = TRUE, encoding = "UTF-8"))
  Eq <- Data[Data$token == "EQ_ASSIGN", c("line1", "col1")]
  if (!nrow(Eq)) {
    next
  }
  # Work right to left within each line so earlier columns stay valid.
  Eq <- Eq[order(Eq$line1, -Eq$col1), ]
  for (k in seq_len(nrow(Eq))) {
    L <- Eq$line1[k]
    C <- Eq$col1[k]
    if (substr(Lines[L], C, C) != "=") {
      stop(File, ":", L, ": expected `=` at column ", C, call. = FALSE)
    }
    Lines[L] <- paste0(
      substr(Lines[L], 1, C - 1),
      "<-",
      substr(Lines[L], C + 1, nchar(Lines[L]))
    )
  }
  writeLines(Lines, File)
  Total <- Total + nrow(Eq)
  message(File, ": ", nrow(Eq))
}
message("Replaced ", Total, " `=` assignments.")
