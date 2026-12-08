# =============================================================================
# jour_2_atelier_1_split.R : construire un split robuste
# =============================================================================
# Script à compléter : split par station, par listes imposées, et
# vérification qu'aucun groupe n'est dans deux jeux. Split emboîté et coupure
# temporelle en démonstration. Avec le script de troncature, travaille
# l'objectif 3 de la formation (split, ré-échantillonnage, fuite).
#
# Données : l'extrait de FishTrack23 copié dans data/ au jour 1, et la table
# de métadonnées du jour 1. Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(here)
library(seal)

# ---- 1. Les données, comme à la fin du jour 1 -------------------------------
# Sans SEFSC-SeaMap-761901310-Cam2-1, comme dans les entraînements de
# référence.
data_dir <- here("data", "fishtrack23")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
csv_files <- csv_files[!str_detect(csv_files, "SEFSC-SeaMap-761901310-Cam2-1")]

x <- read_viame_csv(csv_files)

# La table de métadonnées écrite au jour 1.
meta <- read_csv(
  here("data", "fishtrack23_metadata.csv"),
  col_types = cols(.default = col_character())
)
det <- join_metadata(x$detections, meta)

# Les clusters : make_split() s'arrête si une unité coupe un cluster.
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

# Les espèces de chaque station. Code fourni.
det |>
  count(vessel, station, species)

# ---- 2. Split par station (référence) ----------------------------------------
# split_station : test et validation imposés, et pourquoi en commentaire.
# Puis les détections par côté.
# <Votre code ici>

# La table du split
# <Votre code ici>

# ---- 3. Aucun groupe dans deux jeux ? ----------------------------------------
# leak_station : track, cluster et station, puis sa table shared.
# <Votre code ici>

# Pour aller plus loin : check_leakage, puis seal:::count_shared

# ---- 4. Les espèces de chaque jeu --------------------------------------------
# Code fourni.
leak_station$species |>
  filter(n > 0) |>
  ggplot(aes(x = n, y = species)) +
  geom_col() +
  facet_wrap(vars(side)) +
  labs(x = "Nombre de détections", y = NULL)

# Les espèces en test, en validation, et seulement en train.
# <Votre code ici>

# ---- 5. Split emboîté (démonstration) ---------------------------------------
# Code fourni.
# - test : IFREMER-Trawl, le bateau tenu à l'écart ;
# - validation : 761901310, une station SeaMap.
split_nested <- make_split(
  det,
  split_unit = c("vessel", "station"),
  prop_test = 0,
  test_units = "IFREMER-Trawl",
  val_units = "761901310",
  seed = 1
)

split_nested |>
  distinct(vessel, station, side)

leak_nested <- check_leakage(
  split_nested,
  units = c("track", "cluster_id", "station", "vessel")
)
leak_nested$shared

leak_nested$species |>
  filter(n > 0)

# ---- 6. Bilan ----------------------------------------------------------------
# Les unités, les listes imposées, ce qui est vérifié, les limites.
# <Votre code ici>

# ---- 7. La coupure temporelle (démonstration) --------------------------------
# Code fourni. FishTrack23 n'a pas de dates : une date inventée par station.
dates <- tribble(
  ~station            , ~date        ,
  "761901309"         , "2019-05-14" ,
  "761901310"         , "2019-05-15" ,
  "Feb-Tules"         , "2020-02-19" ,
  "April-Tules"       , "2020-04-22" ,
  "June-SpiderBlocks" , "2020-06-17" ,
  "GP024711"          , "2021-02-09"
) |>
  mutate(date = as.Date(date))

det_dated <- det |>
  left_join(dates, by = "station")

# Deux dates : train avant la première, validation entre les deux, test après
cutoffs <- as.Date(c("2020-06-01", "2021-01-01"))
split_time <- make_split(
  det_dated,
  split_unit = "station",
  cutoff = cutoffs
)

split_time |>
  distinct(station, date, side) |>
  ggplot(aes(
    x = date,
    y = fct_reorder(station, as.numeric(date)),
    colour = side
  )) +
  geom_vline(xintercept = cutoffs, linetype = "dashed") +
  geom_point(size = 3) +
  labs(x = "Date de la station", y = NULL, colour = "Côté")
