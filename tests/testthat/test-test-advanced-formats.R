test_that("prepare_device_formats parses advanced device specification", {
  formats <- list(
    list(filetype = "png", width = "100", height = "200"),
    list(filetype = "jpg", width = 150),
    units = "mm"
  )

  specs <- ggsaveR:::prepare_device_formats(formats, list())

  expect_length(specs, 2)

  expect_equal(specs[[1]]$device, "png")
  expect_equal(specs[[1]]$extension, "png")
  expect_equal(specs[[1]]$args$width, 100)
  expect_equal(specs[[1]]$args$height, 200)
  expect_equal(specs[[1]]$args$units, "mm")

  expect_equal(specs[[2]]$device, "jpeg")
  expect_equal(specs[[2]]$extension, "jpg")
  expect_equal(specs[[2]]$args$width, 150)
  expect_equal(specs[[2]]$args$units, "mm")
})


test_that("ggsave handles multi-format multi-dimension specifications", {
  withr::local_dir(tempdir())

  records <- list()

  mock_ggsave <- function(filename, plot, device, ...) {
    dir.create(dirname(filename), showWarnings = FALSE, recursive = TRUE)
    file.create(filename)
    records <<- append(records, list(list(
      filename = filename,
      device = device,
      args = list(...)
    )))
    invisible(filename)
  }

  testthat::local_mocked_bindings(
    ggsave = mock_ggsave,
    .package = "ggplot2"
  )

  formats <- list(
    list(filetype = "png", width = "180", height = "120"),
    list(filetype = "pdf", width = 90, height = 120, units = "mm"),
    list(filetype = "jpg", width = 180, height = "120"),
    list(filetype = "eps", width = 90, height = 120),
    list(filetype = "tiff", width = 120, height = 120),
    units = "mm"
  )

  saved_files <- ggsave("complex_format_plot", p, device = formats)

  expect_setequal(
    basename(saved_files),
    c("complex_format_plot.png", "complex_format_plot.pdf",
      "complex_format_plot.jpg", "complex_format_plot.eps",
      "complex_format_plot.tiff")
  )

  expect_true(all(file.exists(saved_files)))

  expect_equal(length(records), 5)

  expect_equal(records[[1]]$device, "png")
  expect_equal(records[[1]]$args$width, 180)
  expect_equal(records[[1]]$args$height, 120)
  expect_equal(records[[1]]$args$units, "mm")

  expect_equal(records[[2]]$device, "pdf")
  expect_equal(records[[2]]$args$width, 90)
  expect_equal(records[[2]]$args$height, 120)
  expect_equal(records[[2]]$args$units, "mm")

  expect_equal(records[[3]]$device, "jpeg")
  expect_equal(records[[3]]$args$width, 180)
  expect_equal(records[[3]]$args$height, 120)
  expect_equal(records[[3]]$args$units, "mm")

  expect_equal(records[[4]]$device, "eps")
  expect_equal(records[[4]]$args$width, 90)
  expect_equal(records[[4]]$args$height, 120)
  expect_equal(records[[4]]$args$units, "mm")

  expect_equal(records[[5]]$device, "tiff")
  expect_equal(records[[5]]$args$width, 120)
  expect_equal(records[[5]]$args$height, 120)
  expect_equal(records[[5]]$args$units, "mm")
})
