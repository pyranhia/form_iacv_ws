# =============================================================================
# jour_2_atelier_2_troncature.R : tronquer le train, écrire les listes VIAME
# =============================================================================
# Script à compléter de l'exercice du jour 2, bloc 2 (objectif 3).
# Le script :
#   1. reprend les deux splits du bloc 1 ;
#   2. compte les images du train par espèce et choisit un plafond ;
#   3. tronque le train du split par station, par image, et vérifie les
#      effectifs avant et après ;
#   4. écrit ses listes pour viame train avec write_viame_lists().
# Les listes du split emboîté sont fournies avec les entraînements de
# référence (bloc 4). Sa troncature est une extension facultative (section 5).
#
# Données : l'extrait de FishTrack23 fourni avec seal. Dawkins et al.,
# WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)

# ---- 1. Les deux splits du bloc 1 --------------------------------------------
# Mêmes données et mêmes appels qu'au bloc 1. Avec prop_test = 0 et des
# listes imposées, il n'y a pas de tirage : on retrouve les mêmes splits.
data_dir <- system.file("extdata", "fishtrack23", package = "seal")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
csv_files <- csv_files[!str_detect(csv_files, "SEFSC-SeaMap-761901310-Cam2-1")]

x <- read_viame_csv(csv_files)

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

clusters <- build_clusters(det)
det <- det |>
  left_join(clusters, by = c("video", "track_id"))

# Avertissements attendus, comme au bloc 1.
split_station <- make_split(
  det,
  split_unit = "station",
  prop_test = 0,
  test_units = "761901310",
  val_units = "June-SpiderBlocks"
)
split_nested <- make_split(
  det,
  split_unit = c("vessel", "station"),
  prop_test = 0,
  test_units = "IFREMER-Trawl",
  val_units = "761901310"
)

# ---- 2. Les images du train, par espèce (split par station) -----------------
# On tronque le train seulement : la validation et le test doivent refléter la
# réalité, déséquilibre compris.
# Une image = une vidéo et un numéro de frame (video, frame_id).
# images_species : une ligne par image du train et par espèce présente.
# <Votre code ici>

# Nombre d'espèces sur chaque image.
# <Votre code ici>

# Pour chaque espèce : nombre d'images où elle apparaît (n_images) et nombre
# d'images où elle est seule (n_single).
# <Votre code ici>

# ---- 3. Le plafond -----------------------------------------------------------
# On tronque par image, jamais par détection : une boîte retirée d'une image
# gardée laisse un poisson non annoté, que le modèle apprend comme du fond.
# Règle : une image n'est retirable que si toutes ses espèces dépassent le
# plafond. Une image avec une espèce sous le plafond est toujours gardée.
# Le plafond cap, et pourquoi en commentaire.
# <Votre code ici>

# ---- 4. Troncature du train (split par station) -----------------------------
# k_species : les espèces au-dessus du plafond et leur pas k (on garde une
# image sur k).
# <Votre code ici>

# Images candidates : toutes leurs espèces dépassent le plafond. Une image à
# plusieurs espèces prend le plus grand pas.
# <Votre code ici>

# Dans chaque vidéo, on garde une candidate sur k, dans l'ordre des frames :
# les images gardées sont régulièrement espacées. Les images voisines, quasi
# identiques, partent d'abord.
# <Votre code ici>

# Toutes les détections des images retirées partent, dans le train seulement.
# Le résultat va dans split_station_cut.
# <Votre code ici>

# Images du train par espèce, avant et après. Le plafond est une cible : on
# peut tomber un peu au-dessus ou en dessous.
# <Votre code ici>

# Validation et test inchangés.
# <Votre code ici>

# ---- 5. Pour aller plus loin : troncature du train (split emboîté) -----------
# Extension facultative : la suite du script n'en a pas besoin.
# Même règle et même plafond. Images du train par espèce : le plafond
# tient-il ? Puis les images à retirer, split_nested_cut, les images du train
# par espèce avant et après, et validation et test inchangés.
# <Votre code ici>

# ---- 6. Des images à côté des CSV --------------------------------------------
# write_viame_lists() attend chaque image à côté de son CSV, comme dans un
# export d'annotations. seal ne fournit que les vidéos : on fabrique, dans un
# dossier temporaire, un dossier par vidéo avec une image vide par frame
# annotée (frame_id = k donne frame{k+1}.jpg) et un CSV réécrit, où image_id
# devient le nom de l'image. write_viame_lists() ne lit que les noms des
# images : les listes ont la même forme qu'avec les vraies images.
images_dir <- file.path(tempdir(), "fishtrack23_images")

new_csvs <- file.path(
  images_dir,
  basename(dirname(csv_files)),
  basename(csv_files)
)

walk2(csv_files, new_csvs, \(from, to) {
  lines <- read_lines(from)
  header <- lines[str_starts(lines, "#")]
  body <- lines[!str_starts(lines, "#") & lines != ""]
  jpg <- sprintf("frame%06d.jpg", as.integer(str_split_i(body, ",", 3)) + 1)
  body <- str_replace(body, "^([^,]*),[^,]*,", str_c("\\1,", jpg, ","))
  dir.create(dirname(to), showWarnings = FALSE, recursive = TRUE)
  write_lines(c(header, body), to)
  file.create(file.path(dirname(to), unique(jpg)))
})

# Dans le split tronqué, image_id prend aussi le nom de l'image.
split_station_jpg <- split_station_cut |>
  mutate(image_id = sprintf("frame%06d.jpg", frame_id + 1))

# ---- 7. Les listes pour viame train ------------------------------------------
# labels.txt contient les 10 espèces, comme pour les deux runs du bloc 4 : ils
# se comparent sur les mêmes classes. Dans l'emboîté, les espèces du seul
# bateau de test compteront comme manquées.
labels_file <- file.path(images_dir, "labels.txt")
# Les 10 espèces de det, triées, dans labels_file.
# <Votre code ici>

lists_dir <- file.path(tempdir(), "viame_lists")

# Les listes du split par station, dans le sous-dossier station de
# lists_dir.
# <Votre code ici>

# Ce qui est écrit : une liste d'images et une liste de vérité par côté, et
# labels.txt.
# <Votre code ici>

# Une liste d'images : un chemin absolu par ligne. Ses 3 premières lignes.
# <Votre code ici>

# Sa liste de vérité, appariée ligne à ligne. En train, le CSV d'origine de
# chaque image. En validation et en test, un CSV par image : à l'évaluation
# finale, VIAME lit la vérité par position et non par nom d'image.
# <Votre code ici>

# ---- 8. Les listes correspondent-elles au split ? ----------------------------
# Une ligne par image : le nombre de lignes de chaque liste doit être le
# nombre d'images de chaque côté du split tronqué.
n_lines <- function(dir, side) {
  length(read_lines(file.path(dir, str_c(side, "_list.txt"))))
}

# n_station : les images de chaque côté du split tronqué, puis la comparaison
# avec les listes.
# <Votre code ici>

# Le run de référence du bloc 4 a quelques images de moins par liste
# (au plus 6). Avec les vraies images, les annotations de fin de vidéo qui
# tombent après la dernière image ont été retirées : leur image n'existe pas.
# Ici, chaque frame annotée a son image vide.

# ---- 9. Bilan ----------------------------------------------------------------
# Troncature, plafond, vérifications, listes.
# <Votre code ici>
