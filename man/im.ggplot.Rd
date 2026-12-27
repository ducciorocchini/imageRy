\name{im.ggplot}
\alias{im.ggplot}
\title{Visualize a Raster Image Using ggplot2}
\usage{
im.ggplot(
  input_image,
  layerfill = 1,
  custom_colors = NULL
)
}
\arguments{
  \item{input_image}{A \code{SpatRaster} object representing the input
  raster image.}

  \item{layerfill}{A positive integer indicating the layer index to be
  used for coloring the raster. Defaults to \code{1}.}

  \item{custom_colors}{Optional character vector containing at least
  two valid color names or hexadecimal color codes. If \code{NULL},
  the default viridis palette is used. Defaults to \code{NULL}.}
}
\description{
This function converts a \code{SpatRaster} object into a \code{ggplot2}
visualization, allowing for flexible raster plotting with spatial
interpolation and customizable color palettes.
}
\details{
The function extracts raster values and spatial coordinates,
converts them into a data frame, and uses \code{ggplot2} to
visualize the selected raster layer.

The function is primarily intended for continuous numerical
raster data.

\itemize{
  \item If \code{layerfill} is not provided, the function defaults
  to using the first raster layer.

  \item Spatial coordinates (\code{x} and \code{y}) are automatically
  extracted from the input raster.

  \item Raster cells are displayed using
  \code{ggplot2::geom_raster()} with interpolation enabled.

  \item If \code{custom_colors = NULL}, the default viridis palette
  is applied using \code{ggplot2::scale_fill_viridis_c()}.

  \item If \code{custom_colors} is provided, a continuous color
  gradient is generated from the supplied colors using
  \code{ggplot2::scale_fill_gradientn()}.
}

The selected layer is identified by its numerical position
in the input raster.

The returned \code{ggplot} object can be further customized
using additional \code{ggplot2} layers.
}
\value{
A \code{ggplot} object displaying the selected raster layer.
}
\examples{
\dontrun{
library(terra)
library(ggplot2)

# Load a raster dataset
r <- rast(system.file("ex/elev.tif", package = "terra"))

# Generate a visualization using the default viridis palette
im.ggplot(r, layerfill = 1)

# Generate a visualization using a custom color palette
im.ggplot(
  r,
  layerfill = 1,
  custom_colors = c("navy", "white", "orange")
)

# Generate a visualization using a different viridis palette
im.ggplot(
  r,
  custom_colors = viridisLite::viridis(100, option = "mako")
)
}
}
\seealso{
\code{\link{im.classify}},
\code{\link{im.dvi}},
\code{\link{im.ggplotRGB}},
\code{\link{im.levelplot}}
}
