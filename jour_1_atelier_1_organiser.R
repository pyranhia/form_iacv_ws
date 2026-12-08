# =============================================================================
# jour_1_atelier_1_organiser.R : écrire la table de métadonnées, la joindre
# =============================================================================
# Script à compléter de l'exercice du jour 1, bloc 1 (objectif 1) : lire le
# bateau et la station dans le nom des vidéos, écrire la table, puis la
# joindre aux détections.
#
# Données : l'extrait de FishTrack23 fourni avec seal. Dawkins et al.,
# WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)
library(here)

# Copie locale de l'extrait de FishTrack23 installé avec seal
dir.create(here("data"), showWarnings = FALSE)
file.copy(
  system.file("extdata", "fishtrack23", package = "seal"),
  here("data"),
  recursive = TRUE
)

data_dir <- here("data", "fishtrack23")

# ---- 1. Les vidéos -----------------------------------------------------------
# videos : les noms des fichiers mp4, sans chemin ni extension.
# <Votre code ici>

# ---- 2. Le bateau et la station, lus dans le nom ----------------------------
# meta : le nom découpé sur les tirets. vessel : les deux premiers morceaux.
# station : le troisième.
# <Votre code ici>

# Le CDFW ne suit pas la règle : la station est le mois et le site.
cdfw <- tribble(
  ~video,                            ~station,
  "CDFW-LakeCam-April-Tules1",       "April-Tules",
  "CDFW-LakeCam-Feb-Tules1",         "Feb-Tules",
  "CDFW-LakeCam-June-SpiderBlocks1", "June-SpiderBlocks"
)
meta <- rows_update(meta, cdfw, by = "video")

# Aucune case vide, puis les vidéos par bateau et par station.
# <Votre code ici>

# ---- 3. La table, écrite dans un fichier ------------------------------------
# Dans data/, à côté de l'arborescence des données. À la relecture, toutes
# les colonnes en texte : un numéro de déploiement n'est pas un nombre.
meta_file <- here("data", "fishtrack23_metadata.csv")
write_csv(meta, meta_file)

meta <- read_csv(meta_file, col_types = cols(.default = col_character()))

# ---- 4. Les détections -------------------------------------------------------
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
x <- read_viame_csv(csv_files)
det <- x$detections

# Une faute de frappe dans la table : un b minuscule
meta_typo <- meta |>
  mutate(video = str_replace(video, "SpiderBlocks1", "Spiderblocks1"))

det |>
  left_join(meta_typo, by = "video") |>
  count(station)

# ---- 5. La jointure, à la main -----------------------------------------------
# Vidéos des détections sans ligne dans la table.
# <Votre code ici>

# Vidéos de la table sans détection.
# <Votre code ici>

# det_meta : la jointure, sans ligne ajoutée.
# <Votre code ici>

# ---- 6. La même chose avec join_metadata() -----------------------------------
# det_seal, comparé à det_meta, puis les détections par bateau et par station.
# <Votre code ici>

# ---- 7. Le portrait du jeu (code fourni) ------------------------------------
# Une ligne par station : ses vidéos, ses détections et ses espèces.
det_meta |>
  group_by(vessel, station) |>
  summarise(
    n_videos = n_distinct(video),
    n_detections = n(),
    n_species = n_distinct(species)
  ) |>
  ungroup()
