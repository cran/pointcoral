## ----setup, include=FALSE-----------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  fig.width = 7,
  fig.height = 4,
  dpi = 110,
  fig.align = "center"
)

## ----load---------------------------------------------------------------------
library(pointcoral)
example_dir <- system.file("extdata", package = "pointcoral")

## ----import-------------------------------------------------------------------
points_raw <- read_cpce_folder(
  example_dir,
  image_root = example_dir,
  recursive = FALSE
)
nrow(points_raw)

knitr::kable(head(points_raw[c(
  "image_id", "site", "depth_m", "point_id", "cpce_x", "cpce_y", "x_px", "y_px", "raw_label"
)], 5))

## ----metadata-----------------------------------------------------------------
points_raw <- add_image_metadata(
  points_raw,
  pattern = "^(.*)-([0-9]+)$",
  fields = c("transect", "frame")
)
unique(points_raw[c("image_id", "site", "transect")])

## ----metadata-table, eval=FALSE-----------------------------------------------
# points_raw <- add_image_metadata(points_raw, metadata = "image_metadata.csv")

## ----validate-----------------------------------------------------------------
validate_points(points_raw)

## ----overlay, out.width="100%", fig.alt="Photoquadrat with numbered CPCe points and their labels drawn on top."----
one_image <- points_raw[points_raw$image_id == "H_211_E_U-1", ]
plot_points_on_image(
  one_image$image_path[1], one_image,
  label_col = "raw_label", point_size = 6
)

## ----crosswalk----------------------------------------------------------------
crosswalk <- read_label_crosswalk(
  file.path(example_dir, "pointcoral_example_crosswalk.csv")
)
check_crosswalk(points_raw, crosswalk) |> dplyr::count(issue_type)

points <- standardize_labels(points_raw, crosswalk)
knitr::kable(head(points[c("raw_label", "full_label", "major_category", "class_id")], 5))

## ----images-------------------------------------------------------------------
image_cover <- summarize_images(points, class_col = "major_category")
knitr::kable(head(image_cover, 6), digits = 1)

## ----sites--------------------------------------------------------------------
site_cover <- summarize_sites(points, class_col = "major_category")
cols <- c("site", "major_category", "n_units", "percent", "se_percent")
knitr::kable(head(site_cover[cols], 6), digits = 1)

## ----split--------------------------------------------------------------------
points_split <- split_ml_points(
  points,
  split_by = "transect",
  train = 0.5, val = 0, test = 0.5,
  seed = 10
)
ml_points <- make_ml_points(points_split, class_col = "ml_class")
table(ml_points$split)

## ----wrapper------------------------------------------------------------------
out_dir <- tempfile("pointcoral-")
result <- run_pointcoral(
  cpce_dir = example_dir,
  image_root = example_dir,
  out_dir = out_dir,
  crosswalk_path = file.path(example_dir, "pointcoral_example_crosswalk.csv"),
  recursive = FALSE,
  make_patches = FALSE,
  make_qc = FALSE,
  metadata = unique(points_raw[c("image_id", "transect")]),
  train = 0.5, val = 0, test = 0.5
)
list.files(out_dir, recursive = TRUE)

