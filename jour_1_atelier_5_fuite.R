# =============================================================================
# jour_1_atelier_5_fuite.R : mesurer la fuite de données
# =============================================================================
# Script à compléter de la mise en pratique du jour 1, bloc 4 (début de
# l'objectif 3) : mesurer la fuite d'un split naïf, regrouper les tracks en
# clusters, puis comparer cinq niveaux d'unité.
#
# Données : l'extrait de FishTrack23 fourni avec seal, et la table de
# métadonnées écrite par jour_1_atelier_1_organiser.R (déjà lancé).
# Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)
library(here)

# ---- 1. Préparer les détections (code fourni) --------------------------------
# SEFSC-SeaMap-761901310-Cam2-1 a été mise de côté pendant la préparation,
# pour des tests d'inférence.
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

# Les détections par espèce, colorées par bateau
det |>
  count(vessel, species) |>
  ggplot(aes(x = n, y = fct_reorder(species, n, .fun = sum), fill = vessel)) +
  geom_col() +
  labs(x = "Nombre de détections", y = NULL, fill = "Bateau")

# ---- 2. Mesurer à la main la fuite d'un split naïf ---------------------------
# 20 % des détections en test, avec le même tirage que measure_leakage().
n_det <- nrow(det)
set.seed(1)
test_rows <- sample.int(n_det, round(0.2 * n_det))

naive <- det |>
  mutate(side = if_else(row_number() %in% test_rows, "test", "train"))
naive |>
  count(side)

# Tracks par nombre de côtés.
# <Votre code ici>

# pct_shared_images : part des détections de test dont l'image est aussi en
# train.
# <Votre code ici>

# ---- 3. Comparer avec measure_leakage() --------------------------------------
# leak_det, puis la comparaison avec pct_shared_images.
# <Votre code ici>

# ---- 4. Regrouper les tracks en clusters -------------------------------------
# clusters, puis det avec sa colonne cluster_id.
# <Votre code ici>

# Tracks et clusters par vidéo.
# <Votre code ici>

# ---- 5. Comparer cinq niveaux d'unité ----------------------------------------
# leakage : la fuite de la détection au bateau.
# <Votre code ici>
