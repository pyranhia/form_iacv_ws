# =============================================================================
# jour_1_atelier_7_tirages.R : premiers tirages avec make_split()
# =============================================================================
# Script à compléter de la mise en pratique du jour 1, bloc 4 (objectif 3) :
# constater l'échec d'un tirage par station, tirer un split par cluster de
# tracks, puis écrire la décision.
#
# Données : l'extrait de FishTrack23 fourni avec seal, et la table de
# métadonnées écrite par jour_1_atelier_1_organiser.R (déjà lancé).
# Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)
library(here)

# ---- Les détections, leurs clusters et les strates (code fourni) -------------
# Comme dans jour_1_atelier_6_unite.R. SEFSC-SeaMap-761901310-Cam2-1 a été
# mise de côté pendant la préparation, pour des tests d'inférence.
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

# strata : l'espèce dominante de chaque station.
strata <- det |>
  count(station, species) |>
  arrange(station, desc(n), species) |>
  group_by(station) |>
  slice_head(n = 1) |>
  ungroup()

# ---- 1. Constater l'échec d'un tirage par station ----------------------------
# Les places en test de chaque strate, puis l'arrêt de make_split().
# <Votre code ici>

# ---- 2. Tirer un split par cluster de tracks ---------------------------------
# split_cluster, puis les détections et les clusters de chaque côté.
# <Votre code ici>

# La part des détections de chaque côté avec seed = 3.
# <Votre code ici>

# Les groupes partagés : track, cluster, station.
# <Votre code ici>

# ---- 3. Écrire la décision ---------------------------------------------------
# L'unité retenue, et pourquoi.
# <Votre code ici>
