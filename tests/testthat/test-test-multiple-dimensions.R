test_that("ggsave can save with multiple dimensions", {
  withr::local_dir(tempdir())
  
  base_filename <- "multi_dim_plot"
  
  # Define format specifications with different dimensions
  formats <- list(
    list(filetype = "png", width = 180, height = 120),
    list(filetype = "png", width = 90, height = 120),
    list(filetype = "pdf", width = 180, height = 120),
    list(filetype = "pdf", width = 90, height = 120)
  )
  
  saved_files <- ggsave(base_filename, p, device = formats, units = "mm")
  
  # Check that all files were created with correct names
  expected_files <- c(
    "multi_dim_plot_180x120mm.png",
    "multi_dim_plot_90x120mm.png",
    "multi_dim_plot_180x120mm.pdf",
    "multi_dim_plot_90x120mm.pdf"
  )
  
  for (file in expected_files) {
    expect_true(file.exists(file), info = paste("File", file, "should exist"))
  }
  
  # Check that the function returns the correct paths
  expect_equal(sort(saved_files), sort(expected_files))
  
  # Clean up
  unlink(expected_files)
})

test_that("ggsave handles JPEG, TIFF, and EPS formats", {
  withr::local_dir(tempdir())
  
  base_filename <- "format_test_plot"
  
  # Test different format names and aliases
  formats <- list(
    list(filetype = "jpg", width = 100, height = 80),
    list(filetype = "jpeg", width = 100, height = 80),
    list(filetype = "tiff", width = 100, height = 80),
    list(filetype = "tif", width = 100, height = 80)
  )
  
  # Note: EPS might not be available on all systems, so we test it separately
  saved_files <- ggsave(base_filename, p, device = formats, units = "mm")
  
  expected_files <- c(
    "format_test_plot_100x80mm.jpg",
    "format_test_plot_100x80mm.jpeg",
    "format_test_plot_100x80mm.tiff",
    "format_test_plot_100x80mm.tif"
  )
  
  for (i in seq_along(expected_files)) {
    expect_true(file.exists(expected_files[i]), 
                info = paste("File", expected_files[i], "should exist"))
  }
  
  # Clean up
  unlink(expected_files)
  
  # Test EPS separately as it might require additional setup
  tryCatch({
    eps_format <- list(list(filetype = "eps", width = 100, height = 80))
    saved_eps <- ggsave("test_eps", p, device = eps_format, units = "mm")
    expect_true(file.exists("test_eps_100x80mm.eps"))
    unlink("test_eps_100x80mm.eps")
  }, error = function(e) {
    skip("EPS device not available")
  })
})

test_that("ggsave handles mixed character and list device specifications", {
  withr::local_dir(tempdir())
  
  base_filename <- "mixed_spec_plot"
  
  # Mix of simple string devices and complex specifications
  # This should work when passed as a list
  formats <- list(
    list(filetype = "png", width = 200, height = 150),
    list(filetype = "pdf"),  # No dimensions specified
    list(filetype = "svg", width = 100, height = 100)
  )
  
  saved_files <- ggsave(base_filename, p, device = formats, units = "mm")
  
  expected_files <- c(
    "mixed_spec_plot_200x150mm.png",
    "mixed_spec_plot.pdf",  # No dimensions in filename
    "mixed_spec_plot_100x100mm.svg"
  )
  
  for (file in expected_files) {
    expect_true(file.exists(file), info = paste("File", file, "should exist"))
  }
  
  # Clean up
  unlink(expected_files)
})

test_that("ggsave handles units correctly in format specifications", {
  withr::local_dir(tempdir())
  
  base_filename <- "units_test_plot"
  
  # Test with different units
  formats_mm <- list(
    list(filetype = "png", width = 180, height = 120)
  )
  
  formats_in <- list(
    list(filetype = "png", width = 7, height = 5, units = "in")
  )
  
  # Save with mm units (default)
  saved_mm <- ggsave(paste0(base_filename, "_mm"), p, device = formats_mm, units = "mm")
  expect_true(file.exists("units_test_plot_mm_180x120mm.png"))
  
  # Save with inches
  saved_in <- ggsave(paste0(base_filename, "_in"), p, device = formats_in)
  expect_true(file.exists("units_test_plot_in_7x5in.png"))
  
  # Clean up
  unlink(c("units_test_plot_mm_180x120mm.png", "units_test_plot_in_7x5in.png"))
})

