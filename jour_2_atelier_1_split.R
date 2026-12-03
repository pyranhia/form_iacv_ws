# =============================================================================
# jour_2_atelier_1_split.R : construire un split robuste
# À rendre : une fois complété, déposez ce script dans la boîte kDrive IACV.
# =============================================================================
# Script à compléter : split par station et split emboîté, par listes
# imposées, puis vérification qu'aucun groupe n'est dans deux jeux. Avec le
# script de troncature, trace de l'objectif 3 de la formation (split,
# ré-échantillonnage, fuite).
#
# Données : l'extrait de FishTrack23 copié dans data/ au jour 1, et la table
# de métadonnées du jour 1. Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(here)
library(seal)

# ---- 1. Les données, comme à la fin du jour 1 -------------------------------
# Sans SEFSC-SeaMap-761901310-Cam2-1, comme dans les entraînements de
# référence.
data_dir <- here("data", "fishtrack23")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
csv_files <- csv_files[!str_detect(csv_files, "SEFSC-SeaMap-761901310-Cam2-1")]

x <- read_viame_csv(csv_files)

# La table de métadonnées écrite au jour 1.
meta <- read_csv(
  here("data", "fishtrack23_metadata.csv"),
  col_types = cols(.default = col_character())
)
det <- join_metadata(x$detections, meta)

# Les clusters : make_split() s'arrête si une unité coupe un cluster.
clusters <- build_clusters(det)
det <- det |>
  left_join(clusters, by = c("video", "track_id"))

# ---- 2. Split par station (référence) ----------------------------------------
# split_station : test et validation imposés, et pourquoi en commentaire.
# Puis les détections par côté et par station.
# <Votre code ici>

# La table du split
# <Votre code ici>

# ---- 3. Aucun groupe dans deux jeux ? ----------------------------------------
# shared_by_hand : les tracks, clusters et stations dans plus d'un jeu.
# <Votre code ici>

# leak_station : le même compte avec check_leakage().
# <Votre code ici>

# Pas de message si le calcul à la main est juste
# <Votre code ici>

# Pour aller plus loin : check_leakage, puis seal:::count_shared

# ---- 4. Les espèces de chaque jeu --------------------------------------------
leak_station$species |>
  filter(n > 0)
# Les espèces en test, en validation, et seulement en train.
# <Votre code ici>

# ---- 5. Split emboîté --------------------------------------------------------
# split_nested : bateau de test et station de validation imposés, et
# pourquoi en commentaire. Puis les détections et la table du split.
# <Votre code ici>

# ---- 6. Vérifier l'emboîté ---------------------------------------------------
# leak_nested : track, cluster, station et bateau. Puis le nombre de groupes
# partagés attendu à chaque niveau, et les espèces de chaque jeu.
# <Votre code ici>

# ---- 7. Bilan ----------------------------------------------------------------
# Les unités, les listes imposées, ce qui est vérifié, les limites.
# <Votre code ici>
