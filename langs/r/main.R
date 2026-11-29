line <- readLines("stdin", n = 1)
i <- regexpr(" ", line, fixed = TRUE)[1]
op <- if (i < 0) line else substr(line, 1, i - 1)
arg <- if (i < 0) "" else substr(line, i + 1, nchar(line))
revstr <- function(s) paste(rev(strsplit(s, "")[[1]]), collapse = "")
rot13 <- function(s) {
  a <- charToRaw(s)
  a[a >= 65 & a <= 90] <- (a[a >= 65 & a <= 90] - 65 + 13) %% 26 + 65
  a[a >= 97 & a <= 122] <- (a[a >= 97 & a <= 122] - 97 + 13) %% 26 + 97
  rawToChar(a)
}
prime <- function(n) {
  if (n < 2) return(FALSE)
  if (n < 4) return(TRUE)
  if (n %% 2 == 0) return(FALSE)
  i <- 3
  while (i * i <= n) { if (n %% i == 0) return(FALSE); i <- i + 2 }
  TRUE
}
r <- switch(op,
  echo = arg,
  upper = toupper(arg),
  lower = tolower(arg),
  reverse = revstr(arg),
  palindrome = if (arg == revstr(arg)) "true" else "false",
  rot13 = rot13(arg),
  words = as.character(length(strsplit(trimws(arg), "\\s+")[[1]])),
  fib = { n <- as.integer(arg); a <- 0; b <- 1; if (n > 0) for (k in seq_len(n)) { t <- a; a <- b; b <- t + b }; as.character(a) },
  prime = if (prime(as.integer(arg))) "true" else "false",
  fact = { n <- as.integer(arg); as.character(if (n < 2) 1 else prod(2:n)) },
  sum = as.character(sum(as.integer(strsplit(arg, ",")[[1]]))),
  sort = paste(sort(as.integer(strsplit(arg, ",")[[1]])), collapse = ","),
  "ERROR: unknown op")
cat(r, "\n", sep = "")
