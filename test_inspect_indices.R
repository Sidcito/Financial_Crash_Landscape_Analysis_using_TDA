# Run from the repository root with Rscript --vanilla test_inspect_indices.R
source("inspect_indices.R")
test_inputs <- function() {
  folder <- tempfile()
  dir.create(folder)
  on.exit(unlink(folder, recursive = TRUE))
  files <- c("SP500.csv", "DowJones.csv", "Nasdaq.csv", "Russell2000.csv")
  x <- data.frame(Date = c("2008-09-12", "2008-09-15", "2008-09-16"),
                  Adj.Close = c(100, 90, 95))
  save_input <- function(df, file = files[1]) {
    write.csv(df, file.path(folder, file), row.names = FALSE)
  }
  expect_error <- function(pattern) {
    err <- tryCatch(inspect_indices(folder), error = identity)
    stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err), fixed = TRUE))
  }
  expect_error("Russell2000.csv")
  for (file in files) save_input(x, file)
  y <- x[3:1, ]
  names(y)[2] <- "Adj Close"
  save_input(y)
  inputs <- inspect_indices(folder)
  stopifnot(identical(names(inputs), c("SP", "DJIA", "NASDAQ", "Russell")))
  reversed <- lapply(inputs, function(df) df[nrow(df):1, ])
  merged <- Reduce(function(a,b) merge(a,b,by="Date",all=TRUE),
                   Map(function(df,id) setNames(df,c("Date",id)), reversed, names(inputs)))
  stopifnot(identical(merged$Date, reversed$Russell$Date),
            identical(merged$Date, x$Date), all(merged[2,-1] == 90))
  save_input(x[-2, ])
  expect_error("2008-09-15")
  save_input(rbind(x, x[1, ]))
  expect_error("duplicate date")
  save_input(transform(x, Date = "2008-02-30"))
  expect_error("invalid YYYY-MM-DD")
  save_input(x["Date"])
  expect_error("Adj Close")
  for (value in list(NA, 0, -1, Inf, "bad")) {
    save_input(transform(x, Adj.Close = value))
    expect_error("invalid adjusted close")
  }
}
test_inputs()
