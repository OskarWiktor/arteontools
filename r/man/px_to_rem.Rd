\name{px_to_rem}
\alias{px_to_rem}
\alias{rem_to_px}
\title{Pixels and rem units}
\description{
Convert pixels to rem units of Cascading Style Sheets and back, for example for the style of a report or a Shiny app.
}
\usage{
px_to_rem(px, base = 16)
rem_to_px(rem, base = 16)
}
\arguments{
\item{px}{Number of pixels.}
\item{rem}{Number of rem units.}
\item{base}{Font size of the page in pixels. Browsers use 16 unless the page or the reader changes it.}
}
\value{
Numbers in the other unit.
}
\examples{
px_to_rem(c(14, 16, 18))
rem_to_px(1.125)
}
