test_that("ggsave supports multiple dimensions and formats via a list", {
  withr::local_dir(tempdir())
  
  base_filename <- "multi_dim_plot"
  
  figure_formats <- list(
    list(filetype = "png", width = 180, height = 120),
    list(filetype = "png", width = 90, height = 120),
    list(filetype = "pdf", width = 180, height = 120),
    list(filetype = "jpg", width = 90, height = 120),
    units = "mm"
  )
  
  # Create a dummy plot object
  p <- ggplot2::ggplot(data.frame(x = 1, y = 1), ggplot2::aes(x, y)) + ggplot2::geom_point()
  
  saved_files <- ggsave(base_filename, p, device = figure_formats)
  
  # Check that all expected files were created
  expected_files <- c(
    "multi_dim_plot_180x120.png",
    "multi_dim_plot_90x120.png",
    "multi_dim_plot_180x120.pdf",
    "multi_dim_plot_90x120.jpg"
  )
  
  expect_true(all(file.exists(expected_files)))
  
  # Check that the function returns the paths of the created files
  expect_equal(sort(saved_files), sort(expected_files))
  
  # Clean up the created files
  file.remove(expected_files)
})

test_that("ggsave handles jpg, eps, and tiff file types", {
  withr::local_dir(tempdir())
  
  base_filename <- "other_formats_plot"
  
  figure_formats <- list(
    list(filetype = "jpg", width = 10, height = 8),
    list(filetype = "eps", width = 10, height = 8),
    list(filetype = "tiff", width = 10, height = 8),
    units = "cm"
  )
  
  p <- ggplot2::ggplot(data.frame(x = 1, y = 1), ggplot2::aes(x, y)) + ggplot2::geom_point()
  
  saved_files <- ggsave(base_filename, p, device = figure_formats)
  
  expected_files <- c(
    "other_formats_plot_10x8.jpg",
    "other_formats_plot_10x8.eps",
    "other_formats_plot_10x8.tiff"
  )
  
  expect_true(all(file.exists(expected_files)))
  expect_equal(sort(saved_files), sort(expected_files))
  
  file.remove(expected_files)
})