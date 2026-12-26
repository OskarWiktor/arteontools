check_positive <- function(value, name) {
  if (!is.numeric(value) || any(!is.finite(value) | value <= 0)) {
    stop("`", name, "` must be a finite number above 0.", call. = FALSE)
  }
  value
}

inches_per_unit <- function(unit) {
  unit <- match.arg(unit, c("mm", "cm", "in", "pt"))
  switch(unit, mm = 1 / 25.4, cm = 1 / 2.54, `in` = 1, pt = 1 / 72)
}

length_to_px <- function(length, unit = c("mm", "cm", "in", "pt"), dpi = 300) {
  floor(check_positive(length, "length") * inches_per_unit(unit[1]) * check_positive(dpi, "dpi") + 0.5)
}

px_to_length <- function(px, unit = c("mm", "cm", "in", "pt"), dpi = 300) {
  check_positive(px, "px") / check_positive(dpi, "dpi") / inches_per_unit(unit[1])
}

px_to_rem <- function(px, base = 16) check_positive(px, "px") / check_positive(base, "base")

rem_to_px <- function(rem, base = 16) check_positive(rem, "rem") * check_positive(base, "base")
