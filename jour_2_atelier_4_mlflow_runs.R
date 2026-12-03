# =============================================================================
# jour_2_atelier_4_mlflow_runs.R : enregistrer et comparer deux entraînements
# =============================================================================
# Script à compléter de l'exercice du jour 2, bloc 4 (objectif 4). Le script :
#   1. calcule l'empreinte d'un dossier et regarde quand elle change ;
#   2. reprend les deux splits du bloc 1, réduits aux images données à VIAME ;
#   3. ouvre les sorties des deux entraînements de référence ;
#   4. enregistre le premier (split par station) à la main, avec mlflow_* ;
#   5. enregistre le second (split emboîté) avec log_viame_run() ;
#   6. compare les deux runs, dans R puis dans l'interface.
#
# Données : l'extrait de FishTrack23 fourni avec seal. Dawkins et al.,
# WACV 2024, CC BY 4.0.
# Entraînements de référence : YOLO v9 s (VIAME 0.23.6), 10 époques au plus,
# lancés le 30/11/2026 avec des listes de validation et de test réduites à
# 50 images chacune.
# =============================================================================

library(tidyverse)
library(testthat)
library(mlflow)
library(seal)

# Dossier des entraînements de référence : un sous-dossier par split, avec
# trained_model.zip (la sortie de viame train) et lists/ (les listes données
# à viame train).
# Les deux trained_model.zip se téléchargent avant l'atelier : voir
# runs_reference/README.md.
ref_dir <- "runs_reference"

# ---- 1. Les deux splits du bloc 1 --------------------------------------------
# Mêmes données et mêmes appels qu'au bloc 1. Avec prop_test = 0 et des
# listes imposées, il n'y a pas de tirage : on retrouve les mêmes splits.
data_dir <- system.file("extdata", "fishtrack23", package = "seal")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
csv_files <- csv_files[!str_detect(csv_files, "SEFSC-SeaMap-761901310-Cam2-1")]

x <- read_viame_csv(csv_files)

meta <- x$detections |>
  distinct(video) |>
  mutate(
    vessel = str_extract(video, "^[^-]+-[^-]+"),
    station = case_when(
      vessel == "IFREMER-Trawl" ~ str_extract(video, "GP\\d+"),
      vessel == "SEFSC-SeaMap" ~ str_extract(video, "\\d{9}"),
      vessel == "CDFW-LakeCam" ~
        video |>
        str_remove("^CDFW-LakeCam-") |>
        str_remove("\\d+$")
    )
  )
det <- join_metadata(x$detections, meta)

clusters <- build_clusters(det)
det <- det |>
  left_join(clusters, by = c("video", "track_id"))

# Avertissements attendus, comme au bloc 1.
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
# Tracer le jeu de données autant que le modèle : dataset_fingerprint() donne
# une seule empreinte pour tous les fichiers d'un dossier. Essai sur une copie
# des annotations de FishTrack23, dans un dossier temporaire.
# <Votre code ici>

# Même contenu dans un autre dossier : même empreinte. Elle ne dépend pas de
# l'endroit où sont les fichiers.
# <Votre code ici>

# Une seule ligne retirée d'un seul CSV : l'empreinte change.
# <Votre code ici>
# Plus loin, l'empreinte porte sur le dossier des listes données à VIAME.

# ---- 3. Le split tel que VIAME l'a reçu --------------------------------------
# MLflow doit garder les effectifs de ce que VIAME a vraiment reçu. Les
# entraînements de référence ont un train tronqué (bloc 2), et une validation
# et un test réduits à 50 images chacun. On garde donc, dans chaque split,
# les détections des images présentes dans les listes données à VIAME.

# Les images d'un dossier de listes : une ligne par image, avec son côté,
# sa vidéo (le dossier de l'image) et le nom de l'image (image_id).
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

# Dans les splits, image_id prend le nom de l'image (frame_id = k donne
# frame{k+1}.jpg, comme au bloc 2), puis on garde les images des listes, du
# même côté.
# <Votre code ici>

# Contrôle : chaque image annotée d'une liste est retrouvée dans le split.
# Une image de liste sans détection n'a pas de ligne dans le split : on ne
# compte que les images annotées.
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
# viame train rend un seul fichier, trained_model.zip. On le dézippe dans un
# dossier temporaire : log_viame_run() lit les fichiers posés à la racine du
# dossier qu'on lui donne (fiche du modèle, configuration, modèle).
unzip_run <- function(split_name) {
  out_dir <- file.path(tempdir(), str_c(split_name, "_yolo_mini"))
  unzip(file.path(ref_dir, split_name, "trained_model.zip"), exdir = out_dir)
  out_dir
}
# out_station et out_nested : les sorties dézippées des deux splits.
# <Votre code ici>

# À la racine : la fiche du modèle, le pipeline, la configuration et le
# modèle (.ckpt). L'évaluation de VIAME est dans model_evaluation/.
# <Votre code ici>

# Les métriques de l'évaluation finale sur le test, calculées par VIAME.
# On en garde deux : la précision moyenne à 50 % de recouvrement (ap50) et
# le F1.
# <Votre code ici>

# L'empreinte des listes données à VIAME : deux runs de même empreinte ont
# été entraînés sur les mêmes listes.
# <Votre code ici>

# ---- 5. Le premier run, à la main --------------------------------------------
# Ce qui va en paramètre, en métrique, en tag et en artefact, et pourquoi, en
# commentaire. Puis l'expérience iacv_fishtrack23 et son identifiant.
# <Votre code ici>

# Effectifs de chaque côté : détections et stations.
# <Votre code ici>

# Relancer le script ne doit pas créer un doublon : on n'enregistre que si
# aucun run de ce nom n'existe dans l'expérience.
# <Votre code ici>

# ---- 6. Le second run, avec log_viame_run() ----------------------------------
# Même enregistrement en un appel. log_viame_run() calcule les effectifs à
# partir du split, retire les chemins absolus des fichiers texte avant de
# les envoyer (MODEL_CARD.md compris), et lit en bonus la fiche du modèle.
# <Votre code ici>

# Extension : lire le code de log_viame_run() dans seal. Le socle vient des
# arguments. Les lectures en bonus (seal:::read_model_card,
# seal:::read_train_info) passent par tryCatch() : un fichier illisible donne
# un avertissement, et le run s'enregistre quand même.
# log_viame_run

# ---- 7. Comparer les deux runs -----------------------------------------------
# Dans R : une ligne par run, puis les paramètres côte à côte.
# <Votre code ici>

# Les clés écrites à la main sont-elles celles de log_viame_run() ? Celui-ci
# ajoute les lectures bonus de la fiche du modèle (card_*) : on les retire
# avant de comparer.
# <Votre code ici>

# Les métriques des deux runs.
runs |>
  select(run_name, metrics) |>
  unnest(metrics) |>
  select(run_name, key, value)

# Dans l'interface : l'expérience iacv_fishtrack23, les deux runs cochés,
# puis Compare.

# ---- 8. Bilan ----------------------------------------------------------------
# Paramètres, métriques, tags, artefacts, doublons.
# <Votre code ici>
