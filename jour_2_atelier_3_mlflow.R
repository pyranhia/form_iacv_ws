# =============================================================================
# jour_2_atelier_3_mlflow.R : MLflow, principes
# =============================================================================
# Script à compléter de l'exercice du jour 2, bloc 3. Le script :
#   1. vérifie que R trouve le serveur MLflow local ;
#   2. crée un run factice : un nom, des paramètres, une métrique, un tag et
#      un artefact ;
#   3. retrouve ce run depuis R, puis dans l'interface.
# L'empreinte d'un dossier (dataset_fingerprint()) se calcule au début du
# bloc 4.
# =============================================================================

library(tidyverse)
library(testthat)
library(mlflow)
library(seal)

# ---- 1. Le serveur -----------------------------------------------------------
# Le serveur se lance dans un terminal, depuis un dossier dédié (il y range
# ses runs : mlflow.db et mlartifacts/), par exemple Documents/mlflow_iacv :
#   mlflow server --port 5001 --workers 1
# R le trouve par la variable MLFLOW_TRACKING_URI, définie dans .Renviron
# (vérifiée par check_setup.R).
Sys.getenv("MLFLOW_TRACKING_URI")

# ---- 2. Un run factice -------------------------------------------------------
# Une expérience regroupe des runs que l'on veut comparer. Elle est créée si
# elle n'existe pas.
# <Votre code ici>

# Un run = un entraînement. Le client R n'a pas d'argument pour son nom : on
# le donne par le tag mlflow.runName.
# <Votre code ici>

# Paramètres : ce qu'on a choisi avant l'entraînement. Une valeur par clé,
# enregistrée comme du texte.
# <Votre code ici>

# Métrique : un résultat chiffré, mesuré après. Valeur inventée ici.
# <Votre code ici>

# Tag : une étiquette pour retrouver ou trier les runs.
# <Votre code ici>

# Artefact : un fichier gardé avec le run. Ici un petit fichier texte écrit
# dans un dossier temporaire.
# <Votre code ici>

# Fermer le run.
# <Votre code ici>

# ---- 3. Retrouver le run -----------------------------------------------------
# Depuis R : une ligne par run de l'expérience, ses paramètres, métriques et
# tags dans des colonnes-listes.
# <Votre code ici>

# Puis dans l'interface, à l'adresse de MLFLOW_TRACKING_URI : l'expérience
# iacv_bloc_3, le run essai_factice, ses onglets (Overview, Artifacts).
# Relancer ce script crée un deuxième run du même nom : MLflow ne repère pas
# les doublons, c'est au script de décider quand un run s'enregistre.

# ---- 4. Bilan ----------------------------------------------------------------
# - Expérience : un ensemble de runs à comparer. Run : un entraînement.
# - Paramètre : un choix fait avant. Métrique : un résultat mesuré après.
#   Tag : une étiquette. Artefact : un fichier gardé avec le run.
# - Côté R, rien n'est enregistré automatiquement, et il n'y a pas d'API pour
#   les jeux de données : le jeu se trace par des conventions, comme
#   l'empreinte en tag et le choix du split en paramètres. C'est ce que fait
#   log_viame_run() au bloc 4.
# - Pas de suivi en direct de l'entraînement : on enregistre ce que VIAME
#   laisse à la fin.
