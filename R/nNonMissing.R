
#' @export
nNonMissing = function(x){
    length(na.omit(x)) # because length() alone would include NAs
}
