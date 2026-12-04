# =============================================================================
# jour_1_atelier_4_fuite.R : fuite de données et choix de l'unité du split
# =============================================================================
# Script à compléter de la mise en pratique du jour 1, bloc 4 (début de
# l'objectif 3) : mesurer la fuite d'un split naïf, regrouper les tracks en
# clusters, comparer cinq niveaux d'unité, essayer deux tirages, puis choisir
# l'unité du split.
#
# Données : l'extrait de FishTrack23 fourni avec seal, et la table de
# métadonnées écrite par jour_1_atelier_1_organiser.R (déjà lancé).
# Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)
library(here)

# ---- 1. Les détections et leurs métadonnées ----------------------------------
# SEFSC-SeaMap-761901310-Cam2-1 reste hors des splits, comme dans les
# entraînements de référence du jour 2.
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

# ---- 2. Un split naïf par détection, à la main -------------------------------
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

# Images par nombre de côtés.
# <Votre code ici>

# pct_shared_images : part des détections de test dont l'image est aussi en
# train.
# <Votre code ici>

# ---- 3. La même mesure avec measure_leakage() --------------------------------
# leak_det, puis la comparaison avec pct_shared_images.
# <Votre code ici>

# ---- 4. Les clusters de tracks -----------------------------------------------
# clusters, puis det avec sa colonne cluster_id.
# <Votre code ici>

# Tracks et clusters par vidéo.
# <Votre code ici>

# ---- 5. La fuite à cinq niveaux ----------------------------------------------
# leakage : la fuite de la détection au bateau.
# <Votre code ici>

# ---- 6. Les groupes à chaque niveau ------------------------------------------
# Les détections, tracks, clusters, stations et bateaux.
# <Votre code ici>

# Les mêmes comptes par espèce.
# <Votre code ici>

# ---- 7. La strate de chaque station ------------------------------------------
# L'espèce dominante de chaque station. En cas d'égalité, l'ordre
# alphabétique décide.
# <Votre code ici>

# ---- 8. Un tirage par station : échec ----------------------------------------
# Les places en test de chaque strate, puis l'arrêt de make_split().
# <Votre code ici>

# ---- 9. Un tirage par cluster ------------------------------------------------
# split_cluster, puis les détections et les clusters de chaque côté.
# <Votre code ici>

# La part des détections de chaque côté avec seed = 3.
# <Votre code ici>

# Les groupes partagés : track, cluster, station.
# <Votre code ici>

# ---- 10. Décision ------------------------------------------------------------
# L'unité retenue, et pourquoi.
# <Votre code ici>
