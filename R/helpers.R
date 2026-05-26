# Extract 5-digit CBSA code from ACS geography strings
extract_cbsa <- function(x) {
  stringr::str_extract(x, "\\d{5}$")
}

format_mediation <- function(med) {
  stopifnot(all(c("d.avg", "z.avg", "tau.coef", "n.avg") %in% names(med)))
  data.frame(
    term = c("ACME (indirect)", "ADE (direct)", "Total effect", "Prop. mediated"),
    estimate = c(med$d.avg, med$z.avg, med$tau.coef, med$n.avg),
    conf.low = c(med$d.avg.ci[1], med$z.avg.ci[1], med$tau.ci[1], med$n.avg.ci[1]),
    conf.high = c(med$d.avg.ci[2], med$z.avg.ci[2], med$tau.ci[2], med$n.avg.ci[2]),
    p.value = c(med$d.avg.p, med$z.avg.p, med$tau.p, med$n.avg.p)
  )
}
