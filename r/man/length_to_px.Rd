\name{length_to_px}
\alias{length_to_px}
\alias{px_to_length}
\title{Print sizes and pixels}
\description{
Convert a length on paper to pixels and back at a given resolution.
}
\usage{
length_to_px(length, unit = c("mm", "cm", "in", "pt"), dpi = 300)
px_to_length(px, unit = c("mm", "cm", "in", "pt"), dpi = 300)
}
\arguments{
\item{length}{Length on paper.}
\item{px}{Number of pixels.}
\item{unit}{Unit of the length: millimeters, centimeters, inches or points of 1/72 inch.}
\item{dpi}{Resolution in pixels per inch.}
}
\value{
\code{length_to_px} returns whole numbers of pixels, \code{px_to_length} returns lengths in \code{unit}.
}
\examples{
# Width of an A4 page at 300 dpi
length_to_px(210, "mm")
px_to_length(3000, "cm")

# A plot that is 85 mm wide in print
file <- tempfile(fileext = ".png")
png(file, width = length_to_px(85), height = length_to_px(60), res = 300)
plot(1:10)
dev.off()
}
