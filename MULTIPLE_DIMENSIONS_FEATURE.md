# Multiple Dimensions Feature for ggsaveR

## Overview

The ggsaveR package now supports saving plots in multiple formats with different dimensions in a single function call. This feature is particularly useful for academic publishing where figures need to be provided in multiple formats and sizes.

## Basic Usage

Instead of just passing a character vector of formats, you can now pass a list of format specifications:

```r
library(ggplot2)
library(ggsaveR)

p <- ggplot(mtcars, aes(mpg, wt)) + geom_point()

# Define format specifications with dimensions
figure_output_formats <- list(
  list(filetype = "png", width = 180, height = 120),
  list(filetype = "png", width = 90, height = 120),
  list(filetype = "pdf", width = 180, height = 120),
  list(filetype = "pdf", width = 90, height = 120),
  list(filetype = "jpg", width = 180, height = 120),
  list(filetype = "jpg", width = 90, height = 120)
)

# Save with all specifications
ggsave(
  filename = "myplot",
  plot = p,
  device = figure_output_formats,
  units = "mm"
)
```

This will create files with dimensions in their names:
- `myplot_180x120mm.png`
- `myplot_90x120mm.png`
- `myplot_180x120mm.pdf`
- `myplot_90x120mm.pdf`
- `myplot_180x120mm.jpg`
- `myplot_90x120mm.jpg`

## Features

### 1. Flexible Format Specifications

Each format specification can include:
- `filetype`: Required. The output format (png, pdf, jpg, jpeg, tiff, tif, eps, svg, etc.)
- `width`: Optional. Width of the output
- `height`: Optional. Height of the output
- `units`: Optional. Units for width/height (overrides the global units parameter)
- Any other parameter accepted by `ggplot2::ggsave()` (e.g., `dpi`, `bg`, etc.)

### 2. String Dimensions

Width and height can be specified as strings (they will be automatically converted):

```r
formats <- list(
  list(filetype = "png", width = "180", height = "120")
)
```

### 3. Mixed Specifications

You can mix formats with and without dimensions:

```r
formats <- list(
  list(filetype = "png", width = 200, height = 150),  # With dimensions
  list(filetype = "pdf"),                             # Default dimensions
  list(filetype = "svg", width = 100, height = 100)   # Square format
)
```

### 4. Format-Specific Parameters

Different parameters can be specified for each format:

```r
formats <- list(
  list(filetype = "png", width = 100, height = 80, dpi = 72),   # Web resolution
  list(filetype = "png", width = 100, height = 80, dpi = 300),  # Print quality
  list(filetype = "pdf", width = 100, height = 80, useDingbats = FALSE)
)
```

### 5. Automatic File Naming

- Files with dimensions get those dimensions in the filename (e.g., `plot_180x120mm.png`)
- Files without dimensions use the base filename (e.g., `plot.pdf`)
- Multiple files with the same format and dimensions are numbered (e.g., `plot_100x100mm_1.png`, `plot_100x100mm_2.png`)

### 6. Backward Compatibility

The original character vector syntax still works:

```r
ggsave("myplot", p, device = c("png", "pdf"))
```

## Supported Formats

The following formats are supported with proper device mapping:
- **PNG**: `"png"`
- **PDF**: `"pdf"`
- **JPEG**: `"jpg"`, `"jpeg"`
- **TIFF**: `"tiff"`, `"tif"`
- **EPS**: `"eps"` (requires postscript device)
- **SVG**: `"svg"`
- Other formats supported by ggplot2

## Common Use Cases

### Academic Publishing

Different journals require different figure dimensions:

```r
# Single and double column figures for Nature/Science
nature_formats <- list(
  list(filetype = "pdf", width = 89, height = 67),   # Single column
  list(filetype = "pdf", width = 183, height = 92),  # Double column
  list(filetype = "eps", width = 89, height = 67),   # EPS versions
  list(filetype = "eps", width = 183, height = 92)
)
```

### Web and Print

Generate versions for different media:

```r
media_formats <- list(
  list(filetype = "png", width = 800, height = 600, units = "px", dpi = 72),   # Web
  list(filetype = "png", width = 8, height = 6, units = "in", dpi = 300),      # Print
  list(filetype = "svg", width = 800, height = 600, units = "px")              # Vector for web
)
```

### Presentation Slides

Different aspect ratios for different presentation formats:

```r
slide_formats <- list(
  list(filetype = "png", width = 1920, height = 1080, units = "px"),  # 16:9 HD
  list(filetype = "png", width = 1024, height = 768, units = "px"),   # 4:3 Standard
  list(filetype = "pdf", width = 10, height = 7.5, units = "in")      # PDF backup
)
```

## Technical Details

### Implementation

The feature is implemented through:

1. **`parse_format_specs()`**: Normalizes device specifications into a consistent format
2. **`generate_format_filename()`**: Creates appropriate filenames based on dimensions
3. **Modified `ggsave()`**: Iterates through specifications and saves each format

### File Naming Convention

Files are named according to the pattern:
```
<base_filename>[_<width>x<height><units>][_<index>].<extension>
```

Where:
- `base_filename`: The filename provided to ggsave (without extension)
- `width` and `height`: Dimensions if specified
- `units`: Units if dimensions are specified
- `index`: Added when multiple files have the same format and dimensions
- `extension`: The file format

## Testing

The package includes comprehensive tests for:
- Multiple dimensions handling
- Format aliases (jpg/jpeg, tif/tiff)
- String to numeric conversion
- Mixed specifications
- Duplicate handling
- Additional parameters (dpi, etc.)

Run tests with:
```r
devtools::test(filter = "multiple")
```

## Notes

- The EXIF functionality mentioned is not implemented as it would require additional dependencies
- EPS format may not be available on all systems
- File dimensions in the name make it easy to identify files for specific use cases