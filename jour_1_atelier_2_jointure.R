# =============================================================================
# jour_1_atelier_2_jointure.R : joindre la table de métadonnées aux détections
# =============================================================================
# Script à compléter de l'exercice du jour 1, bloc 1 (objectif 1) : repérer
# les vidéos qui ne s'apparient pas, joindre la table aux détections, puis
# comparer avec join_metadata().
#
# Données : la copie locale de FishTrack23 et la table de métadonnées,
# écrites par jour_1_atelier_1_organiser.R (déjà lancé). Dawkins et al.,
# WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)
library(here)

data_dir <- here("data", "fishtrack23")

meta <- read_csv(
  here("data", "fishtrack23_metadata.csv"),
  col_types = cols(.default = col_character())
)

# ---- 1. Lire les détections (code fourni) ------------------------------------
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
x <- read_viame_csv(csv_files)
det <- x$detections

# ---- 2. Repérer les vidéos qui ne s'apparient pas ----------------------------
# Une faute de frappe dans la table : un b minuscule (code fourni)
meta_typo <- meta |>
  mutate(video = str_replace(video, "SpiderBlocks1", "Spiderblocks1"))

det |>
  left_join(meta_typo, by = "video") |>
  count(station)

# Vidéos des détections sans ligne dans la table.
# <Votre code ici>

# Vidéos de la table sans détection.
# <Votre code ici>

# ---- 3. Joindre aux détections, à la main ------------------------------------
# det_meta : la jointure, sans ligne ajoutée.
# <Votre code ici>

# ---- 4. Comparer avec join_metadata() ----------------------------------------
# det_seal, comparé à det_meta, puis les détections par bateau et par station.
# <Votre code ici>

# ---- 5. Le portrait du jeu (code fourni) -------------------------------------
# Une ligne par station : ses vidéos, ses détections et ses espèces.
det_meta |>
  group_by(vessel, station) |>
  summarise(
    n_videos = n_distinct(video),
    n_detections = n(),
    n_species = n_distinct(species)
  ) |>
  ungroup()
