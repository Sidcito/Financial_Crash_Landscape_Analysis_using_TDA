# Base R adaptation of Data Inspector for the notebook's four input series.
inspect_indices <- function(folder = ".") {
  files <- c(SP = "SP500.csv", DJIA = "DowJones.csv",
             NASDAQ = "Nasdaq.csv", Russell = "Russell2000.csv")
  missing <- files[!file.exists(file.path(folder, files))]
  if (length(missing)) stop("Missing files: ", paste(missing, collapse = ", "))

  series <- lapply(files, function(file) {
    x <- read.csv(file.path(folder, file), colClasses = "character",
                  row.names = NULL, check.names = FALSE, fileEncoding = "UTF-8-BOM")
    # Accept the original header and the name produced by read.csv.
    headers <- make.names(names(x))
    if (sum(headers == "Date") != 1L || sum(headers == "Adj.Close") != 1L)
      stop(file, ": expected one Date and one Adj Close (or Adj.Close) column")
    if (nrow(x) < 2L) stop(file, ": need at least two observations")
    dates <- trimws(x[[which(headers == "Date")]])
    parsed <- as.Date(dates, format = "%Y-%m-%d")
    bad <- which(is.na(parsed) | format(parsed, "%Y-%m-%d") != dates)
    if (length(bad)) stop(file, ": invalid YYYY-MM-DD at data row ", bad[1])
    dup <- anyDuplicated(dates)
    if (dup) stop(file, ": duplicate date ", dates[dup])
    prices <- suppressWarnings(as.numeric(x[[which(headers == "Adj.Close")]]))
    bad <- which(!is.finite(prices) | prices <= 0)
    if (length(bad)) stop(file, ": invalid adjusted close on ", dates[bad[1]])

    # The next notebook cell reverses each frame before using Russell's row indices.
    result <- data.frame(Date = dates, Adj.Close = prices, stringsAsFactors = FALSE)
    result[order(parsed, decreasing = TRUE), , drop = FALSE]
  })

  days <- sort(unique(unlist(lapply(series, function(x) x$Date), use.names = FALSE)))
  gaps <- unlist(lapply(names(files), function(id) {
    absent <- setdiff(days, series[[id]]$Date)
    if (length(absent))
      sprintf("%s: missing %d dates (first: %s)", files[[id]], length(absent), absent[1])
  }))
  if (length(gaps)) stop(paste(gaps, collapse = "\n"))
  message(length(days), " aligned dates: ", days[1], " to ", tail(days, 1))
  series
}
