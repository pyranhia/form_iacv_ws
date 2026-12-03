# =============================================================================
# jour_1_atelier_1_organiser.R : écrire la table de métadonnées, la joindre
# =============================================================================
# Script à compléter de l'exercice du jour 1, bloc 1 (objectif 1). Le script :
#   1. lit les noms des vidéos de FishTrack23 ;
#   2. en déduit le bateau et la station de chaque vidéo ;
#   3. écrit la table de métadonnées dans un fichier, à côté des données ;
#   4. la joint aux détections, à la main, puis avec join_metadata().
#
# Données : l'extrait de FishTrack23 fourni avec seal, un dossier par vidéo
# (13 vidéos, dont une sans détection). Dawkins et al., WACV 2024, CC BY 4.0.
# =============================================================================

library(tidyverse)
library(testthat)
library(seal)

# ---- 1. Les vidéos -----------------------------------------------------------
# Un dossier par vidéo, qui porte le nom de la vidéo. On part des dossiers,
# pas des détections : une vidéo sans détection a aussi sa ligne dans la
# table.
data_dir <- system.file("extdata", "fishtrack23", package = "seal")
# videos : les noms des dossiers de data_dir, sans leur chemin.
# <Votre code ici>

# ---- 2. Le bateau et la station, lus dans le nom ----------------------------
# Pas de table de métadonnées fournie : on la déduit des noms. Chaque
# plateforme nomme ses vidéos à sa façon :
#   - chalut Ifremer : code GP (IFREMER-Trawl-GP024711-F1191) ;
#   - SeaMap : numéro de déploiement (SEFSC-SeaMap-761901309-Cam1-3) ;
#   - CDFW : mois et site, suivis d'un numéro (CDFW-LakeCam-April-Tules1).
# Le bateau est la plateforme : les deux premiers morceaux du nom.
# meta : une ligne par vidéo, colonnes video, vessel et station.
# <Votre code ici>

# Une règle de lecture qui ne marche pas donne NA, sans message : on vérifie
# qu'aucune case n'est vide.
# <Votre code ici>

# Combien de vidéos par bateau et par station ?
# <Votre code ici>

# ---- 3. La table, écrite à côté des données ----------------------------------
# Les métadonnées vivent dans une table à part, pas dans le CSV VIAME ni
# seulement dans les noms : on les retrouve sans relire les noms, et on peut
# y ajouter ce que le nom ne dit pas (date, zone, campagne).
# Ici dans un dossier temporaire. Dans votre projet, ce fichier irait à côté
# de l'arborescence des données, pas dedans.
meta_file <- file.path(tempdir(), "fishtrack23_metadata.csv")
# Écrire meta dans meta_file.
# <Votre code ici>

# On la relit comme on le fera les fois suivantes. Toutes les colonnes en
# texte : sinon read_csv() pourrait lire un numéro de déploiement comme un
# nombre.
# <Votre code ici>

# ---- 4. Les détections -------------------------------------------------------
# Un CSV VIAME par vidéo, dans son dossier. read_viame_csv() donne le nom de
# la vidéo à chaque détection (nom du fichier sans extension).
csv_files <- list.files(
  data_dir,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)
x <- read_viame_csv(csv_files)
det <- x$detections

# ---- 5. La jointure, à la main -----------------------------------------------
# Une jointure échoue d'abord sur la clé : casse, extension, espace en trop.
# On regarde donc ce qui ne s'apparie pas, dans les deux sens.

# Vidéos des détections sans ligne dans la table : leurs détections
# n'auraient ni bateau ni station.
# <Votre code ici>

# Vidéos de la table sans détection : sans gravité pour le split, mais
# souvent l'autre moitié d'une faute de frappe.
# <Votre code ici>

# Une ligne par vidéo dans la table : sinon left_join() copierait les
# détections d'une vidéo écrite deux fois.
# <Votre code ici>

# det_meta : meta joint à det avec left_join().
# <Votre code ici>

# Même nombre de lignes qu'avant la jointure, et chaque détection a son
# bateau et sa station.
# <Votre code ici>

# ---- 6. La même chose avec join_metadata() -----------------------------------
# join_metadata() fait ces contrôles et la jointure. Elle s'arrête si une
# vidéo des détections n'a pas de métadonnées, ou en a plusieurs.
# det_seal : la même jointure avec join_metadata(), comparée à det_meta.
# <Votre code ici>

# Détections par bateau et par station.
# <Votre code ici>

# ---- 7. Bilan ----------------------------------------------------------------
# - Bateau et station ne sont pas dans le CSV VIAME : on les déduit du nom
#   de la vidéo, une règle par plateforme, et on vérifie qu'aucune case ne
#   reste vide.
# - La table est un fichier à part, une ligne par vidéo, avec le nom de la
#   vidéo comme clé.
# - Avant de joindre, on regarde ce qui ne s'apparie pas, dans les deux sens.
