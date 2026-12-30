loadNamespace("future.apply")
stop_if_not <- future.apply:::stop_if_not

message("*** utils ...")

message("*** hpaste() ...")

# Some vectors
x <- 1:6
y <- 10:1
z <- LETTERS[x]

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
# Abbreviation of output vector
# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
printf("x = %s.\n", hpaste(x))
## x = 1, 2, 3, ..., 6.

printf("x = %s.\n", hpaste(x, maxHead = 2))
## x = 1, 2, ..., 6.

printf("x = %s.\n", hpaste(x, maxHead = 3)) # Default
## x = 1, 2, 3, ..., 6.

# It will never output 1, 2, 3, 4, ..., 6
printf("x = %s.\n", hpaste(x, maxHead = 4))
## x = 1, 2, 3, 4, 5 and 6.

# Showing the tail
printf("x = %s.\n", hpaste(x, maxHead = 1, maxTail = 2))
## x = 1, ..., 5, 6.

# Turning off abbreviation
printf("y = %s.\n", hpaste(y, maxHead = Inf))
## y = 10, 9, 8, 7, 6, 5, 4, 3, 2, 1

## ...or simply
printf("y = %s.\n", paste(y, collapse = ", "))
## y = 10, 9, 8, 7, 6, 5, 4, 3, 2, 1

# Change last separator
printf("x = %s.\n", hpaste(x, lastCollapse = " and "))
## x = 1, 2, 3, 4, 5 and 6.

# No collapse
stopifnot(all(hpaste(x, collapse = NULL) == x))

# Empty input
stopifnot(identical(hpaste(character(0)), character(0)))

message("*** hpaste() ...")


# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
# import_from()
# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
message("*** import_from() ...")

obj <- import_from("non-existing-fcn", default = NA, package = "future")
stopifnot(identical(obj, NA))

res <- tryCatch({
  obj <- import_from("non-existing-fcn", package = "future")
}, error = identity)
print(res)
stopifnot(inherits(res, "simpleError"))

message("*** import_from() ... DONE")


message("*** Functions imported when package is loaded ...")

ns <- getNamespace("future.apply")
future_ns <- getNamespace("future")

## Imported as-is
names <- c(
  "make_rng_seeds", "next_random_seed", "set_random_seed",
  "objectSize", "asIEC", "sQuoteLabel", "stopf", "isFALSE", "isNA",
  "stop_if_not", "hpaste", "trim", "commaq"
)
for (name in names) {
  message("- ", name, "()")
  stopifnot(
    is.function(ns[[name]]),
    identical(ns[[name]], future_ns[[name]])
  )
}

## Imported as-is, if they exist, otherwise built-in fallbacks are used,
## e.g. future (<= 1.83.0) does not have get_namespace_version()
names <- c("get_namespace_version", "stealth_sample.int")
for (name in names) {
  message("- ", name, "()")
  stopifnot(is.function(ns[[name]]))
  if (exists(name, mode = "function", envir = future_ns, inherits = FALSE)) {
    stopifnot(identical(ns[[name]], future_ns[[name]]))
  }
}

fcn <- ns[["get_namespace_version"]]
stopifnot(fcn("future.apply") == packageVersion("future.apply"))
res <- tryCatch(fcn("no_such_package"), error = identity)
stopifnot(inherits(res, "error"))

## Does not affect the RNG state
fcn <- ns[["stealth_sample.int"]]
set.seed(42)
oseed <- .GlobalEnv[[".Random.seed"]]
res <- fcn(10L, size = 3L)
stopifnot(length(res) == 3L, all(res %in% 1:10))
stopifnot(identical(.GlobalEnv[[".Random.seed"]], oseed))

## Imported with a different default for argument 'debug'
names <- c(
  "mdebug", "mdebugf", "mdebug_push", "mdebugf_push", "mdebug_pop",
  "mprint", "mstr"
)
for (name in names) {
  message("- ", name, "()")
  stopifnot(
    is.function(ns[[name]]),
    identical(body(ns[[name]]), body(future_ns[[name]])),
    isTRUE(formals(ns[[name]])[["debug"]])
  )
}

## Shared environment
stopifnot(
  is.environment(ns[[".debug"]]),
  identical(ns[[".debug"]], future_ns[[".debug"]])
)

message("*** Functions imported when package is loaded ... DONE")


message("*** stop_if_not() ...")

stop_if_not(TRUE)
stop_if_not(TRUE, TRUE)
res <- tryCatch({
  stop_if_not(FALSE)
}, error = identity)
stopifnot(inherits(res, "simpleError"))
res <- tryCatch({
  stop_if_not(list(TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE))
}, error = identity)
stopifnot(inherits(res, "simpleError"))

message("*** stop_if_not() ... DONE")


message("*** assert_values2() ...")

assert_values2 <- future.apply:::assert_values2
assert_values2(nX = 2L, values2 = as.list(1:2))
res <- tryCatch({
  assert_values2(nX = 1L, values = as.list(1:2), values2 = as.list(1:2), fcn = "tests", debug = TRUE)
}, error = identity)
stopifnot(inherits(res, "FutureError"))

message("*** assert_values2() ... DONE")


message("*** utils ... DONE")


