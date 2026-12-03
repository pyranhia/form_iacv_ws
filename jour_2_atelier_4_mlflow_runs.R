# =============================================================================
# jour_2_atelier_4_mlflow_runs.R : enregistrer et comparer deux entraînements
# À rendre : une fois complété, déposez ce script dans la boîte kDrive IACV.
# =============================================================================
# Script à compléter : préparer ce qu'on enregistre (empreinte, splits
# réduits, sorties), enregistrer les deux runs de référence dans MLflow, puis
# les comparer. Trace de l'objectif 4 de la formation (MLflow).
#
# Données : l'extrait de FishTrack23 copié dans data/ au jour 1, la table de
# métadonnées du jour 1, et les sorties des deux entraînements de référence
# (YOLO v9 s, VIAME 0.23.6, 10 époques au plus). Dawkins et al., WACV 2024,
# CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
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
# Copie des annotations, vidée d'abord pour que le script se relance
# <Votre code ici>

# Même contenu ailleurs : même empreinte
# <Votre code ici>

# Une ligne retirée d'un seul CSV : l'empreinte change
# <Votre code ici>

# ---- 3. Le split tel que VIAME l'a reçu --------------------------------------
# Les images d'un dossier de listes : une ligne par image, avec son côté,
# sa vidéo et le nom de l'image. Code fourni.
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
count(images_station, side)
count(images_nested, side)

# Les détections des images des listes, du même côté
# <Votre code ici>

# Chaque image annotée d'une liste est retrouvée dans le split
annotated_station <- images_station |>
  semi_join(
    mutate(split_station, image_id = sprintf("frame%06d.jpg", frame_id + 1)),
    by = c("video", "image_id")
  )
expect_equal(
  nrow(distinct(split_station_viame, side, video, image_id)),
  nrow(annotated_station)
)

# ---- 4. Les sorties des deux entraînements -----------------------------------
# Dézippe la sortie d'un split à côté de son zip et rend le chemin du dossier.
# Code fourni.
unzip_run <- function(split_name) {
  out_dir <- file.path(ref_dir, split_name, "trained_model")
  unzip(file.path(ref_dir, split_name, "trained_model.zip"), exdir = out_dir)
  out_dir
}
# out_station et out_nested : les sorties dézippées, puis les fichiers de
# out_station.
# <Votre code ici>

# ap50 et F1 de l'évaluation finale sur le test
# <Votre code ici>

# L'empreinte des listes données à VIAME
# <Votre code ici>

# ---- 5. Le premier run, à la main --------------------------------------------
# Ce qui va en paramètre, en métrique, en tag et en artefact, et pourquoi, en
# commentaire. Puis l'expérience iacv_fishtrack23 et son identifiant.
# <Votre code ici>

# Effectifs de chaque côté : détections et stations
# <Votre code ici>

# Pas de doublon : on n'enregistre que si aucun run de ce nom n'existe
# <Votre code ici>

# Le run station_yolo_mini, avec les fonctions mlflow_*, s'il n'existe pas.
# <Votre code ici>

# ---- 6. Le second run, avec log_viame_run() ----------------------------------
# Le run nested_yolo_mini avec log_viame_run(), avec le même garde-fou.
# <Votre code ici>

# Pour aller plus loin : log_viame_run, seal:::read_model_card,
# seal:::read_train_info

# ---- 7. Comparer les deux runs -----------------------------------------------
# Les paramètres côte à côte, un run par colonne
# <Votre code ici>

# Mêmes clés, en dehors des lectures bonus card_*
# <Votre code ici>

# Les métriques des deux runs
runs |>
  select(run_name, metrics) |>
  unnest(metrics) |>
  select(run_name, key, value)

# Puis dans l'interface : les deux runs cochés, puis Compare.

# ---- 8. Bilan ----------------------------------------------------------------
# Ce qui va en paramètre, en métrique, en tag et en artefact, et comment le
# script n'enregistre pas deux fois le même run.
# <Votre code ici>
