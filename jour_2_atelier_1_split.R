# =============================================================================
# jour_2_atelier_1_split.R : construire un split robuste
# =============================================================================
# Script à compléter de l'exercice du jour 2, bloc 1 (objectif 3).
# Le script :
#   1. reprend la strate de chaque station, trouvée au jour 1 ;
#   2. essaie un tirage sur les stations (échec), puis sur les clusters ;
#   3. choisit split_unit et les listes imposées ;
#   4. produit le split par station (référence) et le split emboîté avec
#      make_split() ;
#   5. vérifie à la main qu'aucun groupe n'est dans deux jeux, puis compare
#      avec check_leakage().
#
# Données : l'extrait de FishTrack23 fourni avec seal. Dawkins et al.,
# WACV 2024, CC BY 4.0.
# Ce sont les deux splits des runs de référence du bloc 4.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)

# ---- 1. Les données, comme au jour 1 bloc 4 ----------------------------------
# On écarte SEFSC-SeaMap-761901310-Cam2-1, comme dans les entraînements de
# référence.
data_dir <- system.file("extdata", "fishtrack23", package = "seal")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
csv_files <- csv_files[!str_detect(csv_files, "SEFSC-SeaMap-761901310-Cam2-1")]

x <- read_viame_csv(csv_files)

# Bateau et station lus dans le nom de la vidéo.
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

# Les clusters : make_split() s'arrête si une unité coupe un cluster.
clusters <- build_clusters(det)
det <- det |>
  left_join(clusters, by = c("video", "track_id"))

# CDFW-LakeCam-Feb-Tules1 n'a aucune détection : elle n'est pas dans det et
# n'entrera dans aucun split. make_split() part des détections.

# ---- 2. La strate de chaque station -----------------------------------------
# Trouvée au jour 1, bloc 4 : make_split() stratifie par l'espèce dominante de
# chaque unité. 3 strates pour 5 stations :
# - epinephelus_morio : les deux stations SeaMap ;
# - micropterus_salmoides : les deux stations CDFW ;
# - trachurus_trachurus : le chalut, seul dans sa strate.

# ---- 3. Pourquoi des listes imposées ? ---------------------------------------
# Places en test de chaque strate avec prop_test = 0.2, calculées de tête,
# puis le split par station tiré au hasard, dans expect_error().
# <Votre code ici>

# Avec 5 stations, on ne tire pas au sort : on choisit le test et la
# validation à la main. C'est le cas de sous-effectif.

# ---- 4. Un tirage qui marche : le split par cluster --------------------------
# 55 clusters : les strates ont de la place en test et en validation.
# split_cluster : graine 1, puis les détections et les clusters de chaque
# côté, avec la part des détections.
# <Votre code ici>

# Même graine : même split (même avertissement, masqué).
# <Votre code ici>

# La part des détections de chaque côté avec seed = 3.
# <Votre code ici>

# leak_cluster : les groupes partagés aux niveaux du track, du cluster et de
# la station.
# <Votre code ici>

# ---- 5. Split par station (référence) ---------------------------------------
# Question : le modèle marche-t-il sur de nouvelles stations ?
# La station de test, la station de validation, et pourquoi.
# <Votre code ici>
# prop_test = 0 : seules les unités imposées vont en test.
# split_station, puis le nombre de détections par côté et par station.
# <Votre code ici>

# Le split se garde comme une table : une ligne par station et son côté.
# Les listes écrites au bloc 2 la gardent, image par image.
# <Votre code ici>

# ---- 6. Aucun groupe dans deux jeux ? ----------------------------------------
# À la main : pour chaque niveau, le nombre de groupes présents dans plus
# d'un jeu. 0 attendu pour l'unité du split et tous les niveaux plus fins.
# shared_by_hand : colonnes unit et n_shared.
# <Votre code ici>

# leak_station : la même chose avec seal, aux trois niveaux, puis la
# comparaison avec shared_by_hand.
# <Votre code ici>

# Extension : lire le code de check_leakage() dans seal.
# check_leakage
# seal:::count_shared

# ---- 7. Les espèces de chaque jeu --------------------------------------------
# Part des détections de chaque espèce, par jeu.
leak_station$species |>
  filter(n > 0)
# Les espèces en test, en validation, et seulement en train.
# <Votre code ici>

# ---- 8. Split emboîté --------------------------------------------------------
# Question : le modèle marche-t-il sur de nouveaux bateaux et de nouvelles
# stations ?
# split_unit = c("vessel", "station") : test par bateau, validation par
# station parmi les autres bateaux.
# Le bateau de test, la station de validation, et pourquoi. Puis
# split_nested et le nombre de détections par côté, bateau et station.
# <Votre code ici>

split_nested |>
  distinct(vessel, station, side)

# ---- 9. Vérifier l'emboîté ---------------------------------------------------
# leak_nested : les quatre niveaux, avec le bateau. Puis le nombre de
# groupes partagés attendu à chaque niveau, avec expect_equal().
# <Votre code ici>

# Les espèces de chaque jeu.
# <Votre code ici>

# ---- 10. Bilan ---------------------------------------------------------------
# Unités, listes imposées, vérifications, limites.
# <Votre code ici>
