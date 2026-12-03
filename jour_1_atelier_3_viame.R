# =============================================================================
# jour_1_atelier_3_viame.R : lire et contrôler un export VIAME
# À rendre : une fois complété, déposez ce script dans la boîte kDrive IACV.
# =============================================================================
# Script à compléter : lire les exports, les contrôler avec
# validate_viame(), puis justifier en commentaire ce qu'on garde, retire ou
# signale. Trace de l'objectif 2 de la formation (import et anomalies).
#
# Données : la copie locale de FishTrack23, faite par
# jour_1_atelier_1_organiser.R (à lancer d'abord). Dawkins et al.,
# WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(seal)
library(here)

# ---- 1. Lecture --------------------------------------------------------------
data_dir <- here("data", "fishtrack23")

csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
length(csv_files)

x <- read_viame_csv(csv_files)

# summary et problems.
# <Votre code ici>

# La forme des image_id, puis les longueurs manquantes.
# <Votre code ici>

# ---- 2. Contrôle -------------------------------------------------------------
# v : le contrôle, sans liste d'espèces (pas de labels.txt). Puis le rapport
# et ses règles de niveau erreur.
# <Votre code ici>

# Pour un prochain export, que faire des erreurs ?
# <Votre code ici>

# ---- 3. Les tracks d'une seule frame -----------------------------------------
# single : les tracks signalés. Puis leurs boîtes, et la dernière frame
# annotée de leur vidéo. Les images font 1920 x 1080 pixels.
# <Votre code ici>

# Leurs boîtes dans le cadre de l'image. L'axe vertical est inversé : dans
# une image, l'origine est en haut à gauche.
x$detections |>
  semi_join(single, by = c("video", "track_id")) |>
  ggplot() +
  # Le cadre de l'image, 1920 x 1080 pixels
  annotate(
    "rect",
    xmin = 0,
    xmax = 1920,
    ymin = 0,
    ymax = 1080,
    fill = NA,
    colour = "grey50"
  ) +
  geom_rect(
    aes(
      xmin = bb_left,
      xmax = bb_right,
      ymin = bb_top,
      ymax = bb_bottom,
      colour = factor(track_id)
    ),
    fill = NA
  ) +
  # L'origine des coordonnées est en haut à gauche de l'image
  scale_y_reverse() +
  coord_fixed() +
  labs(x = "x (pixels)", y = "y (pixels)", colour = "track_id")

# Ces tracks : les garder, les retirer ou les signaler ? Pourquoi ?
# <Votre code ici>

# ---- 4. Les coordonnées négatives --------------------------------------------
# neg : les détections signalées par out_of_image.
# <Votre code ici>

neg |>
  summarise(
    left = sum(bb_left < 0),
    top = sum(bb_top < 0),
    min_coord = min(bb_left, bb_top)
  )

neg |>
  count(video)

# Ces lignes : les garder, les retirer ou les signaler ? Pourquoi ?
# <Votre code ici>

# Pour aller plus loin : les dépassements à droite et en bas, que la règle ne
# voit pas. Code de la règle : seal:::check_out_of_image
# <Votre code ici>

# ---- 5. Bilan ----------------------------------------------------------------
# Ce qui est retiré, gardé et signalé.
# <Votre code ici>

# Les track_id présents dans plusieurs vidéos.
# <Votre code ici>
