#!/usr/bin/env Rscript

# Demonstration of the new multiple dimensions feature in ggsaveR

library(ggplot2)
library(ggsaveR)

# Create a sample plot
p <- ggplot(mtcars, aes(mpg, wt)) + 
  geom_point(aes(color = factor(cyl))) +
  labs(title = "Miles per Gallon vs Weight",
       x = "Miles per Gallon",
       y = "Weight (1000 lbs)",
       color = "Cylinders") +
  theme_minimal()

# Example 1: Basic usage with the user's requested format
# =========================================================
cat("Example 1: Multiple formats with different dimensions\n")
cat("------------------------------------------------------\n")

figure_output_formats <- list(
  list(filetype = "png", width = 180, height = 120),  # Double column width
  list(filetype = "png", width = 90, height = 120),   # Single column width
  list(filetype = "pdf", width = 180, height = 120),  # Double column PDF
  list(filetype = "pdf", width = 90, height = 120),   # Single column PDF
  list(filetype = "jpg", width = 180, height = 120),  # Double column JPEG
  list(filetype = "jpg", width = 90, height = 120)    # Single column JPEG
)

# Save the plot with all format specifications
saved_files <- ggsave(
  filename = "figure1", 
  plot = p, 
  device = figure_output_formats,
  units = "mm"
)

cat("Created files:\n")
for (file in saved_files) {
  cat("  -", file, "\n")
}

# Example 2: Using string dimensions (as shown in user's example)
# ================================================================
cat("\nExample 2: String dimensions (automatically converted)\n")
cat("-------------------------------------------------------\n")

formats_with_strings <- list(
  list(filetype = "png", width = "180", height = "120"),  # Strings will be converted
  list(filetype = "png", width = "90", height = "120")
)

saved_files2 <- ggsave(
  filename = "figure2",
  plot = p,
  device = formats_with_strings,
  units = "mm"
)

cat("Created files:\n")
for (file in saved_files2) {
  cat("  -", file, "\n")
}

# Example 3: Mixed specifications (some with dimensions, some without)
# ====================================================================
cat("\nExample 3: Mixed specifications\n")
cat("--------------------------------\n")

mixed_formats <- list(
  list(filetype = "png", width = 200, height = 150),     # With dimensions
  list(filetype = "pdf"),                                # Default dimensions
  list(filetype = "svg", width = 100, height = 100),     # Square format
  list(filetype = "tiff", width = 300, height = 200)     # High-res TIFF
)

saved_files3 <- ggsave(
  filename = "figure3",
  plot = p,
  device = mixed_formats,
  units = "mm",
  dpi = 300  # This will be used for all formats that support it
)

cat("Created files:\n")
for (file in saved_files3) {
  cat("  -", file, "\n")
}

# Example 4: Different DPI settings for same dimensions
# ======================================================
cat("\nExample 4: Same dimensions, different DPI\n")
cat("------------------------------------------\n")

dpi_formats <- list(
  list(filetype = "png", width = 100, height = 80, dpi = 72),   # Web resolution
  list(filetype = "png", width = 100, height = 80, dpi = 150),  # Medium quality
  list(filetype = "png", width = 100, height = 80, dpi = 300)   # Print quality
)

saved_files4 <- ggsave(
  filename = "figure4",
  plot = p,
  device = dpi_formats,
  units = "mm"
)

cat("Created files:\n")
for (file in saved_files4) {
  cat("  -", file, "\n")
}
cat("Note: Files with same dimensions but different DPI are numbered\n")

# Example 5: Publication-ready outputs
# ====================================
cat("\nExample 5: Publication-ready outputs\n")
cat("-------------------------------------\n")

# Common publication formats
publication_formats <- list(
  # Nature/Science single column (89mm)
  list(filetype = "pdf", width = 89, height = 89 * 0.75),
  list(filetype = "eps", width = 89, height = 89 * 0.75),
  
  # Nature/Science double column (183mm)
  list(filetype = "pdf", width = 183, height = 183 * 0.5),
  list(filetype = "eps", width = 183, height = 183 * 0.5),
  
  # High-res PNG for presentations
  list(filetype = "png", width = 183, height = 183 * 0.75, dpi = 300),
  
  # Web version
  list(filetype = "jpg", width = 800, height = 600, units = "px")
)

saved_files5 <- ggsave(
  filename = "figure5_publication",
  plot = p,
  device = publication_formats,
  units = "mm"  # Default units (will be overridden by "px" for the web version)
)

cat("Created publication-ready files:\n")
for (file in saved_files5) {
  cat("  -", file, "\n")
}

# Example 6: Using with options for additional features
# ======================================================
cat("\nExample 6: Combined with ggsaveR options\n")
cat("-----------------------------------------\n")

# Set options for embedding data and creator info
options(
  ggsaveR.embed_data = TRUE,
  ggsaveR.creator = "Dr. Data Scientist"
)

formats_with_metadata <- list(
  list(filetype = "png", width = 150, height = 100),
  list(filetype = "pdf", width = 150, height = 100)
)

saved_files6 <- ggsave(
  filename = "figure6_with_metadata",
  plot = p,
  device = formats_with_metadata,
  units = "mm"
)

cat("Created files with embedded metadata:\n")
for (file in saved_files6) {
  cat("  -", file, "\n")
}

# Reset options
options(
  ggsaveR.embed_data = FALSE,
  ggsaveR.creator = NULL
)

cat("\n=== Demonstration complete ===\n")
cat("Check your directory for all the generated files.\n")
cat("Files are named with dimensions when specified (e.g., figure1_180x120mm.png)\n")