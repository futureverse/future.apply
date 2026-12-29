#' @importFrom utils globalVariables
globalVariables(c(".", ".."))

## Contrary to other functions imported from 'future', these are imported
## when the package is installed, because bquote_compile() is used to
## compile templates at that time. bquote_apply() must be of the same
## version as the bquote_compile() that compiled the templates.
bquote_compile <- import_future("bquote_compile")
bquote_apply <- import_future("bquote_apply")

