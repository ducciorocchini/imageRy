#' Coregister layers of a multilayer raster
#'
#' Aligns each layer of a multilayer raster to a fixed reference layer
#' by finding the integer-pixel translation that maximises a similarity score.
#'
#' @param input_image A \code{terra::SpatRaster} with at least two layers.
#' @param ref_layer Integer index of the reference layer. Defaults to \code{1}.
#' @param method Similarity measure used to select the optimal shift.
#'   Options are \code{"pearson"} (Pearson correlation), \code{"spearman"}
#'   (Spearman rank correlation), \code{"sobel"} (Pearson correlation of
#'   Sobel gradient magnitudes), and \code{"mutual_information"}
#'   (mutual information computed after discretising each layer into 32 bins).
#'   Defaults to \code{"pearson"}.
#' @param max_shift Non-negative integer giving the maximum absolute
#'   displacement, in pixels, along each axis. Twice this value must be
#'   smaller than both raster dimensions. Defaults to \code{20}.
#' @param n_sample Maximum number of valid reference pixels to sample
#'   without replacement. Use \code{NULL} to use all eligible pixels.
#'   Otherwise, supply an integer of at least 3. Defaults to \code{10000}.
#' @param seed Optional random seed for reproducible pixel sampling.
#'   Defaults to \code{NULL}.
#' @param plot Logical. If \code{TRUE}, plots the similarity scores across
#'   candidate shifts for each successfully aligned layer when
#'   \code{max_shift > 0}. Defaults to \code{TRUE}.
#' @param report_stats Logical. If \code{TRUE}, also returns the estimated
#'   shifts and similarity scores. Defaults to \code{FALSE}.
#'
#' @details
#' Reference pixels are selected from the interior of the raster so that
#' every candidate shift can be evaluated at the same locations. A shift
#' is scored only if at least 80 percent of the selected pixels, and at
#' least three pixels, have finite values in both layers. Ties are resolved
#' in favour of the smallest displacement.
#'
#' Positive \code{dx} moves pixels to the right and positive \code{dy}
#' moves pixels up. The reference layer and raster geometry are preserved,
#' and pixels exposed by a shift are filled with \code{NA}. A warning is
#' issued if the optimal shift reaches the search boundary. If no shift
#' yields a finite score, the original layer is retained with a warning.
#'
#' @return
#' If \code{report_stats = FALSE}, the coregistered \code{SpatRaster}.
#' Otherwise, a list with the following elements:
#' \describe{
#'   \item{\code{image}}{The coregistered \code{SpatRaster}.}
#'   \item{\code{shifts}}{A data frame with one row per layer, the estimated
#'     shifts, and the similarity scores at zero shift and at the optimal shift.}
#'   \item{\code{scores}}{A named list with a data frame per target layer
#'     containing candidate shifts, similarity scores, and counts of valid
#'     pixel pairs. The reference layer entry is \code{NULL}.}
#'   \item{\code{method}}{The similarity measure used.}
#'   \item{\code{ref_layer}}{The index of the reference layer.}
#' }
#' @export
im.coregister <- function(input_image,
                          ref_layer = 1,
                          method = "pearson",
                          max_shift = 20,
                          n_sample = 10000,
                          seed = NULL,
                          plot = TRUE,
                          report_stats = FALSE) {
```
im.coregister <- function(input_image, 
                          ref_layer = 1, # specify the layer to use as a fixed reference
                          method = "pearson", # coregistration method
                          max_shift = 20, # maximum displacement allowed in each direction (in pixels)
                          n_sample = 10000, # number of sampled pixels
                          seed = NULL, # specify seed for reproducibility 
                          plot = TRUE, # display registration diagnostics
                          report_stats = FALSE) { # return additional information about the registration
  
  # 1. Check input
  
  if (!inherits(input_image, "SpatRaster")) {
    stop("Input image must be a SpatRaster object.")
  }
  
  if (terra::nlyr(input_image) < 2) {
    stop("Input image must contain at least two layers.")
  }
  
  if (!is.numeric(ref_layer) ||
      length(ref_layer) != 1 ||
      !is.finite(ref_layer) ||
      ref_layer != floor(ref_layer) ||
      ref_layer < 1 ||
      ref_layer > terra::nlyr(input_image)) {
    stop("Invalid reference layer.")
  }
  
  method <- match.arg(
    method,
    choices = c("pearson",
                "spearman",
                "sobel",
                "mutual_information")
  )
  
  if (!is.numeric(max_shift) ||
      length(max_shift) != 1 ||
      !is.finite(max_shift) ||
      max_shift < 0 ||
      max_shift != floor(max_shift)) {
    stop("max_shift must be a non-negative integer.")
  }
  
  if (!is.null(n_sample)) {
    if (!is.numeric(n_sample) ||
        length(n_sample) != 1 ||
        !is.finite(n_sample) ||
        n_sample != floor(n_sample) ||
        n_sample < 3) {
      stop("n_sample must be NULL or an integer >= 3.")
    }
  }
  
  if (!is.null(seed)) {
    set.seed(seed)
  }
  
  nr <- nrow(input_image)
  nc <- ncol(input_image)
  nl <- terra::nlyr(input_image)
  
  if (2 * max_shift >= min(nr, nc)) {
    stop("max_shift is too large for the image dimensions.")
  }
  
  
  # 2. Internal helper functions
  
  # Extract Sobel gradient magnitude
  get_edges <- function(r) {
    
    kernel_x <- matrix(
      c(-1, 0, 1,
        -2, 0, 2,
        -1, 0, 1),
      nrow = 3,
      byrow = TRUE
    )
    
    kernel_y <- matrix(
      c(-1, -2, -1,
        0,  0,  0,
        1,  2,  1),
      nrow = 3,
      byrow = TRUE
    )
    
    gx <- terra::focal(
      r,
      w = kernel_x,
      fun = "sum",
      na.rm = FALSE,
      fillvalue = NA
    )
    
    gy <- terra::focal(
      r,
      w = kernel_y,
      fun = "sum",
      na.rm = FALSE,
      fillvalue = NA
    )
    
    sqrt(gx^2 + gy^2)
  }
  
  
  # Discretise continuous values for mutual information
  discretise <- function(x, bins = 32) {
    
    out <- matrix(
      NA_integer_,
      nrow = nrow(x),
      ncol = ncol(x)
    )
    
    valid <- is.finite(x)
    
    if (!any(valid)) {
      return(out)
    }
    
    limits <- range(x[valid])
    
    if (limits[1] == limits[2]) {
      out[valid] <- 1L
      return(out)
    }
    
    breaks <- seq(
      limits[1],
      limits[2],
      length.out = bins + 1
    )
    
    out[valid] <- cut(
      x[valid],
      breaks = breaks,
      include.lowest = TRUE,
      labels = FALSE
    )
    
    return(out)
  }
  
  
  # Calculate mutual information
  mutual_information <- function(x, y, bins = 32) {
    
    joint <- matrix(
      tabulate(
        x + (y - 1L) * bins,
        nbins = bins^2
      ),
      nrow = bins,
      ncol = bins
    )
    
    # Joint probability distribution
    pxy <- joint / sum(joint)
    
    # Marginal probability distributions
    px <- rowSums(pxy)
    py <- colSums(pxy)
    
    # Expected probabilities under independence
    expected <- outer(px, py)
    
    # Exclude zero probabilities
    valid <- pxy > 0 & expected > 0
    
    mi <- sum(
      pxy[valid] *
        log(pxy[valid] / expected[valid])
    )
    
    return(mi)
  }
  
  
  # Calculate image similarity
  similarity <- function(x, y, method) {
    
    valid <- is.finite(x) & is.finite(y)
    
    x <- x[valid]
    y <- y[valid]
    
    if (length(x) < 3) {
      return(NA_real_)
    }
    
    if (min(x) == max(x) || min(y) == max(y)) {
      return(NA_real_)
    }
    
    if (method == "pearson" || method == "sobel") {
      
      score <- stats::cor(
        x, y,
        method = "pearson"
      )
      
    } else if (method == "spearman") {
      
      score <- stats::cor(
        x, y,
        method = "spearman"
      )
      
    } else if (method == "mutual_information") {
      
      score <- mutual_information(x, y)
    }
    
    return(score)
  }
  
  
  # Apply an integer-pixel displacement
  shift_matrix <- function(m, dx, dy) {
    
    nr <- nrow(m)
    nc <- ncol(m)
    
    shifted <- matrix(
      NA_real_,
      nrow = nr,
      ncol = nc
    )
    
    # Original pixel positions
    rows <- seq_len(nr)
    cols <- seq_len(nc)
    
    # Keep pixels that remain inside the image
    valid_rows <- rows[
      rows - dy >= 1 & rows - dy <= nr
    ]
    
    valid_cols <- cols[
      cols + dx >= 1 & cols + dx <= nc
    ]
    
    # Move original values to their new positions
    shifted[
      valid_rows - dy,
      valid_cols + dx
    ] <- m[
      valid_rows,
      valid_cols,
      drop = FALSE
    ]
    
    return(shifted)
  }
  
  
  # 3. Prepare the reference layer
  
  reference <- input_image[[ref_layer]]
  
  if (method == "sobel") {
    reference_processed <- get_edges(reference)
  } else {
    reference_processed <- reference
  }
  
  ref_mat <- as.matrix(
    reference_processed,
    wide = TRUE
  )
  
  if (method == "mutual_information") {
    ref_mat <- discretise(ref_mat)
  }
  
  
  # 4. Define the search space 
  
  shifts <- expand.grid(
    dx = seq(-max_shift, max_shift),
    dy = seq(-max_shift, max_shift)
  )
  
  # Order shifts by distance from the original position.
  # In case of ties, prefer smaller displacements.
  shifts <- shifts[
    order(shifts$dx^2 + shifts$dy^2),
  ]
  
  rownames(shifts) <- NULL
  
  
  # 5. Select reference pixels
  
  # Use an interior region that remains inside the
  # image boundaries for all candidate displacements.
  
  rows <- seq.int(
    max_shift + 1,
    nr - max_shift
  )
  
  cols <- seq.int(
    max_shift + 1,
    nc - max_shift
  )
  
  sample_cells <- which(
    is.finite(ref_mat[rows, cols, drop = FALSE]),
    arr.ind = TRUE
  )
  
  sample_cells[, 1] <- rows[sample_cells[, 1]]
  sample_cells[, 2] <- cols[sample_cells[, 2]]
  
  if (nrow(sample_cells) < 3) {
    stop("Insufficient valid reference pixels.")
  }
  
  # Randomly sample reference pixels
  if (!is.null(n_sample) &&
      nrow(sample_cells) > n_sample) {
    
    sampled <- sample.int(
      nrow(sample_cells),
      size = n_sample
    )
    
    sample_cells <- sample_cells[
      sampled,
      ,
      drop = FALSE
    ]
  }
  
  ref_values <- ref_mat[sample_cells]
  
  
  # 6. Initialise output objects
  
  aligned_layers <- vector("list", nl)
  
  # The reference layer is not modified
  aligned_layers[[ref_layer]] <- reference
  
  shift_stats <- data.frame(
    layer = seq_len(nl),
    name = names(input_image),
    reference = seq_len(nl) == ref_layer,
    dx = rep(NA_real_, nl),
    dy = rep(NA_real_, nl),
    score_before = rep(NA_real_, nl),
    score_after = rep(NA_real_, nl)
  )
  
  shift_stats$dx[ref_layer] <- 0
  shift_stats$dy[ref_layer] <- 0
  
  score_surfaces <- vector("list", nl)
  names(score_surfaces) <- names(input_image)
  
  
  # 7. Coregister each non-reference layer
  
  for (i in seq_len(nl)) {
    
    if (i == ref_layer) {
      next
    }
    
    target <- input_image[[i]]
    
    # Original pixel values
    target_mat <- as.matrix(
      target,
      wide = TRUE
    )
    
    # Prepare target according to the selected method
    if (method == "sobel") {
      
      target_processed <- as.matrix(
        get_edges(target),
        wide = TRUE
      )
      
    } else if (method == "mutual_information") {
      
      target_processed <- discretise(target_mat)
      
    } else {
      
      target_processed <- target_mat
    }
    
    
    # 7a. Evaluate candidate displacements
    
    scores <- shifts
    scores$score <- NA_real_
    scores$n_valid <- NA_integer_
    
    for (j in seq_len(nrow(shifts))) {
      
      dx <- shifts$dx[j]
      dy <- shifts$dy[j]
      
      # Obtain target pixel coordinates corresponding
      # to the reference pixels after displacement
      target_cells <- cbind(
        sample_cells[, 1] + dy,
        sample_cells[, 2] - dx
      )
      
      target_values <- target_processed[target_cells]
      
      # Number of valid pixel pairs
      scores$n_valid[j] <- sum(
        is.finite(ref_values) &
          is.finite(target_values)
      )
      
      # Require at least 80% of sampled pixels to
      # remain valid for a candidate displacement
      if (scores$n_valid[j] <
          max(3, ceiling(0.8 * length(ref_values)))) {
        next
      }
      
      scores$score[j] <- similarity(
        ref_values,
        target_values,
        method
      )
    }
    
    score_surfaces[[i]] <- scores
    
    
    # 7b. Identify the optimal displacement 
    
    if (!any(is.finite(scores$score))) {
      
      warning(
        paste(
          "Unable to coregister layer",
          names(input_image)[i],
          "- original layer retained."
        ),
        call. = FALSE
      )
      
      aligned_layers[[i]] <- target
      next
    }
    
    best <- which.max(scores$score)
    
    best_dx <- scores$dx[best]
    best_dy <- scores$dy[best]
    
    initial <- which(
      scores$dx == 0 &
        scores$dy == 0
    )
    
    
    # 7c. Apply the optimal displacement
    
    shifted_mat <- shift_matrix(
      target_mat,
      dx = best_dx,
      dy = best_dy
    )
    
    # Reconstruct raster with original geometry
    aligned <- target
    
    terra::values(aligned) <- as.vector(
      t(shifted_mat)
    )
    
    aligned_layers[[i]] <- aligned
    
    
    # 7d. Store registration statistics
    
    shift_stats$dx[i] <- best_dx
    shift_stats$dy[i] <- best_dy
    
    shift_stats$score_before[i] <-
      scores$score[initial]
    
    shift_stats$score_after[i] <-
      scores$score[best]
    
    
    # 7e. Check search boundaries
    
    if (max_shift > 0 &&
        (abs(best_dx) == max_shift ||
         abs(best_dy) == max_shift)) {
      
      warning(
        paste(
          "Optimal displacement for layer",
          names(input_image)[i],
          "reaches the search boundary.",
          "Consider increasing max_shift."
        ),
        call. = FALSE
      )
    }
  }
  
  
  # 8. Reconstruct multilayer raster
  
  aligned_image <- do.call(
    c,
    aligned_layers
  )
  
  names(aligned_image) <- names(input_image)
  
  
  # 9. Plot registration diagnostics
  
  if (plot) {
    
    old_par <- graphics::par(no.readonly = TRUE)
    
    on.exit(
      graphics::par(old_par),
      add = TRUE
    )
    
    graphics::par(mfrow = c(1, 1))
    
    for (i in seq_len(nl)) {
      
      if (i == ref_layer) {
        next
      }
      
      scores <- score_surfaces[[i]]
      
      if (is.null(scores) ||
          !any(is.finite(scores$score))) {
        next
      }
      
      if (max_shift == 0) {
        next
      }
      
      shift_range <- seq(-max_shift, max_shift)
      
      score_matrix <- matrix(
        NA_real_,
        nrow = length(shift_range),
        ncol = length(shift_range)
      )
      
      score_matrix[
        cbind(
          match(scores$dx, shift_range),
          match(scores$dy, shift_range)
        )
      ] <- scores$score
      
      graphics::image(
        x = shift_range,
        y = shift_range,
        z = score_matrix,
        col = grDevices::hcl.colors(100, "Viridis"),
        xlab = "Horizontal displacement (pixels)",
        ylab = "Vertical displacement (pixels)",
        main = paste(
          names(input_image)[i],
          "-", method
        ),
        asp = 1
      )
      
      # Original position
      graphics::points(
        0, 0,
        pch = 4,
        col = "white",
        lwd = 2,
        cex = 1.5
      )
      
      # Optimal displacement
      graphics::points(
        shift_stats$dx[i],
        shift_stats$dy[i],
        pch = 21,
        bg = "red",
        col = "white",
        cex = 1.5
      )
      
      graphics::legend(
        "topright",
        legend = c(
          "Original position",
          "Optimal shift"
        ),
        pch = c(4, 21),
        col = c("white", "white"),
        pt.bg = c(NA, "red"),
        bg = "grey30",
        text.col = "white",
        cex = 0.8
      )
    }
  }
  
  
  # 10. Return results
  
  if (report_stats) {
    
    return(
      list(
        image = aligned_image,
        shifts = shift_stats,
        scores = score_surfaces,
        method = method,
        ref_layer = ref_layer
      )
    )
    
  } else {
    
    return(aligned_image)
  }
}
