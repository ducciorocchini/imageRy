#' Visualize a Raster Image Using ggplot2
#'
#' This function converts a `SpatRaster` object into a `ggplot2` visualization, allowing for
#' flexible raster plotting with color interpolation.
#'
#' @param input_image A `SpatRaster` object representing the input raster image.
#' @param layerfill An integer indicating the layer index to be used for coloring the raster (default: 1).
#'
#' @return A `ggplot` object displaying the raster image.
#'
#' @details
#' This function extracts raster values, converts them into a data frame, and uses `ggplot2`
#' to visualize the raster with a viridis color scale.
#'
#' - If `layerfill` is not provided, the function defaults to using the first layer.
#' - The function automatically handles coordinate extraction (`x` and `y` values).
#' - Colors are applied using `scale_fill_viridis()`, ensuring good perceptual readability.
#'
#' @seealso [im.classify()], [im.dvi()]
#'
#' @examples
#' \dontrun{
#' library(terra)
#' library(ggplot2)
#'
#' # Load a raster dataset
#' r <- rast(system.file("ex/elev.tif", package = "terra"))
#'
#' # Generate a ggplot visualization
#' im.ggplot(r, layerfill = 1)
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
