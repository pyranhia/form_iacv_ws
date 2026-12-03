# =============================================================================
# jour_1_atelier_2_metadata.R : inventaire et contrôle des métadonnées
# =============================================================================
# Script à compléter de l'exercice du jour 1, bloc 2 (objectif 1). Le script :
#   1. liste tous les fichiers de l'arborescence ;
#   2. choisit les métadonnées indispensables ;
#   3. repère à la main les fichiers à qui il en manque une, puis compare
#      avec check_metadata() ;
#   4. dit, pour chaque trou, ce qu'il faut corriger dans la table.
# C'est la trace de l'objectif 1, à déposer dans la boîte kDrive IACV.
#
# Données : la copie de FishTrack23 fournie avec seal (13 dossiers, un par
# vidéo) et sa table de métadonnées, une ligne par dossier. C'est la table du
# bloc 1, tenue à la main depuis : elle a des trous. Dawkins et al.,
# WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)

# ---- 1. Chemins des données --------------------------------------------------
# system.file() retrouve un fichier installé avec le package, quel que soit le
# poste. La table est à côté de l'arborescence, pas dedans.
data_dir <- system.file("extdata", "fishtrack23", package = "seal")
meta_file <- system.file(
  "extdata",
  "fishtrack23_metadata.csv",
  package = "seal"
)

# ---- 2. Inventaire -----------------------------------------------------------
# Une ligne par fichier : chemin relatif, nom, extension, taille en octets.
# Aucun fichier n'est ouvert.
# files : l'inventaire de data_dir.
# <Votre code ici>

# Combien de fichiers de chaque type ?
# Les vidéos sont des fichiers vides (0 octet) : l'inventaire ne les lit pas.
# <Votre code ici>

# ---- 3. Table des métadonnées ------------------------------------------------
# Une ligne par dossier : bateau, station, type de caméra. Toutes les
# colonnes en texte : un numéro de déploiement reste un identifiant, pas un
# nombre.
meta <- read_csv(meta_file, col_types = cols(.default = col_character()))
meta

# ---- 4. Métadonnées indispensables -------------------------------------------
# required : les métadonnées indispensables, et pourquoi en commentaire.
# <Votre code ici>

# ---- 5. Fichiers à qui il en manque une, à la main ---------------------------
# Le dossier d'un fichier : la partie du chemin avant le dernier "/".
# Chaque fichier reçoit la ligne de son dossier. Un dossier sans ligne dans la
# table reçoit NA partout.
# files_meta : files, avec la colonne folder et les métadonnées de son dossier.
# <Votre code ici>

# Une ligne par fichier et par métadonnée indispensable, puis seulement les
# cases vides.
# missing_hand : colonnes path, folder et metadata.
# <Votre code ici>

# ---- 6. La même chose avec check_metadata() ----------------------------------
# missing : le même contrôle avec check_metadata().
# <Votre code ici>

# Mêmes lignes, quel que soit l'ordre.
# <Votre code ici>

# Extension : un cas limite, une extension en majuscules. Les caméras
# écrivent souvent .MP4 ou .JPG. inventory_files() garde la casse : sans
# précaution, count(extension) compte mp4 et MP4 sur deux lignes.
# Un test_that() : deux extensions dans l'inventaire, une seule avec tolower().
# <Votre code ici>

# ---- 7. Ce qu'il faut corriger dans la table ---------------------------------
# Une ligne par dossier et par métadonnée manquante, avec le nombre de
# fichiers concernés.
# <Votre code ici>

# L'autre sens : les lignes de la table qui ne correspondent à aucun dossier.
# check_metadata() part des fichiers et ne les voit pas.
# <Votre code ici>

# Pour chaque trou : ce qu'il faut corriger dans la table.
# <Votre code ici>
# Une table tenue à la main dérive : ce contrôle se relance à chaque ajout de
# données.
