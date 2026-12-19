\name{im.coregister}
\alias{im.coregister}
\title{Coregister layers of a multilayer raster}
\usage{
im.coregister(
  input_image,
  ref_layer = 1,
  method = "pearson",
  max_shift = 20,
  n_sample = 10000,
  seed = NULL,
  plot = TRUE,
  report_stats = FALSE
)
}
\arguments{
\item{input_image}{A \code{terra::SpatRaster} with at least two layers.}

\item{ref_layer}{Integer index of the reference layer.}

\item{method}{Similarity measure used to select the optimal shift. Options
are \code{"pearson"} (Pearson correlation), \code{"spearman"} (Spearman rank
correlation), \code{"sobel"} (Pearson correlation of Sobel gradient
magnitudes), and \code{"mutual_information"} (mutual information computed
after discretising each layer into 32 bins).}

\item{max_shift}{Non-negative integer giving the maximum absolute
displacement, in pixels, along each axis. Twice this value must be smaller
than both raster dimensions.}

\item{n_sample}{Maximum number of valid reference pixels to sample without
replacement. Use \code{NULL} to use all eligible pixels. Otherwise, supply
an integer of at least 3.}

\item{seed}{Optional random seed for reproducible pixel sampling.}

\item{plot}{Logical. If \code{TRUE}, plots the similarity scores across
candidate shifts for each successfully aligned layer when
\code{max_shift > 0}.}

\item{report_stats}{Logical. If \code{TRUE}, also returns the estimated
shifts and similarity scores.}
}
\value{
If \code{report_stats = FALSE}, the coregistered \code{SpatRaster}.
Otherwise, a list with the following elements:
\describe{
  \item{\code{image}}{The coregistered \code{SpatRaster}.}
  \item{\code{shifts}}{A data frame with one row per layer, the estimated
  horizontal and vertical shifts, and the similarity scores at zero shift
  and at the optimal shift.}
  \item{\code{scores}}{A named list with a data frame per target layer
  containing candidate shifts, similarity scores, and counts of valid pixel
  pairs. The reference layer entry is \code{NULL}.}
  \item{\code{method}}{The similarity measure used.}
  \item{\code{ref_layer}}{The index of the reference layer.}
}
}
\description{
Aligns each layer of a multilayer raster to a fixed reference layer by
finding the integer-pixel translation that maximises a similarity score.
}
\details{
Reference pixels are selected from the interior of the raster so that every
candidate shift can be evaluated at the same locations. A shift is eligible
for scoring if at least 80 percent of the selected reference pixels, and at
least three pixels, have finite values in both layers. Ties are resolved
in favour of the smallest displacement.

Positive \code{dx} moves pixels to the right and positive \code{dy} moves
pixels up. The reference layer and raster geometry are preserved, and pixels
exposed by a shift are filled with \code{NA}. A warning is issued if the
optimal shift reaches the search boundary. If no shift yields a finite
score, the original layer is retained with a warning.
}
