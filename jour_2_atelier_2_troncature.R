# =============================================================================
# jour_2_atelier_2_troncature.R : tronquer le train, écrire les listes VIAME
# =============================================================================
# Script à compléter : troncature par image du train du split par station,
# puis ses listes pour viame train. Avec le script du split, travaille
# l'objectif 3 de la formation (split, ré-échantillonnage, fuite).
#
# Données : l'extrait de FishTrack23 copié dans data/ au jour 1, et la table
# de métadonnées du jour 1. Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(here)
library(seal)

# ---- 1. Le split par station du bloc 1 --------------------------------------
# Même appel qu'au bloc 1 : sans tirage, on retrouve le même split.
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

# Les vidéos sans détection : une ligne chacune, species à NA. Seulement
# celles des CSV lus (Cam2-1 reste écartée).
empty_videos <- meta |>
  anti_join(det, by = "video") |>
  filter(video %in% tools::file_path_sans_ext(basename(csv_files))) |>
  mutate(file = str_c(video, ".csv"))

det <- det |>
  bind_rows(empty_videos)

split_station <- make_split(
  det,
  split_unit = "station",
  prop_test = 0,
  test_units = "761901310",
  val_units = "June-SpiderBlocks",
  seed = 1
)

# ---- 2. Les images du train, par espèce --------------------------------------
# Code fourni. Une ligne par image et par espèce, avec le nombre d'espèces
# de l'image, puis n_images et n_single par espèce, de la plus courante à la
# plus rare.
images_species <- split_station |>
  filter(side == "train", !is.na(species)) |>
  distinct(video, frame_id, species) |>
  add_count(video, frame_id, name = "n_species")

images_species |>
  group_by(species) |>
  summarise(n_images = n(), n_single = sum(n_species == 1)) |>
  arrange(desc(n_images))

# ---- 3. Le plafond et la troncature ------------------------------------------
# cap : le plafond, et pourquoi en commentaire.
# <Votre code ici>

# split_station_cut : le train tronqué avec truncate_train().
# <Votre code ici>

# ---- 4. Vérifier les effectifs -----------------------------------------------
# Code fourni.
# Images du train par espèce, avant et après
split_station_cut |>
  filter(side == "train") |>
  distinct(video, frame_id, species) |>
  count(species, name = "n_after") |>
  right_join(
    count(images_species, species, name = "n_before"),
    by = "species"
  ) |>
  arrange(desc(n_before))

# Validation et test inchangés : pas de message si c'est le cas
expect_equal(
  filter(split_station_cut, side != "train"),
  filter(split_station, side != "train")
)

# ---- 5. Des images à côté des CSV --------------------------------------------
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

# Dans le split tronqué, image_id prend aussi le nom de l'image. Une vidéo
# sans détection garde image_id à NA.
split_station_jpg <- split_station_cut |>
  mutate(
    image_id = if_else(
      is.na(frame_id),
      NA,
      sprintf("frame%06d.jpg", frame_id + 1)
    )
  )

# ---- 6. Les listes pour viame train ------------------------------------------
# Code fourni.
# Les 10 espèces, comme pour les deux entraînements du bloc 4
labels_file <- file.path(images_dir, "labels.txt")
write_lines(sort(unique(det$species)), labels_file)

# Un sous-dossier par split ; relancer le script réécrit les listes
lists_dir <- here("data", "viame_lists")
write_viame_lists(
  split_station_jpg,
  csv_paths = new_csvs,
  labels = labels_file,
  dir = file.path(lists_dir, "station")
)

list.files(file.path(lists_dir, "station"))

# Les trois premières lignes de la liste de test, puis de sa vérité,
# avec des chemins affichés depuis la racine du projet
project_root <- str_c(here(), "/")
read_lines(file.path(lists_dir, "station", "test_list.txt"), n_max = 3) |>
  str_remove(fixed(project_root))
read_lines(file.path(lists_dir, "station", "test_truth.txt"), n_max = 3) |>
  str_remove(fixed(project_root))

# Une ligne par image : le nombre de lignes de chaque liste doit être le
# nombre d'images de son côté
split_station_jpg |>
  filter(!is.na(image_id)) |>
  distinct(side, file, image_id) |>
  count(side, name = "n_images") |>
  mutate(
    n_lines = map_int(side, \(s) {
      length(read_lines(file.path(lists_dir, "station", str_c(s, "_list.txt"))))
    })
  )

# ---- 7. Bilan ----------------------------------------------------------------
# La règle de troncature, le plafond, ce qui est vérifié, le rôle des listes.
# <Votre code ici>
