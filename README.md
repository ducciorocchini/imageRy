# imageRy

![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)
![Made with R](https://img.shields.io/badge/Made%20with-R-blue.svg)
![GitHub last commit](https://img.shields.io/github/last-commit/ducciorocchini/imageRy)
![CRAN status](https://www.r-pkg.org/badges/version/imageRy)
![CRAN downloads](https://cranlogs.r-pkg.org/badges/imageRy)

<p align="center">
  <img
    src="https://github.com/user-attachments/assets/9ee62cc3-8d56-4ccf-bb98-8e0427729a82"
    alt="imageRy logo"
    width="300"
  />
</p>

**A framework for remote sensing data analysis in R**, integrating spatial processing and statistical visualization within a unified workflow for students, researchers and practitioners.

## 📦 Package overview

**imageRy** (version 0.2.0) operates on `terra::SpatRaster` objects and connects raster import, spatial processing, classification, multivariate exploration, distribution-based visualization and temporal class-transition analysis. It complements conventional maps with graphical summaries of raster values across layers and spatial classes.

## 📁 Repository structure

```text
imageRy/
├── inst/
│   └── images/
│       └── Bundled raster datasets and info.md
├── man/
│   ├── im.barplot.Rd
│   ├── im.bivariate.Rd
│   ├── im.boxplot.classes.Rd
│   ├── im.boxplot.layers.Rd
│   ├── im.classify.Rd
│   ├── im.classify.timeseries.Rd
│   ├── im.coregister.Rd
│   ├── im.dvi.Rd
│   ├── im.export.Rd
│   ├── im.fuzzy.Rd
│   ├── im.ggplot.Rd
│   ├── im.ggplotRGB.Rd
│   ├── im.import.Rd
│   ├── im.kernel.Rd
│   ├── im.levelplot.Rd
│   ├── im.list.Rd
│   ├── im.loess.Rd
│   ├── im.multiframe.Rd
│   ├── im.ndvi.Rd
│   ├── im.pairs.Rd
│   ├── im.parallel.Rd
│   ├── im.pca.Rd
│   ├── im.plotRGB.auto.Rd
│   ├── im.plotRGB.Rd
│   ├── im.print.Rd
│   ├── im.refresh.Rd
│   ├── im.ridgeline.Rd
│   ├── im.scatter.Rd
│   └── readme.md
├── R/
│   ├── im.barplot.R
│   ├── im.bivariate.R
│   ├── im.boxplot.classes.R
│   ├── im.boxplot.layers.R
│   ├── im.classify.R
│   ├── im.classify.timeseries.R
│   ├── im.coregister.R
│   ├── im.dvi.R
│   ├── im.export.R
│   ├── im.fuzzy.R
│   ├── im.ggplot.R
│   ├── im.ggplotRGB.R
│   ├── im.import.R
│   ├── im.kernel.R
│   ├── im.levelplot.R
│   ├── im.list.R
│   ├── im.loess.R
│   ├── im.multiframe.R
│   ├── im.ndvi.R
│   ├── im.pairs.R
│   ├── im.parallel.R
│   ├── im.pca.R
│   ├── im.plotRGB.auto.R
│   ├── im.plotRGB.R
│   ├── im.print.R
│   ├── im.refresh.R
│   ├── im.ridgeline.R
│   ├── im.scatter.R
│   └── test.R
├── tests/
│   ├── testthat/
│   │   └── testthat.R
│   ├── test-im.classify.R
│   ├── test-im.dvi.R
│   ├── test-im.export.R
│   ├── test-im.ggplot.R
│   ├── test-im.import.R
│   ├── test-im.list.R
│   ├── test-im.multiframe.R
│   ├── test-im.ndvi.R
│   ├── test-im.pca.R
│   ├── test-im.plotRGB.auto.R
│   ├── test-im.plotRGB.R
│   ├── test-im.print.R
│   ├── test-im.refresh.R
│   ├── test-im.ridgeline.R
│   ├── test_results.txt
│   └── test_results_clean.txt
├── vignette/
│   ├── imagery_vignette_update_files/
│   │   └── figure-gfm/
│   │       ├── im.barplot basic use-1.png
│   │       ├── im.barplot options-1.png
│   │       ├── im.bivariate-1.png
│   │       ├── im.boxplot.classes basic use-1.png
│   │       ├── im.boxplot.classes options-1.png
│   │       ├── im.boxplot.classes options-2.png
│   │       ├── im.boxplot.layers simple usage-1.png
│   │       ├── im.boxplot.layers usage-1.png
│   │       ├── im.boxplot.layers violin-1.png
│   │       ├── im.classify-1.png
│   │       ├── im.dvi plot-1.png
│   │       ├── im.fuzzy rasters-1.png
│   │       ├── im.fuzzy rasters-2.png
│   │       ├── im.fuzzy-1.png
│   │       ├── im.ggplot layerfill-1.png
│   │       ├── im.ggplot-1.png
│   │       ├── im.ggplotRGB-1.png
│   │       ├── im.import-1.png
│   │       ├── im.kernel-1.png
│   │       ├── im.levelplot basic usage-1.png
│   │       ├── im.levelplot usage-1.png
│   │       ├── im.levelplot usage-2.png
│   │       ├── im.multiframe-1.png
│   │       ├── im.ndvi-1.png
│   │       ├── im.pairs simple usage-1.png
│   │       ├── im.pairs usage-1.png
│   │       ├── im.parallel labels-1.png
│   │       ├── im.parallel-1.png
│   │       ├── im.pca-1.png
│   │       ├── im.plotRGB-1.png
│   │       ├── im.plotRGB.auto-1.png
│   │       ├── im.ridgeline direction-1.png
│   │       ├── im.ridgeline-1.png
│   │       ├── ndvi images-1.png
│   │       └── time series classification-1.png
│   └── vignette.md
├── data_description.md
├── DESCRIPTION
├── NAMESPACE
└── README.md
```

## 📌 What’s inside

The `R/` directory contains the following 28 `im.*` functions. Each function links to its source code.

### 📥 Data access and package utilities

- [`im.list()`](R/im.list.R) — List bundled raster datasets.
- [`im.import()`](R/im.import.R) — Import bundled raster images as `SpatRaster` objects.
- [`im.export()`](R/im.export.R) — Export raster data to GeoTIFF, PNG or JPG.
- [`im.print()`](R/im.print.R) — Print a message identifying the package.
- [`im.refresh()`](R/im.refresh.R) — Reinstall the latest GitHub version.

### 🛰️ Spatial processing and remote sensing

- [`im.coregister()`](R/im.coregister.R) — Align raster layers to a reference layer using integer-pixel translations.
- [`im.classify()`](R/im.classify.R) — Perform unsupervised k-means classification.
- [`im.classify.timeseries()`](R/im.classify.timeseries.R) — Classify a raster time series using a common k-means model.
- [`im.fuzzy()`](R/im.fuzzy.R) — Generate fuzzy class membership maps.
- [`im.ndvi()`](R/im.ndvi.R) — Calculate the Normalized Difference Vegetation Index.
- [`im.dvi()`](R/im.dvi.R) — Calculate the Difference Vegetation Index.
- [`im.kernel()`](R/im.kernel.R) — Calculate moving-window statistics.
- [`im.pca()`](R/im.pca.R) — Perform principal component analysis on raster layers.

### 🔗 Multivariate relationships

- [`im.bivariate()`](R/im.bivariate.R) — Create bivariate choropleth maps.
- [`im.pairs()`](R/im.pairs.R) — Explore pairwise raster relationships with densities, scatterplots and bivariate maps.
- [`im.scatter()`](R/im.scatter.R) — Compare two raster bands with points colored by class and optional marginal densities.
- [`im.loess()`](R/im.loess.R) — Explore paired raster values with a LOESS smooth, correlation and a spatially adjusted p-value.

### 🗺️ Raster and RGB visualization

- [`im.plotRGB()`](R/im.plotRGB.R) — Create RGB composites with selected bands.
- [`im.plotRGB.auto()`](R/im.plotRGB.auto.R) — Create RGB composites from the first three bands.
- [`im.ggplot()`](R/im.ggplot.R) — Visualize raster values using ggplot2.
- [`im.ggplotRGB()`](R/im.ggplotRGB.R) — Create RGB composites using ggplot2.
- [`im.multiframe()`](R/im.multiframe.R) — Arrange base R plots in a multi-panel layout.

### 📊 Distribution-based and statistical visualization

- [`im.levelplot()`](R/im.levelplot.R) — Display individual raster layers with mean or median marginal profiles; multiple layers can be arranged in separate panels with a common color scale.
- [`im.ridgeline()`](R/im.ridgeline.R) — Compare raster-layer distributions using kernel density ridgelines, with value- or quartile-based coloring.
- [`im.boxplot.layers()`](R/im.boxplot.layers.R) — Compare distributions across raster layers using boxplots, violin plots or half-eye densities, with optional Friedman testing.
- [`im.boxplot.classes()`](R/im.boxplot.classes.R) — Compare raster values among spatial classes using boxplots, violin plots or half-eye densities, with optional Wilcoxon or Kruskal–Wallis testing.
- [`im.barplot()`](R/im.barplot.R) — Visualize class counts or percentages.

### 🔄 Temporal class transitions

- [`im.parallel()`](R/im.parallel.R) — Visualize class persistence and transitions across raster time series using parallel sets.

> **Statistical caution:** Optional conventional statistical tests on raster values require careful interpretation because spatial autocorrelation can violate independence assumptions. Distribution-based visualization is primarily exploratory and does not replace spatially explicit inference.

## 🛠 Installation

```r
# Development version from GitHub
remotes::install_github("ducciorocchini/imageRy")
library(imageRy)
```

## 📚 Documentation and data

- [Package vignette](vignette/vignette.md) — examples and graphical outputs.
- [Data description](data_description.md) — information on bundled datasets.
- [`inst/images/`](inst/images/) — example raster images distributed with the package.
- [`man/`](man/) — function reference pages; use `help(package = "imageRy")` in R.
- [`tests/`](tests/) — test scripts and recorded test results.
- [`DESCRIPTION`](DESCRIPTION) and [`NAMESPACE`](NAMESPACE) — package metadata and namespace configuration.

## ❓ Getting help

Browse the vignette, consult the function help pages (e.g. `?im.levelplot`), or open an [issue on GitHub](https://github.com/ducciorocchini/imageRy/issues).

## 🚧 Work in progress

- Additional coloring schemes for `im.ggplot()`.
- Hexagon binning (`im.hexbin()`).
- Quantile regression (`im.quantreg()`).
- `im.ggpairs()`.
- Further development of confidence-interval controls in `im.loess()`.

## License

GPL (>= 2), as specified in the package DESCRIPTION.
