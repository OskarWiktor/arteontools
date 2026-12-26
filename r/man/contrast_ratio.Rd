\name{contrast_ratio}
\alias{contrast_ratio}
\alias{wcag_level}
\title{Contrast of text and background colors}
\description{
\code{contrast_ratio} calculates the contrast ratio of two colors from WCAG 2.
\code{wcag_level} tells which level of WCAG 2 the ratio meets.
}
\usage{
contrast_ratio(text, background = "white")
wcag_level(ratio, large = FALSE)
}
\arguments{
\item{text, background}{Opaque colors in any form that \code{\link[grDevices]{col2rgb}} reads, for example
\code{"#1d4ed8"}, \code{"steelblue"} or a number from the palette.}
\item{ratio}{Contrast ratio from 1 to 21.}
\item{large}{\code{TRUE} for large text, at least 18 pt or bold from 14 pt.}
}
\value{
\code{contrast_ratio} returns numbers from 1 (no contrast) to 21 (black and white). The order of the colors does not
matter. \code{wcag_level} returns an ordered factor: \code{"AAA"} from 7, \code{"AA"} from 4.5, otherwise \code{"fail"}.
For large text the limits are 4.5 and 3.
}
\seealso{
The \href{https://arteontools.com/colours/palettes-contrast/color-contrast-checker}{color contrast checker} on ArteonTools
shows a pair of colors with a preview.
}
\examples{
contrast_ratio("#1d4ed8")
wcag_level(contrast_ratio("#777777"))
wcag_level(contrast_ratio("#777777"), large = TRUE)

# Which colors of a palette can be used for labels on white?
palette <- hcl.colors(6, "Dark 3")
data.frame(palette, level = wcag_level(contrast_ratio(palette)))
}
