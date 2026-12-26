# Relative luminance from the definition in WCAG 2.
luminance <- function(color) {
  color <- as.character(color)
  if (anyNA(color)) stop("A color is missing (NA).", call. = FALSE)
  channels <- tryCatch(
    col2rgb(color, alpha = TRUE),
    error = function(e) stop("Not a color: ", conditionMessage(e), call. = FALSE)
  )
  if (any(channels["alpha", ] < 255)) {
    stop("The contrast of a transparent color depends on what lies under it. Use opaque colors.", call. = FALSE)
  }
  value <- channels[c("red", "green", "blue"), , drop = FALSE] / 255
  linear <- ifelse(value <= 0.04045, value / 12.92, ((value + 0.055) / 1.055)^2.4)
  as.vector(c(0.2126, 0.7152, 0.0722) %*% linear)
}

contrast_ratio <- function(text, background = "white") {
  first <- luminance(text) + 0.05
  second <- luminance(background) + 0.05
  pmax(first, second) / pmin(first, second)
}

wcag_level <- function(ratio, large = FALSE) {
  if (!is.numeric(ratio) || anyNA(ratio) || any(ratio < 1 | ratio > 21 + 1e-9)) {
    stop("The ratio must be a number from 1 to 21.", call. = FALSE)
  }
  aa <- ifelse(large, 3, 4.5)
  aaa <- ifelse(large, 4.5, 7)
  factor(ifelse(ratio >= aaa, "AAA", ifelse(ratio >= aa, "AA", "fail")), levels = c("fail", "AA", "AAA"), ordered = TRUE)
}
