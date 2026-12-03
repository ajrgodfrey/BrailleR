# Rename objects in R code using R's own parser, so that only real uses of a
# name change: text inside strings is never touched. Run from the package
# root:
#   Rscript tools/RenameSymbols.R renames.csv [files...]   (default: R/*.R)
# renames.csv has columns old,new and optionally scope:
#   scope = "symbol" (default) renames names but not list fields (x$name);
#   scope = "field" renames only list fields (x$name);
#   scope = "both" renames both.
# Names starting with "." are also renamed inside comments, so references to
# internal helpers in comments stay correct.
Args <- commandArgs(trailingOnly = TRUE)
Map <- read.csv(Args[1], stringsAsFactors = FALSE)
if (is.null(Map$scope)) {
  Map$scope <- "symbol"
}
Map$scope[is.na(Map$scope) | Map$scope == ""] <- "symbol"
Files <- if (length(Args) > 1) {
  Args[-1]
} else {
  list.files("R", "\\.[Rr]$", full.names = TRUE)
}
Kinds <- c("SYMBOL", "SYMBOL_FUNCTION_CALL", "SYMBOL_FORMALS", "SYMBOL_SUB")

# Refuse to rename onto a name that is already used.
Used <- unique(unlist(lapply(Files, function(File) {
  Data <- getParseData(parse(File, keep.source = TRUE, encoding = "UTF-8"))
  Data$text[Data$token %in% Kinds]
})))
Clash <- intersect(Map$new, Used)
if (length(Clash)) {
  stop(
    "New names already in use: ",
    paste(Clash, collapse = ", "),
    call. = FALSE
  )
}

Escape <- function(x) gsub("([.\\\\|()\\[{^$*+?])", "\\\\\\1", x)
Total <- 0L
for (File in Files) {
  Lines <- readLines(File, warn = FALSE, encoding = "UTF-8")
  Data <- getParseData(parse(File, keep.source = TRUE, encoding = "UTF-8"))
  Data <- Data[Data$terminal, ]
  Data <- Data[order(Data$line1, Data$col1), ]
  Data$prev <- c("", Data$token[-nrow(Data)])
  Data$field <- Data$prev %in% c("'$'", "'@'")
  Edits <- list()
  for (k in seq_len(nrow(Map))) {
    Old <- Map$old[k]
    Scope <- Map$scope[k]
    Hit <- Data$token %in%
      Kinds &
      Data$text == Old &
      switch(Scope, symbol = !Data$field, field = Data$field, both = TRUE)
    for (i in which(Hit)) {
      Edits[[length(Edits) + 1]] <- data.frame(
        line = Data$line1[i],
        col = Data$col1[i],
        old = Old,
        new = Map$new[k]
      )
    }
    if (startsWith(Old, ".")) {
      Pattern <- paste0("(?<![A-Za-z0-9_.])", Escape(Old), "(?![A-Za-z0-9_])")
      for (i in which(Data$token == "COMMENT")) {
        Text <- Data$text[i]
        Starts <- gregexpr(Pattern, Text, perl = TRUE)[[1]]
        if (Starts[1] > 0) {
          for (s in Starts) {
            Edits[[length(Edits) + 1]] <- data.frame(
              line = Data$line1[i],
              col = Data$col1[i] + s - 1,
              old = Old,
              new = Map$new[k]
            )
          }
        }
      }
    }
  }
  if (!length(Edits)) {
    next
  }
  Edits <- do.call(rbind, Edits)
  Edits <- Edits[order(Edits$line, -Edits$col), ]
  for (e in seq_len(nrow(Edits))) {
    L <- Edits$line[e]
    C <- Edits$col[e]
    Width <- nchar(Edits$old[e])
    if (substr(Lines[L], C, C + Width - 1) != Edits$old[e]) {
      stop(
        File,
        ":",
        L,
        ": expected ",
        Edits$old[e],
        " at column ",
        C,
        call. = FALSE
      )
    }
    Lines[L] <- paste0(
      substr(Lines[L], 1, C - 1),
      Edits$new[e],
      substr(Lines[L], C + Width, nchar(Lines[L]))
    )
  }
  writeLines(Lines, File)
  Total <- Total + nrow(Edits)
  message(File, ": ", nrow(Edits))
}
message("Made ", Total, " replacements.")
