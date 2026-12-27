#' Plot Class Distribution from a Classified Raster
#'
#' This function generates a bar plot summarizing the distribution of classes in a classified raster image.
#' It can display either absolute pixel counts or percentages, with optional labels and custom color palettes.
#'
#' @param classified_image A `SpatRaster` object representing a classified raster with a single layer.
#' @param perc A logical value indicating whether to plot percentages instead of counts (default: FALSE).
#' @param counts A logical value indicating whether to display numeric labels above bars (default: FALSE).
#' @param rescale A logical value indicating whether to rescale the y-axis to full range (default: FALSE).
#' @param custom_colors A character vector of colors to be used for the bar plot (default: NULL).
#'
#' @return A `ggplot` object representing the distribution of classes in the raster.
#'
#' @details
#' The function extracts pixel values from a classified raster and summarizes them as a bar plot.
#' Each class corresponds to a category, and the height of the bars represents either:
#' \itemize{
#'   \item The number of pixels per class (default), or
#'   \item The percentage of pixels per class (if `perc = TRUE`)
#' }
#'
#' Additional options:
#' \itemize{
#'   \item If `counts = TRUE`, numeric values are displayed above each bar.
#'   \item If `rescale = TRUE`, the y-axis is fixed to the full range (0–100 for percentages or total pixel count).
#'   \item If `custom_colors` is provided, it is used to define the color palette of the plot.
#' }
#'
#' This function is particularly useful for summarizing the output of unsupervised or supervised classification
#' and linking spatial patterns to quantitative class proportions.
#'
#' @seealso [im.classify()], [im.kernel()]
#'
#' @examples
#' \dontrun{
#' library(terra)
#' library(ggplot2)
#'
#' # Load example raster
#' r <- rast(system.file("ex/elev.tif", package = "terra"))
#'
#' # Perform classification
#' classified <- im.classify(r, num_clusters = 3)
#'
#' # Plot class distribution
#' im.barplot(classified, perc = TRUE, counts = TRUE)
#' }
#'
#' @export
im.barplot <- function(classified_image,
                       perc = FALSE, # TRUE for bars showing the percentage of pixels per class
                       counts = FALSE, # TRUE for adding numeric labels above the bars
                       rescale = FALSE, # TRUE for rescaling the y-axis
                       custom_colors = NULL) { # specify a color palette
  
  # Check input
  if (!inherits(classified_image, "SpatRaster")) {
    stop("classified_image should be a SpatRaster.")
  }
  
  if (terra::nlyr(classified_image) != 1) {
    stop("classified_image should have a single layer.")
  }
  
  # Check perc
  if (!is.logical(perc) ||
      length(perc) != 1 ||
      is.na(perc)) {
    stop("perc must be either TRUE or FALSE.")
  }
  
  # Check counts
  if (!is.logical(counts) ||
      length(counts) != 1 ||
      is.na(counts)) {
    stop("counts must be either TRUE or FALSE.")
  }
  
  # Check rescale
  if (!is.logical(rescale) ||
      length(rescale) != 1 ||
      is.na(rescale)) {
    stop("rescale must be either TRUE or FALSE.")
  }
  
  # Extract values
  df <- terra::as.data.frame(classified_image, na.rm = TRUE)
  names(df) <- "class"
  
  if (nrow(df) == 0) {
    stop("No valid pixels found.")
  }
  
  # Store class values in ascending numeric order
  class_values <- sort(unique(df$class))
  
  # Convert classes to a factor with explicit level order
  df$class <- factor(
    df$class,
    levels = class_values
  )
  
  # Total number of pixels
  total_pixels <- nrow(df)
  
  # Basic plot
  if (isTRUE(perc)) {
    
    p <- ggplot2::ggplot(
      df,
      ggplot2::aes(x = class, fill = class)
    ) +
      ggplot2::geom_bar(
        ggplot2::aes(
          y = ggplot2::after_stat(count / sum(count) * 100)
        )
      )
    
    # Optional percentage labels
    if (isTRUE(counts)) {
      p <- p +
        ggplot2::geom_text(
          stat = "count",
          ggplot2::aes(
            y = ggplot2::after_stat(count / sum(count) * 100),
            label = round(
              ggplot2::after_stat(count / sum(count) * 100),
              2
            ),
            colour = class
          ),
          vjust = -0.3,
          size = 3,
          show.legend = FALSE
        )
    }
    
    p <- p + ggplot2::labs(
      x = "Class",
      y = "Percentage"
    )
    
    if (isTRUE(rescale)) {
      p <- p +
        ggplot2::scale_y_continuous(
          limits = c(0, 100)
        )
    }
    
  } else {
    
    p <- ggplot2::ggplot(
      df,
      ggplot2::aes(x = class, fill = class)
    ) +
      ggplot2::geom_bar()
    
    # Optional count labels
    if (isTRUE(counts)) {
      p <- p +
        ggplot2::geom_text(
          stat = "count",
          ggplot2::aes(
            label = ggplot2::after_stat(count),
            colour = class
          ),
          vjust = -0.3,
          size = 3,
          show.legend = FALSE
        )
    }
    
    p <- p + ggplot2::labs(
      x = "Class",
      y = "Number of pixels"
    )
    
    if (isTRUE(rescale)) {
      p <- p +
        ggplot2::scale_y_continuous(
          limits = c(0, total_pixels)
        )
    }
  }
  
  # Define class colors
  n_classes <- terra::global(
    classified_image,
    fun = "max",
    na.rm = TRUE
  )[1, 1]
  
  if (!is.finite(n_classes) ||
      n_classes < 1 ||
      n_classes %% 1 != 0 ||
      any(!is.finite(class_values)) ||
      any(class_values < 1) ||
      any(class_values %% 1 != 0)) {
    stop("Class IDs must be positive integers.")
  }
  
  if (is.null(custom_colors)) {
    
    # Same default palette as im.classify()
    colors <- viridisLite::viridis(n_classes)
    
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
    
    # Generate custom palette
    if (length(custom_colors) < n_classes) {
      
      colors <- grDevices::colorRampPalette(
        custom_colors
      )(n_classes)
      
    } else {
      
      colors <- custom_colors[seq_len(n_classes)]
    }
  }
  
  # Associate colors with class IDs
  class_colors <- stats::setNames(
    colors[as.integer(class_values)],
    as.character(class_values)
  )
  
  # Apply class colors
  p <- p +
    ggplot2::scale_fill_manual(
      values = class_colors,
      breaks = as.character(class_values),
      limits = as.character(class_values),
      drop = FALSE
    ) +
    ggplot2::scale_colour_manual(
      values = class_colors,
      breaks = as.character(class_values),
      limits = as.character(class_values),
      drop = FALSE
    )
  
  # Remove legends
  p <- p +
    ggplot2::guides(
      fill = "none",
      colour = "none"
    )
  
  return(p)
}
