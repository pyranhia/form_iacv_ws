# =============================================================================
# jour_2_atelier_4_mlflow_runs.R : enregistrer et comparer deux entraînements
# =============================================================================
# Script à compléter : préparer ce qu'on enregistre (empreinte, splits
# réduits, sorties), enregistrer les deux runs de référence dans MLflow, puis
# les comparer. Travaille l'objectif 4 de la formation (MLflow).
#
# Données : l'extrait de FishTrack23 copié dans data/ au jour 1, la table de
# métadonnées du jour 1, et les sorties des deux entraînements de référence
# (YOLO v9 s, VIAME 0.23.6, 10 époques au plus). Dawkins et al., WACV 2024,
# CC BY 4.0.
# =============================================================================

library(tidyverse)
library(here)
library(mlflow)
library(seal)

# Un sous-dossier par split, avec trained_model.zip et lists/. Les zips se
# téléchargent avant l'atelier : voir runs_reference/README.md.
ref_dir <- here("runs_reference")

# ---- 1. Les deux splits du bloc 1 --------------------------------------------
# Mêmes appels qu'au bloc 1 : sans tirage, on retrouve les mêmes splits.
data_dir <- here("data", "fishtrack23")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
csv_files <- csv_files[!str_detect(csv_files, "SEFSC-SeaMap-761901310-Cam2-1")]

x <- read_viame_csv(csv_files)

meta <- read_csv(
  here("data", "fishtrack23_metadata.csv"),
  col_types = cols(.default = col_character())
)
det <- join_metadata(x$detections, meta)

clusters <- build_clusters(det)
det <- det |>
  left_join(clusters, by = c("video", "track_id"))

seed <- 1
split_station <- make_split(
  det,
  split_unit = "station",
  prop_test = 0,
  test_units = "761901310",
  val_units = "June-SpiderBlocks",
  seed = seed
)
split_nested <- make_split(
  det,
  split_unit = c("vessel", "station"),
  prop_test = 0,
  test_units = "IFREMER-Trawl",
  val_units = "761901310",
  seed = seed
)

# ---- 2. L'empreinte d'un dossier ---------------------------------------------
# Code fourni.
# Une copie du dossier des annotations, vidée d'abord pour que le script se
# relance
copy_dir <- here("data", "fishtrack23_copie")
unlink(copy_dir, recursive = TRUE)
dir.create(copy_dir)
file.copy(list.files(data_dir, full.names = TRUE), copy_dir, recursive = TRUE)

# Même contenu ailleurs : même empreinte
dataset_fingerprint(data_dir)
dataset_fingerprint(copy_dir)

# Une ligne retirée d'un seul CSV de la copie : l'empreinte change
one_csv <- list.files(
  copy_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)[1]
lines <- read_lines(one_csv)
write_lines(lines[-length(lines)], one_csv)
dataset_fingerprint(copy_dir)

# ---- 3. Le split tel que VIAME l'a reçu --------------------------------------
# Code fourni.
# Les images d'un dossier de listes : une ligne par image, avec son côté,
# sa vidéo et le nom de l'image
read_list_images <- function(lists_dir) {
  c("train", "validation", "test") |>
    set_names() |>
    map(\(side) read_lines(file.path(lists_dir, str_c(side, "_list.txt")))) |>
    enframe(name = "side", value = "path") |>
    unnest(path) |>
    mutate(
      video = basename(dirname(path)),
      image_id = basename(path)
    ) |>
    select(-path)
}

images_station <- read_list_images(file.path(ref_dir, "station", "lists"))
images_nested <- read_list_images(file.path(ref_dir, "nested", "lists"))

# Dans chaque split, les détections des images données à VIAME, du même côté
split_station_viame <- split_station |>
  mutate(image_id = sprintf("frame%06d.jpg", frame_id + 1)) |>
  semi_join(images_station, by = c("side", "video", "image_id"))
split_nested_viame <- split_nested |>
  mutate(image_id = sprintf("frame%06d.jpg", frame_id + 1)) |>
  semi_join(images_nested, by = c("side", "video", "image_id"))

split_station_viame |>
  count(side)

# ---- 4. Les sorties des deux entraînements -----------------------------------
# Code fourni.
# Dézippe la sortie d'un split à côté de son zip et rend le chemin du dossier
unzip_run <- function(split_name) {
  out_dir <- file.path(ref_dir, split_name, "trained_model")
  unzip(file.path(ref_dir, split_name, "trained_model.zip"), exdir = out_dir)
  out_dir
}

out_station <- unzip_run("station")
out_nested <- unzip_run("nested")

# Métriques du test
metrics_station <- jsonlite::read_json(
  file.path(out_station, "model_evaluation", "test", "metrics.json")
)
metrics_nested <- jsonlite::read_json(
  file.path(out_nested, "model_evaluation", "test", "metrics.json")
)
metrics_station[c("ap50", "f1_score")]
metrics_nested[c("ap50", "f1_score")]

# Empreinte des listes de chaque split
fp_station <- dataset_fingerprint(file.path(ref_dir, "station", "lists"))
fp_nested <- dataset_fingerprint(file.path(ref_dir, "nested", "lists"))

# ---- 5. Le run du split par station ------------------------------------------
# Code fourni.
experiment <- "iacv_fishtrack23"

run_station <- log_viame_run(
  name = "station_yolo_mini",
  output_dir = out_station,
  fingerprint = fp_station,
  experiment = experiment,
  split = split_station_viame,
  split_unit = "station",
  seed = seed,
  detector = "mit_yolo",
  viame_version = "0.23.6",
  config = "train_detector_mit_yolo_v9_s_640.conf",
  note = "Split par station : test sur la station 761901310.",
  params = list(max_epochs = 10),
  metrics = list(
    test_ap50 = metrics_station$ap50,
    test_f1_score = metrics_station$f1_score
  ),
  tags = list(statut = "reference")
)

# L'adresse du run dans l'interface
experiment_id <- mlflow_get_experiment(name = experiment)$experiment_id
str_c(
  Sys.getenv("MLFLOW_TRACKING_URI"),
  "/#/experiments/",
  experiment_id,
  "/runs/",
  run_station
)

# Pour aller plus loin : log_viame_run, seal:::read_model_card,
# seal:::read_train_info

# ---- 6. Le run du split emboîté ----------------------------------------------
# run_nested : le même appel, avec ce qui change pour le split emboîté. Puis
# son adresse dans l'interface.
# <Votre code ici>

# ---- 7. Comparer les deux runs -----------------------------------------------
# L'adresse de l'expérience dans l'interface
str_c(Sys.getenv("MLFLOW_TRACKING_URI"), "/#/experiments/", experiment_id)

# Puis dans l'interface : les deux runs cochés, Compare, puis Show diff only.

# ---- 8. Bilan ----------------------------------------------------------------
# Ce qui va en paramètre, en métrique, en tag et en artefact, et pourquoi
# relancer le script n'enregistre pas deux fois le même run.
# <Votre code ici>
