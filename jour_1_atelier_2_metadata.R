# =============================================================================
# jour_1_atelier_2_metadata.R : inventaire et contrôle des métadonnées
# =============================================================================
# Script à compléter : lister les fichiers, repérer les dossiers à qui il
# manque une métadonnée indispensable, et dire quoi corriger dans la table.
# Travaille l'objectif 1 de la formation (inventaire et métadonnées).
#
# Données : la copie locale de FishTrack23, faite par
# jour_1_atelier_1_organiser.R (déjà lancé), et la table de
# métadonnées tenue à la main, fournie avec seal. Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)
library(here)

data_dir <- here("data", "fishtrack23")

# La table tenue à la main, copiée à côté de l'arborescence
meta_file <- here("data", "fishtrack23_metadata_manual.csv")
file.copy(
  system.file("extdata", "fishtrack23_metadata.csv", package = "seal"),
  meta_file
)

# ---- 1. Inventaire -----------------------------------------------------------
# files : une ligne par fichier, puis le nombre de fichiers par extension.
# <Votre code ici>

# ---- 2. Métadonnées indispensables -------------------------------------------
# meta : la table, toutes colonnes en texte. required : les métadonnées
# indispensables, et pourquoi en commentaire.
# <Votre code ici>

# ---- 3. Dossiers incomplets, à la main ---------------------------------------
# files_meta : chaque fichier avec les métadonnées de son dossier.
# <Votre code ici>

# missing_hand : une ligne par dossier et par métadonnée indispensable
# manquante.
# <Votre code ici>

# ---- 4. La même chose avec check_metadata() ----------------------------------
# missing, comparé à missing_hand quel que soit l'ordre.
# <Votre code ici>

# Pour aller plus loin : une extension en majuscules.
# <Votre code ici>

# ---- 5. Ce qu'il faut corriger dans la table ---------------------------------
# Les lignes de la table sans dossier, à rapprocher de missing.
# <Votre code ici>

# Pour chaque trou : ce qu'il faut corriger dans la table.
# <Votre code ici>
