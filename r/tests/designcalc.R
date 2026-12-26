library(designcalc)

fails <- function(code, message) {
  error <- tryCatch({ code; NULL }, error = conditionMessage)
  stopifnot(!is.null(error), grepl(message, error, fixed = TRUE))
}

# contrast
stopifnot(all.equal(contrast_ratio("black", "white"), 21), contrast_ratio("red", "red") == 1)
stopifnot(all.equal(contrast_ratio("#1d4ed8"), 6.7016, tolerance = 1e-4))
stopifnot(identical(contrast_ratio("#1d4ed8", "white"), contrast_ratio("white", "#1D4ED8")))
stopifnot(length(contrast_ratio(c("#777777", "#767676", "black"))) == 3)
stopifnot(identical(as.character(wcag_level(contrast_ratio(c("#777777", "#767676", "black")))), c("fail", "AA", "AAA")))
stopifnot(identical(as.character(wcag_level(contrast_ratio("#777777"), large = TRUE)), "AA"))
stopifnot(identical(as.character(wcag_level(c(2.99, 3, 4.5, 7), large = TRUE)), c("fail", "AA", "AAA", "AAA")))
stopifnot(identical(as.character(wcag_level(c(4.499, 4.5, 7, 21))), c("fail", "AA", "AAA", "AAA")))
stopifnot(wcag_level(4.6) >= "AA")
fails(contrast_ratio("not-a-color"), "Not a color")
fails(contrast_ratio(NA), "missing")
fails(contrast_ratio("#11223344"), "transparent")
fails(wcag_level(22), "from 1 to 21")
fails(wcag_level("7"), "from 1 to 21")

# units
stopifnot(length_to_px(210) == 2480, length_to_px(1, "in", 72) == 72, length_to_px(72, "pt", 96) == 96)
stopifnot(length_to_px(2.54, "cm", 1) == 1, all.equal(px_to_length(3000, "cm"), 25.4))
stopifnot(all.equal(px_to_length(length_to_px(c(85, 170))), c(85, 170), tolerance = 1e-3))
stopifnot(px_to_rem(18) == 1.125, rem_to_px(1.125) == 18, px_to_rem(20, 10) == 2)
fails(length_to_px(-1), "`length`")
fails(length_to_px(1, dpi = 0), "`dpi`")
fails(length_to_px(1, "km"), "should be one of")
fails(px_to_rem("18"), "`px`")
fails(px_to_rem(NaN), "`px`")
