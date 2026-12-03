# =============================================================================
# jour_1_atelier_4_fuite.R : fuite de données et choix de l'unité du split
# =============================================================================
# Script à compléter de l'exercice du jour 1, bloc 4 (début de l'objectif 3).
# Le script :
#   1. mesure à la main la fuite d'un split naïf par détection, puis la
#      compare avec measure_leakage() ;
#   2. regroupe les tracks en clusters avec build_clusters() ;
#   3. compare la fuite à cinq niveaux d'unité ;
#   4. compte les groupes et les espèces à chaque niveau ;
#   5. trouve la strate de chaque station, pour choisir l'unité.
#
# Données : l'extrait de FishTrack23 fourni avec seal. Dawkins et al.,
# WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)

# ---- 1. Les fichiers ---------------------------------------------------------
# Un CSV par vidéo. Au bloc 3, on gardait les 13. Ici, on écarte
# SEFSC-SeaMap-761901310-Cam2-1 : elle reste hors des splits, comme
# dans les entraînements de référence du jour 2. Les chiffres du bloc 4 se
# retrouvent ainsi dans les splits du jour 2.
data_dir <- system.file("extdata", "fishtrack23", package = "seal")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
csv_files <- csv_files[!str_detect(csv_files, "SEFSC-SeaMap-761901310-Cam2-1")]
length(csv_files)

x <- read_viame_csv(csv_files)

# ---- 2. Les métadonnées, déduites des noms -----------------------------------
# Pas de table de métadonnées : comme au bloc 1, on lit le bateau et la
# station dans le nom de la vidéo. Chaque plateforme nomme ses vidéos à sa
# façon :
#   - chalut Ifremer : code GP (IFREMER-Trawl-GP024711-F1191) ;
#   - SeaMap : numéro de déploiement (SEFSC-SeaMap-761901309-Cam1-3) ;
#   - CDFW : mois et site, suivis d'un numéro (CDFW-LakeCam-April-Tules1).
# Une ligne par vidéo avec détections.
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
meta

# join_metadata() s'arrête si une vidéo des détections n'a pas de
# métadonnées.
det <- join_metadata(x$detections, meta)

# ---- 3. Un split naïf par détection, à la main -------------------------------
# On tire 20 % des détections au hasard pour le test, sans regarder les
# tracks ni les images.
# Graine 1 et sample.int() : le même tirage que measure_leakage(), pour
# pouvoir comparer à la section 4.
n_det <- nrow(det)
set.seed(1)
# test_rows : les numéros de 20 % des lignes, tirés avec sample.int().
# <Votre code ici>

# naive : det avec la colonne side (train ou test), puis le nombre de
# détections par côté.
# <Votre code ici>

# Tracks présents des deux côtés. Un track se repère par (video, track_id).
# <Votre code ici>

# Images partagées entre les deux côtés, repérées par (video, frame_id).
# <Votre code ici>

# pct_shared_images : part des détections de test dont l'image est aussi en
# train.
# <Votre code ici>

# ---- 4. La même mesure avec seal ---------------------------------------------
# Un seul niveau : la détection.
# leak_det : la fuite au seul niveau de la détection, puis la comparaison
# avec pct_shared_images.
# <Votre code ici>

# ---- 5. Les clusters de tracks -----------------------------------------------
# Deux tracks vus sur une même image sont liés, et la liaison se propage.
# Un cluster ne coupe jamais une image : c'est le plancher du split.
# clusters : avec build_clusters(), puis det avec sa colonne cluster_id.
# <Votre code ici>

# Tracks et clusters par vidéo.
# <Votre code ici>

# ---- 6. La fuite à cinq niveaux ----------------------------------------------
# Un tirage par niveau, 20 % des unités en test.
# leakage : la fuite aux cinq niveaux, avec measure_leakage().
# <Votre code ici>

# ---- 7. Combien de groupes à chaque niveau ? ---------------------------------
# Le nombre de détections, de tracks, de clusters, de stations et de bateaux.
# <Votre code ici>

# Les mêmes comptes par espèce, de la plus fréquente à la plus rare.
# <Votre code ici>

# ---- 8. La strate de chaque station -----------------------------------------
# make_split() range chaque unité dans la strate de son espèce dominante, celle
# qui y a le plus de détections. En cas d'égalité, l'ordre alphabétique
# décide. Une unité n'est ainsi tirée qu'une fois.
# L'espèce dominante de chaque station : colonnes station, species et n.
# <Votre code ici>

# ---- 9. Bilan : quelle unité ? -----------------------------------------------
# Le plancher, les unités possibles et leurs limites, puis la décision.
# <Votre code ici>
