# =============================================================================
# jour_2_atelier_5_bout_en_bout.R : de bout en bout sur votre export
# À rendre : déposez ce script dans la boîte kDrive IACV à la fin du bloc,
# dans l'état où il est. C'est la trace des quatre objectifs de la formation.
# =============================================================================
# Script à écrire de l'exercice du jour 2, bloc 5. Il reprend les scripts des
# blocs précédents, sur votre export :
#   0. inventorier et contrôler les métadonnées (inventory_files(),
#      check_metadata()) ;
#   1. lire et contrôler l'export (read_viame_csv(), validate_viame(),
#      find_duplicate_images()) ;
#   2. découper par cluster de tracks (make_split(), check_leakage()) ;
#   3. tronquer le train (truncate_train()), réduire la validation et le
#      test ;
#   4. écrire les listes et lancer viame train ;
#   5. enregistrer le run dans MLflow (log_viame_run()), puis le comparer au
#      run par station du bloc 4 ;
#   6. noter les ajustements.
# Les consignes et le code de la réduction de la validation et du test sont
# dans les notes du jour 2. Il n'y a pas de solution : c'est votre export, et
# vos décisions.
# =============================================================================
