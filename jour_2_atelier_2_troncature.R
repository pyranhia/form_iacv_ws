# =============================================================================
# jour_2_atelier_2_troncature.R : tronquer le train, écrire les listes VIAME
# À rendre : une fois complété, déposez ce script dans la boîte kDrive IACV.
# =============================================================================
# Script à compléter : troncature par image du train du split par station,
# puis ses listes pour viame train. Avec le script du split, trace de
# l'objectif 3 de la formation (split, ré-échantillonnage, fuite).
#
# Données : l'extrait de FishTrack23 copié dans data/ au jour 1, et la table
# de métadonnées du jour 1. Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(here)
library(seal)

# ---- 1. Les deux splits du bloc 1 --------------------------------------------
# Mêmes appels qu'au bloc 1 : sans tirage, on retrouve les mêmes splits.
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
# images_species : une ligne par image et par espèce, dans le train.
# <Votre code ici>

# Nombre d'espèces sur chaque image.
# <Votre code ici>

# n_images et n_single par espèce, de la plus courante à la plus rare.
# <Votre code ici>

# ---- 3. Le plafond -----------------------------------------------------------
# cap : le plafond, et pourquoi en commentaire.
# <Votre code ici>

# ---- 4. Troncature du train (split par station) -----------------------------
# k_species : les espèces au-dessus du plafond, et leur pas k.
# <Votre code ici>

# Toutes les espèces de l'image dépassent le plafond ; le plus grand pas
# <Votre code ici>

# Une candidate sur k gardée dans chaque vidéo, dans l'ordre des frames
# <Votre code ici>

# split_station_cut : sans les images de removed, dans le train seulement.
# <Votre code ici>

# Images du train par espèce, avant et après
# <Votre code ici>

# Validation et test inchangés
# <Votre code ici>

# ---- 5. Pour aller plus loin : troncature du train (split emboîté) -----------
# Facultatif : la suite du script n'en a pas besoin.
# split_nested_cut : même règle et même plafond, avec les mêmes contrôles.
# <Votre code ici>

# ---- 6. Des images à côté des CSV --------------------------------------------
# seal ne fournit que les vidéos : une image vide par frame annotée, à côté
# d'un CSV réécrit (frame 0 -> frame000001.jpg). Code fourni.
images_dir <- here("data", "fishtrack23_images")

new_csvs <- file.path(
  images_dir,
  basename(dirname(csv_files)),
  basename(csv_files)
)

# Un dossier par vidéo : son CSV réécrit et une image vide par frame annotée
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

# Dans le split tronqué, image_id prend aussi le nom de l'image
split_station_jpg <- split_station_cut |>
  mutate(image_id = sprintf("frame%06d.jpg", frame_id + 1))

# ---- 7. Les listes pour viame train ------------------------------------------
# Les 10 espèces, comme pour les deux runs du bloc 4
# <Votre code ici>

# Les listes du split par station dans data/viame_lists/station, puis les
# fichiers écrits.
# <Votre code ici>

# Une liste d'images, puis sa liste de vérité
# <Votre code ici>

# ---- 8. Les listes correspondent-elles au split ? ----------------------------
# Nombre de lignes de la liste d'images d'un côté
n_lines <- function(dir, side) {
  length(read_lines(file.path(dir, str_c(side, "_list.txt"))))
}

# n_station : les images de chaque côté, comparées aux lignes des listes.
# <Votre code ici>

# ---- 9. Bilan ----------------------------------------------------------------
# La règle de troncature, le plafond, ce qui est vérifié, le rôle des listes.
# <Votre code ici>
