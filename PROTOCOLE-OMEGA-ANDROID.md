# PROTOCOLE OMEGA — Vérification Android NEBULA

## Règle fondamentale
Ne jamais déclarer un APK prêt parce que le workflow Godot validation est vert. Seul le workflow **NEBULA Android APK**, avec un artifact APK non vide, prouve la compilation.

## Diagnostic obligatoire avant chaque modification
1. Lire la dernière exécution du workflow Android (ID, commit, statut), ses jobs et le journal de l'étape échouée.
2. Comparer avec l'exécution précédente. Identifier si l'erreur est nouvelle ou répétée.
3. Énoncer une hypothèse falsifiable et un test spécifique avant toute modification.
4. Ne changer qu'une cause à la fois; préserver une référence du commit précédent.
5. Ne pas réappliquer une correction déjà tentée sans nouvelle preuve.
6. Vérifier successivement : outils Java/Android présents; chemins réellement lus par Godot; version des build-tools; import; export; fichier APK non vide; artifact GitHub publié.
7. Après le commit, vérifier le nouveau run Android et son artifact. En cas d'échec, reprendre les logs automatiquement avant toute autre modification.
8. Ne pas annoncer « corrigé » ni « APK disponible » tant que la preuve correspondante n'existe pas.

## Diagnostic vérifié le 27 novembre 2026
- Run Android 45926498846 : échec, job 140268911298.
- Les étapes « Configure Android SDK paths for Godot » et « Import resources » ont réussi.
- L'étape « Export Android debug APK » a échoué.
- Log : `A valid Java SDK path is required in Editor Settings.`
- Log : `Could not find version of build tools that matches Target SDK, using 33.0.2`.
- Java détecté : `/usr/lib/jvm/java-17-openjdk-amd64`; Android SDK détecté : `/usr/lib/android-sdk`.
- Hypothèse à tester : les paramètres injectés dans `editor_settings-4.tres` ne sont pas lus par Godot au moment de l'export, ou le format/les clés ne conviennent pas. Vérifier leur lecture effective et la compatibilité SDK avant de modifier davantage.

## Critère de livraison
Workflow Android vert ET fichier `build/NEBULA-debug.apk` non vide ET artifact `NEBULA-Android-debug` disponible. L'installation sur téléphone reste un test distinct.
