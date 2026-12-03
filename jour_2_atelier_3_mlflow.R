# =============================================================================
# jour_2_atelier_3_mlflow.R : MLflow, principes
# =============================================================================
# Script à compléter : vérifier que R trouve le serveur, créer un run
# factice, le retrouver.
# =============================================================================

library(tidyverse)
library(testthat)
library(here)
library(mlflow)
library(seal)

# ---- 1. Le serveur -----------------------------------------------------------
# Serveur lancé dans un terminal, depuis un dossier dédié :
#   mlflow server --port 5001 --workers 1
Sys.getenv("MLFLOW_TRACKING_URI")

# ---- 2. Un run factice -------------------------------------------------------
# L'expérience iacv_bloc_3, puis un run nommé essai_factice.
# <Votre code ici>

# Paramètres : choisis avant l'entraînement
# <Votre code ici>

# Métrique : mesurée après (valeur inventée)
# <Votre code ici>

# Tag : une étiquette
# <Votre code ici>

# Artefact : un fichier gardé avec le run
# <Votre code ici>

# Fermer le run.
# <Votre code ici>

# ---- 3. Retrouver le run -----------------------------------------------------
# runs : les runs de iacv_bloc_3, avec leur nom, statut et heure de début.
# <Votre code ici>

# Puis dans l'interface, à l'adresse de MLFLOW_TRACKING_URI.
