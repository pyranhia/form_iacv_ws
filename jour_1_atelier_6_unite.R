# =============================================================================
# jour_1_atelier_6_unite.R : choisir l'unité du split
# =============================================================================
# Script à compléter de la mise en pratique du jour 1, bloc 4 (objectif 3) :
# compter les unités à chaque niveau, puis trouver la strate de chaque station.
#
# Données : l'extrait de FishTrack23 fourni avec seal, et la table de
# métadonnées écrite par jour_1_atelier_1_organiser.R (déjà lancé).
# Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(seal)
library(here)

# ---- Les détections et leurs clusters (code fourni) --------------------------
# Comme dans jour_1_atelier_5_fuite.R. SEFSC-SeaMap-761901310-Cam2-1 a été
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

# ---- 1. Compter les unités ---------------------------------------------------
# Les détections, tracks, clusters, stations et bateaux.
# <Votre code ici>

# Les mêmes comptes par espèce.
# <Votre code ici>

# ---- 2. Trouver la strate de chaque station ----------------------------------
# strata : l'espèce dominante de chaque station. En cas d'égalité, l'ordre
# alphabétique décide, comme dans make_split().
# <Votre code ici>
