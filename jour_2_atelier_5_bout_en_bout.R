# =============================================================================
# jour_2_atelier_5_bout_en_bout.R : de bout en bout sur votre export
# =============================================================================
# Script à écrire : la chaîne complète sur votre export, en reprenant les
# scripts des blocs précédents. Les consignes sont dans les notes du jour 2
# (« De bout en bout sur votre export »). Il n'y a pas de solution : c'est
# votre export, et vos décisions. Travaille les quatre objectifs de la
# formation.
#
# À rendre : déposez ce script dans la boîte kDrive IACV à la fin du bloc,
# dans l'état où il est. Ce qui n'a pas tourné est noté à la section 7.
# =============================================================================

library(tidyverse)
library(testthat)
library(here)
library(seal)

# Dossier de travail : table de métadonnées, listes, run, images écartées
work_dir <- here("data", "bloc_5")
# Votre export (ici, l'export FishTrack23 de secours, décompressé depuis
# l'archive du kDrive)
export_dir <- here("data", "fishtrack23_export")
lists_dir <- file.path(work_dir, "lists")

# Les mêmes dossiers vus par VIAME. Ici, ceux de l'instance de la répétition :
# à remplacer par ceux de la machine VIAME, au moment de l'entraînement.
viame_export_dir <- "/home/ubuntu/prep-robin-ifremer/data/fishtrack23_images"
viame_lists_dir <- "/home/ubuntu/iacv_bloc5/lists"

# ---- 1. Inventorier et contrôler les métadonnées ----------------------------
# <Votre code ici>

# ---- 2. Lire et contrôler l'export ------------------------------------------
# <Votre code ici>

# ---- 3. Découper par cluster de tracks --------------------------------------
# seed : la graine, une fois pour tout le script.
# split : la sortie de make_split().
# leak : la sortie de check_leakage().
# <Votre code ici>

# Code fourni : composition de chaque côté, en parts
leak$species |>
  mutate(side = factor(side, levels = c("train", "validation", "test"))) |>
  ggplot(aes(x = side, y = n, fill = species)) +
  geom_col(position = "fill")

# Code fourni : une barre par côté pour chaque espèce
leak$species |>
  mutate(side = factor(side, levels = c("train", "validation", "test"))) |>
  ggplot(aes(x = species, y = n, fill = side)) +
  geom_col(position = "dodge") +
  coord_flip()

# ---- 4. Tronquer le train, réduire la validation et le test -----------------
# Code fourni au bloc 2. Une ligne par image et par espèce, puis le nombre
# d'images par espèce, de la plus courante à la plus rare.
images_species <- split |>
  filter(side == "train", !is.na(species)) |>
  distinct(video, frame_id, species)

images_species |>
  count(species, name = "n_images", sort = TRUE)

# cap : le plafond, et pourquoi en commentaire.
# split_cut : le train tronqué avec truncate_train().
# <Votre code ici>

# Code fourni au bloc 2 : images du train par espèce, avant et après
split_cut |>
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
  filter(split_cut, side != "train"),
  filter(split, side != "train")
)

# Réduire la validation et le test : code fourni. Exception pour la
# démonstration, l'évaluation finale de VIAME prend environ 7 s par image
# de validation et de test. Le train ne change pas.

# Nombre d'images tirées par espèce, de chaque côté : à ajuster pour arriver
# à une vingtaine d'images par côté
n_per_species <- 4

# Tirage des images de la validation et du test, espèce par espèce
set.seed(seed)
kept_images <- split_cut |>
  filter(side != "train") |>
  distinct(side, file, image_id, species) |>
  group_by(side, species) |>
  slice_sample(n = n_per_species) |>
  ungroup() |>
  # Une image tirée pour deux espèces ne compte qu'une fois
  distinct(side, file, image_id)

# Le train ne change pas ; une image tirée garde toutes ses détections
split_small <- bind_rows(
  filter(split_cut, side == "train"),
  semi_join(split_cut, kept_images, by = c("side", "file", "image_id"))
)

# Nombre d'images de chaque côté
split_small |>
  distinct(side, file, image_id) |>
  count(side)

# ---- 5. Écrire les listes et lancer l'entraînement --------------------------
# <Votre code ici>

# ---- 6. Enregistrer le run dans MLflow --------------------------------------
# <Votre code ici>

# ---- 7. Noter les ajustements -----------------------------------------------
# Ce qui a coincé sur vos données, et ce qui n'a pas tourné.
# - Petit correctif :
# - Question pour la séance de suivi :
# - Évolution :
