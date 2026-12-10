# =============================================================================
# jour_1_atelier_1_organiser.R : écrire la table de métadonnées
# =============================================================================
# Script à compléter de l'exercice du jour 1, bloc 1 (objectif 1) : lire le
# bateau et la station dans le nom des vidéos, contrôler la table, puis
# l'écrire.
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

# ---- 1. Lister les vidéos ----------------------------------------------------
# videos : les noms des fichiers mp4, sans chemin ni extension.
# <Votre code ici>

# ---- 2. Lire le bateau et la station dans le nom -----------------------------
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

# Bloqué aux sections 1 ou 2 ? Décommentez ce bloc et lancez-le : il crée la
# table complète. Passez ensuite à la section 3.
# meta <- tribble(
#   ~video,                            ~vessel,         ~station,
#   "CDFW-LakeCam-April-Tules1",       "CDFW-LakeCam",  "April-Tules",
#   "CDFW-LakeCam-Feb-Tules1",         "CDFW-LakeCam",  "Feb-Tules",
#   "CDFW-LakeCam-June-SpiderBlocks1", "CDFW-LakeCam",  "June-SpiderBlocks",
#   "IFREMER-Trawl-GP024711-F1191",    "IFREMER-Trawl", "GP024711",
#   "IFREMER-Trawl-GP024711-F2123",    "IFREMER-Trawl", "GP024711",
#   "IFREMER-Trawl-GP024711-F3072",    "IFREMER-Trawl", "GP024711",
#   "SEFSC-SeaMap-761901309-Cam1-3",   "SEFSC-SeaMap",  "761901309",
#   "SEFSC-SeaMap-761901309-Cam1-4",   "SEFSC-SeaMap",  "761901309",
#   "SEFSC-SeaMap-761901309-Cam2-3",   "SEFSC-SeaMap",  "761901309",
#   "SEFSC-SeaMap-761901310-Cam1-1",   "SEFSC-SeaMap",  "761901310",
#   "SEFSC-SeaMap-761901310-Cam2-1",   "SEFSC-SeaMap",  "761901310",
#   "SEFSC-SeaMap-761901310-Cam2-6",   "SEFSC-SeaMap",  "761901310",
#   "SEFSC-SeaMap-761901310-Cam3-5",   "SEFSC-SeaMap",  "761901310"
# )

# ---- 3. Contrôler la table ---------------------------------------------------
# Aucune case vide, puis les vidéos par bateau et par station.
# <Votre code ici>

# ---- 4. Écrire et relire la table (code fourni) ------------------------------
# Dans data/, à côté de l'arborescence des données. À la relecture, toutes
# les colonnes en texte : un numéro de déploiement n'est pas un nombre.
meta_file <- here("data", "fishtrack23_metadata.csv")
write_csv(meta, meta_file)

meta <- read_csv(meta_file, col_types = cols(.default = col_character()))
