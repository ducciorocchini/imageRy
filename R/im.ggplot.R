#' Visualize a Raster Image Using ggplot2
#'
#' This function converts a `SpatRaster` object into a `ggplot2`
#' visualization, allowing for flexible raster plotting with spatial
#' interpolation and customizable color palettes.
#'
#' @param input_image A `SpatRaster` object representing the input
#'   raster image.
#' @param layerfill A positive integer indicating the layer index
#'   to be used for coloring the raster (default: 1).
#' @param custom_colors An optional character vector containing at
#'   least two valid color names or hexadecimal color codes.
#'   If `NULL`, the default viridis palette is used (default: NULL).
#'
#' @return A `ggplot` object displaying the selected raster layer.
#'
#' @details
#' This function extracts raster values and spatial coordinates,
#' converts them into a data frame, and uses `ggplot2` to visualize
#' the selected raster layer.
#'
#' The function is primarily intended for continuous numerical
#' raster data.
#'
#' Additional features:
#' \itemize{
#'   \item If `layerfill` is not provided, the function defaults
#'   to using the first raster layer.
#'   \item Spatial coordinates (`x` and `y`) are automatically
#'   extracted from the input raster.
#'   \item Raster visualization is performed using
#'   `ggplot2::geom_raster()` with interpolation enabled.
#'   \item If `custom_colors = NULL`, the default viridis palette
#'   is applied using `ggplot2::scale_fill_viridis_c()`.
#'   \item If `custom_colors` is provided, a continuous color
#'   gradient is generated from the supplied colors using
#'   `ggplot2::scale_fill_gradientn()`.
#' }
#'
#' The returned `ggplot` object can be further customized using
#' additional `ggplot2` layers.
#'
#' @seealso [im.classify()], [im.dvi()], [im.ggplotRGB()],
#'   [im.levelplot()]
#'
#' @examples
#' \dontrun{
#' library(terra)
#' library(ggplot2)
#'
#' # Load a raster dataset
#' r <- rast(system.file("ex/elev.tif", package = "terra"))
#'
#' # Generate a ggplot visualization using the default viridis palette
#' im.ggplot(r, layerfill = 1)
#'
#' # Generate a visualization using a custom color palette
#' im.ggplot(
#'   r,
#'   layerfill = 1,
#'   custom_colors = c("navy", "white", "orange")
#' )
#'
#' # Generate a visualization using a different viridis palette
#' im.ggplot(
#'   r,
#'   custom_colors = viridisLite::viridis(100, option = "mako")
#' )
#' }
#'
#' @export
im.ggplot <- function(input_image,
                      layerfill = 1, # layer to be displayed
                      custom_colors = NULL) { # specify a color palette
  
  # Check input image
  if (!inherits(input_image, "SpatRaster")) {
    stop("Input image should be a SpatRaster object.")
  }
  
  # Check layer
  if (!is.numeric(layerfill) ||
      length(layerfill) != 1 ||
      !is.finite(layerfill) ||
      layerfill %% 1 != 0 ||
      layerfill < 1 ||
      layerfill > terra::nlyr(input_image)) {
    stop("layerfill must be a valid numeric layer index.")
  }
  
  # Build the data frame
  df <- terra::as.data.frame(input_image, xy = TRUE)
  
  # Select layer
  layerfill <- colnames(df)[layerfill + 2]
  
  # Basic plot
  p <- ggplot2::ggplot(
    df,
    ggplot2::aes(
      x = x,
      y = y,
      fill = !!rlang::sym(layerfill)
    )
  ) +
    ggplot2::geom_raster(interpolate = TRUE)
  
  # Define colors
  if (is.null(custom_colors)) {
    
    # Default viridis palette
    p <- p +
      ggplot2::scale_fill_viridis_c(
        option = "viridis"
      )
    
  } else {
    
    # Check custom colors
    if (!is.character(custom_colors) ||
        length(custom_colors) < 2 ||
        anyNA(custom_colors)) {
      stop("custom_colors must contain at least two valid colours.")
    }
    
    tryCatch(
      grDevices::col2rgb(custom_colors),
      error = function(e) {
        stop("custom_colors contains invalid colours.")
      }
    )
    
    # Apply custom color palette
    p <- p +
      ggplot2::scale_fill_gradientn(
        colours = custom_colors
      )
  }
  
  return(p)
}
