#' @importFrom rlang call_args
#' @importFrom ggplot2 ggsave last_plot

#' Save a ggplot with extra features
#'
#' This function wraps [ggplot2::ggsave()] to provide additional features
#' such as saving to multiple formats at once, preventing file overwrites,
#' and embedding reproducibility data into PNG files.
#'
#' The new features are controlled via [options()]:
#' * `ggsaveR.overwrite_action`: What to do if the file exists. Can be
#'   `"overwrite"` (the default), `"unique"` (create a unique filename like
#'   `plot-1.png`), or `"stop"` (throw an error).
#' * `ggsaveR.embed_data`: A logical value. If `TRUE`, reproducibility data
#'   (the ggplot object, its data, and session info) will be embedded in the
#'   PNG file. This only applies to the PNG format.
#' * `ggsaveR.creator`: A character string. If set (e.g., `"Your Name"`), this
#'   will be embedded as the author/creator in the metadata of supported file
#'   types (like PNG and PDF).
#'
#' @param filename File name to create on disk. Can have multiple extensions
#'   if the `device` argument is a vector (e.g., `filename = "myplot"` with
#'   `device = c("png", "pdf")` will create `myplot.png` and `myplot.pdf`).
#' @param plot Plot to save, defaults to the last plot displayed.
#' @param device Device to use. Can be a character vector of multiple devices,
#'   e.g., `c("png", "pdf", "svg")`, or a list of lists for more complex
#'   specifications where each sub-list defines a format and its dimensions
#'   (e.g., `list(list(filetype = "png", width = 10), list(filetype = "pdf"))`).
#'   A global `units` parameter can also be set in the list.
#' @param ... Other arguments passed on to [ggplot2::ggsave()].
#'
#' @return Invisibly returns a vector of the saved file paths.
#' @export
#' @examples
#' \dontrun{
#' library(ggplot2)
#' library(ggsaveR)
#'
#' p <- ggplot(mtcars, aes(mpg, wt)) + geom_point()
#'
#' # --- Example 1: Save to multiple formats ---
#' # Creates plot.png and plot.pdf in a temporary directory
#' f <- tempfile(pattern = "plot")
#' ggsave(filename = f, plot = p, device = c("png", "pdf"))
#'
#' # --- Example 2: Avoid overwriting ---
#' options(ggsaveR.overwrite_action = "unique")
#' f_png <- paste0(f, ".png")
#' ggsave(f_png, p) # Saves plotXXXX.png
#' ggsave(f_png, p) # Saves plotXXXX-1.png
#'
#' # --- Example 3: Embed data for reproducibility ---
#' options(ggsaveR.embed_data = TRUE)
#' f_png_data <- tempfile(pattern = "plot_with_data", fileext = ".png")
#' ggsave(f_png_data, p)
#'
#' # Retrieve the embedded data
#' embedded_info <- read_ggsaveR_data(f_png_data)
#' print(names(embedded_info))
#' # You can now replot the original object
#' # embedded_info$plot_object
#'
#' # --- Reset options to default ---
#' options(
#'   ggsaveR.overwrite_action = "overwrite",
#'   ggsaveR.embed_data = FALSE
#' )
#'
#' # --- Example 4: Embed the plot call ---
#' options(ggsaveR.embed_data = TRUE)
#' f_png_call <- tempfile(pattern = "plot_with_call", fileext = ".png")
#'
#' # The call is captured when piping or nesting
#' ggplot(iris, aes(Sepal.Length, Petal.Length)) +
#'   geom_point(aes(color = Species)) |>
#'   ggsave(filename = f_png_call)
#'
#' embedded_info <- read_ggsaveR_data(f_png_call)
#' # See the captured code
#' cat(embedded_info$plot_call)
#'
#' # --- Example 5: Add creator metadata ---
#' options(ggsaveR.creator = "Dr. G. G. Plotter")
#' f_pdf <- tempfile(pattern = "plot", fileext = ".pdf")
#' ggsave(f_pdf, p)
#' # Now open the PDF file and check its properties/metadata.
#' # You should see "Dr. G. G. Plotter" as the author.
#'
#' # Reset options
#' options(ggsaveR.creator = NULL)
#'
#' # --- Example 6: Multiple dimensions and formats ---
#' f_multi <- tempfile(pattern = "multi-dim-plot")
#' figure_formats <- list(
#'   list(filetype = "png", width = 18, height = 12),
#'   list(filetype = "png", width = 9, height = 12),
#'   list(filetype = "pdf", width = 18, height = 12),
#'   list(filetype = "jpg", width = 18, height = 12),
#'   units = "cm"
#' )
#' ggsave(f_multi, p, device = figure_formats)
#' # This will create files like:
#' # multi-dim-plot_18x12.png
#' # multi-dim-plot_9x12.png
#' # multi-dim-plot_18x12.pdf
#' # multi-dim-plot_18x12.jpg
#' }
ggsave <- function(filename, plot = last_plot(), device = NULL, ...) {

  # --- Capture the plot argument expression ---
  plot_arg_expr <- rlang::call_args(match.call())$plot
  plot_call_str <- paste(deparse(plot_arg_expr), collapse = "\n")

  # --- 1. Get options ---
  overwrite_action <- getOption("ggsaveR.overwrite_action", "overwrite")
  embed_data <- getOption("ggsaveR.embed_data", FALSE)
  creator <- getOption("ggsaveR.creator", NULL)

  # --- Prepare arguments for the underlying save calls ---
  ggsave_args <- list(...)
  if (!is.null(creator) && !("author" %in% names(ggsave_args))) {
    ggsave_args$author <- creator
  }

  # --- 2. Handle multiple devices/dimensions ---
  if (is.null(device)) {
    device <- tolower(tools::file_ext(filename))
    if (device == "") {
      stop("Cannot determine device from filename with no extension.", call. = FALSE)
    }
  }

  base_filename <- tools::file_path_sans_ext(filename)
  saved_files <- c()

  is_format_list <- is.list(device) && any(sapply(device, is.list))

  if (is_format_list) {
    # --- Advanced format handling (list of lists) ---
    global_settings <- device[!sapply(device, is.list)]
    for (setting_name in names(global_settings)) {
      if (!(setting_name %in% names(ggsave_args))) {
        ggsave_args[[setting_name]] <- global_settings[[setting_name]]
      }
    }

    format_specs <- device[sapply(device, is.list)]

    for (spec in format_specs) {
      dev <- spec$filetype
      if (is.null(dev)) {
        warning("A format specification is missing a 'filetype'. Skipping.")
        next
      }

      current_ggsave_args <- ggsave_args
      if (!is.null(spec$width)) current_ggsave_args$width <- as.numeric(spec$width)
      if (!is.null(spec$height)) current_ggsave_args$height <- as.numeric(spec$height)
      if (!is.null(spec$units)) current_ggsave_args$units <- spec$units

      dim_suffix <- ""
      if (!is.null(current_ggsave_args$width) && !is.null(current_ggsave_args$height)) {
        dim_suffix <- paste0("_", current_ggsave_args$width, "x", current_ggsave_args$height)
      }

      current_filename <- paste0(base_filename, dim_suffix, ".", dev)

      if (file.exists(current_filename)) {
        if (overwrite_action == "stop") {
          stop("File '", current_filename, "' already exists.", call. = FALSE)
        } else if (overwrite_action == "unique") {
          current_filename <- unique_filename(current_filename)
        }
      }

      is_png <- tolower(dev) %in% c("png")
      if (is_png && embed_data) {
        do.call(
          save_png_with_data,
          c(list(filename = current_filename, plot = plot,
                 plot_call_str = plot_call_str, creator = creator),
            current_ggsave_args)
        )
      } else {
        do.call(
          ggplot2::ggsave,
          c(list(filename = current_filename, plot = plot, device = dev),
            current_ggsave_args)
        )
      }
      saved_files <- c(saved_files, current_filename)
    }
  } else {
    # --- Simple format handling (character vector) ---
    devices <- device
    saved_files <- character(length(devices))

    for (i in seq_along(devices)) {
      dev <- devices[i]
      current_filename <- paste0(base_filename, ".", dev)

      if (file.exists(current_filename)) {
        if (overwrite_action == "stop") {
          stop("File '", current_filename, "' already exists.", call. = FALSE)
        } else if (overwrite_action == "unique") {
          current_filename <- unique_filename(current_filename)
        }
      }

      is_png <- tolower(dev) %in% c("png")
      if (is_png && embed_data) {
        do.call(
          save_png_with_data,
          c(list(filename = current_filename, plot = plot,
                 plot_call_str = plot_call_str, creator = creator),
            ggsave_args)
        )
      } else {
        do.call(
          ggplot2::ggsave,
          c(list(filename = current_filename, plot = plot, device = dev),
            ggsave_args)
        )
      }
      saved_files[i] <- current_filename
    }
  }

  invisible(saved_files)
}
