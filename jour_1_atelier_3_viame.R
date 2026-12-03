# =============================================================================
# jour_1_atelier_3_viame.R : lire et contrôler un export VIAME
# =============================================================================
# Script à compléter de l'exercice du jour 1, bloc 3 (objectif 2). Le script :
#   1. lit les exports VIAME de FishTrack23 ;
#   2. les contrôle avec validate_viame() ;
#   3. justifie en commentaire ce qu'on garde, retire ou signale.
# C'est la trace de l'objectif 2, à déposer dans la boîte kDrive IACV.
#
# Données : l'extrait de FishTrack23 fourni avec seal, un CSV par vidéo
# (13 vidéos). Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(seal)

# ---- 1. Les fichiers ---------------------------------------------------------
# Un CSV par vidéo, dans un dossier par vidéo. On garde les 13 : contrôler un
# export ne dépend pas du split.
data_dir <- system.file("extdata", "fishtrack23", package = "seal")
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
length(csv_files)

# ---- 2. Lecture --------------------------------------------------------------
x <- read_viame_csv(csv_files)

# Une ligne par fichier : lignes lues, lignes #, détections.
# <Votre code ici>

# Lignes rejetées à la lecture (nombre de champs, champ non numérique,
# image_id inattendu).
# <Votre code ici>

# La forme des image_id : colonne id_form des détections.
# <Votre code ici>

x$detections |>
  select(video, track_id, frame_id, timestamp_us, species, confidence)

# length_cm vaut -1 dans le CSV quand la longueur n'est pas mesurée : c'est
# une valeur manquante, lue NA.
# Combien de longueurs manquantes ?
# <Votre code ici>

# Les paires espèce/score en format long : une ligne par paire.
x$pairs

# ---- 3. Validation -----------------------------------------------------------
# Pas de labels.txt pour FishTrack23 : la règle unknown_species n'est pas
# vérifiée (n = NA dans le rapport).
# v : le contrôle de x avec validate_viame().
# <Votre code ici>

# Une ligne par règle, avec le nombre d'éléments signalés.
# <Votre code ici>

# ---- 4. Les erreurs ----------------------------------------------------------
# Les règles de niveau erreur.
# <Votre code ici>

# Et si le prochain export avait des erreurs ?
# Boîte sans surface, puis lignes en double : garder, retirer ou signaler, et
# pourquoi.
# <Votre code ici>

# ---- 5. Les tracks d'une seule image -----------------------------------------
# single : les lignes de v$details de la règle single_frame_track.
# <Votre code ici>

# Leurs boîtes. Les images font 1920 × 1080 pixels.
# <Votre code ici>

# La dernière frame annotée de la vidéo.
# <Votre code ici>

# Ces tracks : les garder, les retirer ou les signaler ? Pourquoi ?
# <Votre code ici>

# ---- 6. Les coordonnées négatives --------------------------------------------
# neg : les détections signalées par la règle out_of_image.
# <Votre code ici>

# Quel bord, et de combien ? Une ligne peut dépasser à gauche et en haut.
# <Votre code ici>

# Dans quelles vidéos ?
# <Votre code ici>

# Extension.
# Ce que la règle ne voit pas : le CSV ne donne pas la taille de l'image,
# donc un dépassement à droite ou en bas passe inaperçu. Ici, on la connaît.
# Combien de boîtes dépassent à droite, puis en bas ?
# <Votre code ici>

# Ces lignes : les garder, les retirer ou les signaler ? Pourquoi ?
# <Votre code ici>

# Extension : lire le code de la règle dans seal.
# seal:::check_out_of_image

# ---- 7. Bilan ----------------------------------------------------------------
# Ce qui est retiré, gardé et signalé.
# <Votre code ici>
#
# Points à discuter :
# - Clé de track : les track_id présents dans plusieurs vidéos.
# <Votre code ici>
# - Tracks d'une seule image dans des dossiers par station : anomalie, ou
#   façon d'annoter (une seule boîte par poisson) ?
# - Images présentes dans deux dossiers : la même image peut finir dans deux
#   jeux du split.
# - Forme « temps » (00:00:12.200000) dans FishTrack23 contre forme « image »
#   (frame000001.jpg) dans vos exports : le nom de la vidéo vient alors du
#   nom du fichier ou du dossier.

# ---- 8. Sur votre export -----------------------------------------------------
# Même script : remplacer data_dir dans la section 1 par le dossier d'un de
# vos exports, puis tout relancer. Sections 5 et 6 : adapter la taille des
# images et les commentaires à ce que vous trouvez.