test_that("ggsave generates unique names for same format with different dimensions", {
  withr::local_dir(tempdir())
  
  base_filename <- "same_format_plot"
  
  # Multiple PNGs with different dimensions
  formats <- list(
    list(filetype = "png", width = 100, height = 100),
    list(filetype = "png", width = 200, height = 100),
    list(filetype = "png", width = 100, height = 200)
  )
  
  saved_files <- ggsave(base_filename, p, device = formats, units = "mm")
  
  # All files should have unique names
  expect_equal(length(saved_files), 3)
  expect_equal(length(unique(saved_files)), 3)
  
  # Check specific files exist
  expected_files <- c(
    "same_format_plot_100x100mm.png",
    "same_format_plot_200x100mm.png",
    "same_format_plot_100x200mm.png"
  )
  
  for (file in expected_files) {
    expect_true(file.exists(file), info = paste("File", file, "should exist"))
  }
  
  # Clean up
  unlink(expected_files)
})

test_that("ggsave handles format specifications with additional parameters", {
  withr::local_dir(tempdir())
  
  base_filename <- "params_test_plot"
  
  # Format specifications with additional parameters
  formats <- list(
    list(filetype = "png", width = 100, height = 100, dpi = 150),
    list(filetype = "png", width = 100, height = 100, dpi = 300),
    list(filetype = "pdf", width = 100, height = 100, useDingbats = FALSE)
  )
  
  # This should work without errors
  expect_no_error(
    saved_files <- ggsave(base_filename, p, device = formats, units = "mm")
  )
  
  # Files should be created
  expect_true(file.exists("params_test_plot_100x100mm_1.png"))
  expect_true(file.exists("params_test_plot_100x100mm_2.png"))
  expect_true(file.exists("params_test_plot_100x100mm.pdf"))
  
  # Clean up
  unlink(c("params_test_plot_100x100mm_1.png", 
           "params_test_plot_100x100mm_2.png",
           "params_test_plot_100x100mm.pdf"))
})

test_that("ggsave validates format specifications", {
  withr::local_dir(tempdir())
  
  # Missing filetype should error
  bad_formats <- list(
    list(width = 100, height = 100)  # No filetype
  )
  
  expect_error(
    ggsave("test", p, device = bad_formats),
    "filetype"
  )
  
  # Invalid device type should error
  expect_error(
    ggsave("test", p, device = 123),
    "character vector or a list"
  )
})

test_that("ggsave handles string width and height in format specs", {
  withr::local_dir(tempdir())
  
  base_filename <- "string_dims_plot"
  
  # Format specifications with string dimensions (as shown in user example)
  formats <- list(
    list(filetype = "png", width = "180", height = "120")
  )
  
  saved_files <- ggsave(base_filename, p, device = formats, units = "mm")
  
  expect_true(file.exists("string_dims_plot_180x120mm.png"))
  
  # Clean up
  unlink("string_dims_plot_180x120mm.png")
})

test_that("parse_format_specs works correctly", {
  # Test with character vector
  specs <- parse_format_specs(c("png", "pdf"))
  expect_equal(length(specs), 2)
  expect_equal(specs[[1]]$filetype, "png")
  expect_equal(specs[[2]]$filetype, "pdf")
  
  # Test with list format
  input_specs <- list(
    list(filetype = "png", width = 100, height = 80),
    list(filetype = "pdf")
  )
  specs <- parse_format_specs(input_specs, default_units = "mm")
  expect_equal(specs[[1]]$width, 100)
  expect_equal(specs[[1]]$height, 80)
  expect_equal(specs[[1]]$units, "mm")
  expect_null(specs[[2]]$width)
  
  # Test with string dimensions
  input_specs <- list(
    list(filetype = "png", width = "100", height = "80")
  )
  specs <- parse_format_specs(input_specs)
  expect_equal(specs[[1]]$width, 100)
  expect_equal(specs[[1]]$height, 80)
  
  # Test with defaults from ...
  specs <- parse_format_specs("png", default_units = "in", dpi = 300)
  expect_equal(specs[[1]]$dpi, 300)
})

test_that("generate_format_filename works correctly", {
  # Test with dimensions
  spec <- list(filetype = "png", width = 100, height = 80, units = "mm")
  filename <- generate_format_filename("base", spec)
  expect_equal(filename, "base_100x80mm.png")
  
  # Test without dimensions
  spec <- list(filetype = "pdf")
  filename <- generate_format_filename("base", spec)
  expect_equal(filename, "base.pdf")
  
  # Test with index (for duplicates)
  spec <- list(filetype = "png")
  filename <- generate_format_filename("base", spec, index = 2)
  expect_equal(filename, "base_2.png")
  
  # Test with dimensions but no units
  spec <- list(filetype = "png", width = 100, height = 80)
  filename <- generate_format_filename("base", spec)
  expect_equal(filename, "base_100x80.png")
})