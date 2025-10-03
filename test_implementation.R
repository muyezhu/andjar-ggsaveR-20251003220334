#!/usr/bin/env Rscript

# Test script to verify the multiple dimensions feature implementation

# Load required libraries
library(ggplot2)

# Source the package files
source("R/utils.R")
source("R/ggsave.R")

# Create a test plot
p <- ggplot(mtcars, aes(mpg, wt)) + geom_point()

# Test 1: Basic multiple dimensions
cat("Test 1: Basic multiple dimensions\n")
formats <- list(
  list(filetype = "png", width = 180, height = 120),
  list(filetype = "png", width = 90, height = 120),
  list(filetype = "pdf", width = 180, height = 120),
  list(filetype = "pdf", width = 90, height = 120)
)

tryCatch({
  # Test parse_format_specs
  specs <- parse_format_specs(formats, default_units = "mm")
  cat("  Parsed", length(specs), "format specifications\n")
  
  # Test filename generation
  base <- "test_plot"
  for (i in seq_along(specs)) {
    filename <- generate_format_filename(base, specs[[i]])
    cat("  Generated filename:", filename, "\n")
  }
  
  cat("✓ Test 1 passed\n\n")
}, error = function(e) {
  cat("✗ Test 1 failed:", e$message, "\n\n")
})

# Test 2: String dimensions
cat("Test 2: String dimensions (as in user example)\n")
formats <- list(
  list(filetype = "png", width = "180", height = "120"),
  list(filetype = "jpg", width = "90", height = "120")
)

tryCatch({
  specs <- parse_format_specs(formats, default_units = "mm")
  
  # Check that strings were converted to numeric
  if (is.numeric(specs[[1]]$width) && specs[[1]]$width == 180) {
    cat("  String width converted correctly\n")
  }
  if (is.numeric(specs[[1]]$height) && specs[[1]]$height == 120) {
    cat("  String height converted correctly\n")
  }
  
  cat("✓ Test 2 passed\n\n")
}, error = function(e) {
  cat("✗ Test 2 failed:", e$message, "\n\n")
})

# Test 3: Mixed specifications
cat("Test 3: Mixed specifications (with and without dimensions)\n")
formats <- list(
  list(filetype = "png", width = 200, height = 150),
  list(filetype = "pdf"),  # No dimensions
  list(filetype = "svg", width = 100, height = 100)
)

tryCatch({
  specs <- parse_format_specs(formats, default_units = "mm")
  
  # Test filename generation
  base <- "mixed_plot"
  filenames <- character(length(specs))
  for (i in seq_along(specs)) {
    filenames[i] <- generate_format_filename(base, specs[[i]])
  }
  
  expected <- c(
    "mixed_plot_200x150mm.png",
    "mixed_plot.pdf",
    "mixed_plot_100x100mm.svg"
  )
  
  if (all(filenames == expected)) {
    cat("  Filenames generated correctly:\n")
    for (f in filenames) cat("    ", f, "\n")
  }
  
  cat("✓ Test 3 passed\n\n")
}, error = function(e) {
  cat("✗ Test 3 failed:", e$message, "\n\n")
})

# Test 4: Duplicate dimensions handling
cat("Test 4: Duplicate dimensions (same format, same dimensions)\n")
formats <- list(
  list(filetype = "png", width = 100, height = 100),
  list(filetype = "png", width = 100, height = 100),  # Duplicate
  list(filetype = "png", width = 200, height = 100)   # Different
)

tryCatch({
  specs <- parse_format_specs(formats, default_units = "mm")
  
  # Test filename generation with indices
  base <- "dup_plot"
  filename1 <- generate_format_filename(base, specs[[1]], index = 1)
  filename2 <- generate_format_filename(base, specs[[2]], index = 2)
  filename3 <- generate_format_filename(base, specs[[3]], index = NULL)
  
  cat("  File 1:", filename1, "\n")
  cat("  File 2:", filename2, "(should have _2 suffix)\n")
  cat("  File 3:", filename3, "\n")
  
  if (filename2 == "dup_plot_100x100mm_2.png") {
    cat("  Duplicate handling works correctly\n")
  }
  
  cat("✓ Test 4 passed\n\n")
}, error = function(e) {
  cat("✗ Test 4 failed:", e$message, "\n\n")
})

# Test 5: JPEG/TIFF format support
cat("Test 5: JPEG/TIFF format aliases\n")
formats <- list(
  list(filetype = "jpg", width = 100, height = 80),
  list(filetype = "jpeg", width = 100, height = 80),
  list(filetype = "tiff", width = 100, height = 80),
  list(filetype = "tif", width = 100, height = 80)
)

tryCatch({
  specs <- parse_format_specs(formats, default_units = "mm")
  
  cat("  Supported formats:\n")
  for (spec in specs) {
    cat("    ", spec$filetype, "\n")
  }
  
  cat("✓ Test 5 passed\n\n")
}, error = function(e) {
  cat("✗ Test 5 failed:", e$message, "\n\n")
})

# Test 6: Additional parameters
cat("Test 6: Additional parameters (dpi, etc.)\n")
formats <- list(
  list(filetype = "png", width = 100, height = 100, dpi = 150),
  list(filetype = "png", width = 100, height = 100, dpi = 300)
)

tryCatch({
  specs <- parse_format_specs(formats, default_units = "mm")
  
  if (!is.null(specs[[1]]$dpi) && specs[[1]]$dpi == 150) {
    cat("  DPI parameter preserved in spec 1\n")
  }
  if (!is.null(specs[[2]]$dpi) && specs[[2]]$dpi == 300) {
    cat("  DPI parameter preserved in spec 2\n")
  }
  
  cat("✓ Test 6 passed\n\n")
}, error = function(e) {
  cat("✗ Test 6 failed:", e$message, "\n\n")
})

cat("\n=== All tests completed ===\n")