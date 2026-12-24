# TidyMeter Mac Cleaner

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Português](README.pt.md)

[Télécharger la dernière version stable (ZIP)](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) · [Notes de version](https://github.com/yernsun/mac-cleaner/releases/latest) · [Ligne de commande](#ligne-de-commande-et-json) · [FAQ](#faq)

**TidyMeter est un outil gratuit et open source pour analyser l’espace disque et préparer le nettoyage de votre Mac.** Il classe les dossiers et les fichiers volumineux par taille, examine les caches des navigateurs et des outils de développement, et repère les téléchargements en double. Cliquez sur la loupe à côté d’un résultat pour l’afficher dans le Finder.

**Code ouvert · Sans publicité · Sans télémétrie · Sans service en arrière-plan**

TidyMeter fonctionne en lecture seule. Il ne déplace ni ne supprime vos fichiers, ne vide pas la corbeille et ne transmet aucun résultat. Les analyses se déroulent sur votre Mac, sans compte. Vous pouvez [consulter le code source](Sources), [examiner le processus de compilation](.github/workflows/build.yml) ou compiler l’app vous-même.

![TidyMeter Mac Cleaner sous macOS, avec les caches de Chrome, npm, VS Code, Homebrew et pip classés par taille](docs/images/tidymeter-mac-cleaner-fr.png)

*Les captures d’écran utilisent des données fictives. Les tailles illustrent les résultats de l’analyse et ne préjugent pas de l’espace que vous pourrez libérer.*

## Que fait TidyMeter sur votre Mac ?

| Fonctionnement | Ce que vous pouvez vérifier |
| --- | --- |
| Code ouvert | Le [script de compilation](build.sh) compile les fichiers Swift du répertoire [Sources](Sources) avec le SDK de macOS. Il n’installe aucun paquet tiers ni SDK publicitaire. |
| Analyse locale | L’[analyseur de dossiers](Sources/TreeWalk.swift) lit les métadonnées du système de fichiers. Le [module de vérification des téléchargements](Sources/Downloads.swift) lit les fichiers candidats de même taille pour comparer leurs empreintes et exécute `/usr/bin/hdiutil info -plist` pour identifier les images disque montées. |
| Aucun suivi | L’app ne contient ni outil de suivi d’utilisation, ni publicité, ni système de comptes, ni service d’écoute de commandes à distance, ni mécanisme de mise à jour automatique. Consultez le [point d’entrée de l’app](Sources/main.swift) et les [actions du Finder](Sources/App.swift). |
| Aucun historique d’analyse sur disque | Les résultats et la langue choisie dans la barre d’outils restent en mémoire le temps de la session. L’[outil en ligne de commande](Sources/CLI.swift) écrit sur la sortie standard. Vous pouvez enregistrer un rapport si vous le souhaitez. |
| Aucun composant résident | L’app n’installe aucun élément d’ouverture de session, utilitaire privilégié, agent de lancement ou service en arrière-plan. Quittez-la avec ⌘Q pour terminer la session. |

## Installer TidyMeter

| Configuration | Détails |
| --- | --- |
| macOS | Ventura 13 ou version ultérieure |
| Matériel | Une seule app Universal 2 pour les Mac avec puce Apple ou processeur Intel |
| Langues | Français, allemand, anglais, chinois simplifié, chinois traditionnel, espagnol, japonais et portugais |
| Licence | [Apache 2.0](LICENSE) |

### Télécharger l’app Mac

1. [Téléchargez la dernière version stable de TidyMeter (ZIP)](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip). Aucun compte GitHub n’est nécessaire.
2. Pour vérifier l’archive, téléchargez [SHA256SUMS](https://github.com/yernsun/mac-cleaner/releases/latest/download/SHA256SUMS) depuis la [page de cette version](https://github.com/yernsun/mac-cleaner/releases/latest). Dans le dossier contenant les deux fichiers, exécutez `shasum -a 256 -c SHA256SUMS`.
3. Décompressez l’archive et déplacez `TidyMeter Mac Cleaner.app` dans le dossier Applications.

La version `v1.2.0` et les versions compilées localement avec les réglages par défaut portent une signature ad hoc et ne sont pas notariées par Apple. macOS peut bloquer l’ouverture de la copie téléchargée. Une fois les identifiants Apple configurés, les prochaines versions publiées seront signées avec un certificat Developer ID et soumises à Apple pour notarisation. Consultez les [notes de version](https://github.com/yernsun/mac-cleaner/releases) pour vérifier si la version que vous téléchargez a été notariée. Vous pouvez également compiler l’app sur votre Mac à partir du code source.

### Compiler à partir du code source

Sur un Mac équipé de Xcode et de son compilateur Swift, exécutez les commandes suivantes.

```bash
git clone https://github.com/yernsun/mac-cleaner.git
cd mac-cleaner
./build.sh
./test.sh "dist/TidyMeter Mac Cleaner.app"
open "dist/TidyMeter Mac Cleaner.app"
```

Le [workflow GitHub Actions](.github/workflows/build.yml) compile l’app pour les deux architectures à chaque envoi de code, lors des demandes d’intégration vers `main` et à la demande. Il décompresse le ZIP, vérifie la signature de l’app et exécute les tests. L’envoi d’une étiquette Git `vX.Y.Z` correspondant à la version indiquée dans `Resources/Info.plist` déclenche automatiquement la compilation, les tests puis la publication sur GitHub Releases. Les responsables du projet doivent d’abord [configurer les identifiants Apple](docs/NOTARIZATION.md). Si la signature ou la notarisation échoue, la publication de la version associée à cette étiquette s’interrompt.

## Comment libérer de l’espace disque sur un Mac ?

Commencez par **Analyse rapide** (⌘R). L’app examine les emplacements connus des caches et des données d’apps, ainsi que le premier niveau du dossier Téléchargements. Choisissez **Analyser mon dossier** pour une vue d’ensemble de votre dossier de départ ou **Choisir un dossier…** (⌘O) pour examiner un seul projet.

| Ce que vous recherchez | Vue à ouvrir | Points à vérifier |
| --- | --- | --- |
| Caches des navigateurs et des outils de développement | **Caches** | Examinez les caches de Chrome, npm, pip, uv, Homebrew et Xcode. Privilégiez les outils de nettoyage intégrés et conservez les paquets nécessaires hors ligne. |
| Anciens fichiers d’installation | **DMG non montés** | Vérifiez que l’installation est terminée et que l’image disque ne contient pas la seule copie d’un fichier. |
| Téléchargements en double | **Doublons** | Ouvrez le lien vers la copie à conserver avant de sélectionner les copies supplémentaires dans le Finder. |
| Dossiers et fichiers volumineux | **Dossiers** et **Fichiers volumineux** | Parcourez les sous-dossiers ou affichez les fichiers qui occupent au moins 100 Mo dans toute l’arborescence analysée. |
| Disques Docker, modèles d’IA locaux et sauvegardes | **À vérifier de près** | Vérifiez les dépendances et les options de restauration. Ces éléments sont exclus du total « À vérifier en priorité ». |

Par exemple, si un projet prend plus de place après une compilation, sélectionnez son dossier et ouvrez le sous-dossier le plus volumineux. Cliquez sur la loupe pour afficher un élément dans le Finder. Après avoir archivé ou supprimé vous-même des fichiers, cliquez sur **Relancer l’analyse** pour mesurer la différence.

## Comment fonctionne la recherche de doublons ?

Au premier niveau du dossier Téléchargements, l’analyse rapide regroupe les fichiers locaux de même taille à partir de 1 Mo, puis compare leurs empreintes SHA-256. TidyMeter suggère une copie à conserver par groupe et répertorie les autres. **Sélectionner dans le Finder** sélectionne uniquement les copies supplémentaires affichées. Vérifiez leurs noms et leur usage avant de décider lesquelles supprimer.

![Recherche de doublons dans TidyMeter en mode sombre, avec des exemples de copies supplémentaires, les fichiers à conserver et leurs tailles](docs/images/tidymeter-duplicate-finder-fr.png)

La recherche de doublons ignore les images disque portant l’extension `.dmg`, les fichiers ayant plusieurs liens physiques et les fichiers disponibles uniquement dans le cloud. L’analyse d’un dossier mesure les tailles sans rechercher de doublons sur l’ensemble du disque.

## Ligne de commande et JSON

L’outil en ligne de commande est inclus dans l’app. Les exemples suivants s’exécutent à la racine du dépôt après une compilation locale.

```bash
tidymeter="./dist/TidyMeter Mac Cleaner.app/Contents/MacOS/TidyMeter"

# Examiner les caches, les images disque non montées et les téléchargements en double.
"$tidymeter" --quick --lang fr

# Afficher les dossiers et les fichiers les plus volumineux dans Documents.
"$tidymeter" --scan "$HOME/Documents"

# Enregistrer un rapport de dossier au format JSON.
"$tidymeter" --scan "$HOME/Downloads" --json > downloads.json
```

Les deux commandes acceptent `--json` et `--lang system|en|zh-Hans|zh-Hant|ja|de|fr|es|pt`. L’interface graphique reprend par défaut la langue du système. Le menu en forme de globe permet de changer la langue pour la session en cours sans relancer l’analyse. En ligne de commande, l’outil utilise la langue du système, sauf si vous précisez `--lang`.

- Pour une analyse de dossier, la sortie texte affiche jusqu’à 25 dossiers et 25 fichiers. Le rapport JSON inclut tous les éléments qui atteignent le seuil d’affichage de 100 Mo, avec des tailles exprimées en octets.
- Dans le rapport JSON de l’analyse rapide, les clés de `items` restent `cache`, `image`, `duplicate` et `review`, quelle que soit la langue choisie.
- Les rapports JSON peuvent contenir des chemins complets et des noms de fichiers. Vérifiez leur contenu avant de les partager.

## FAQ

### TidyMeter est-il gratuit ?

Oui. TidyMeter vous permet d’examiner gratuitement l’utilisation du disque et de préparer un nettoyage manuel de votre Mac. Le code source est disponible sous licence Apache 2.0. L’app ne propose ni formule payante ni achat intégré.

### Comment vérifier l’absence de porte dérobée ou d’activité réseau cachée ?

Examinez le [code de l’app](Sources) et le [workflow de compilation](.github/workflows/build.yml) à la révision Git que vous comptez utiliser. L’app n’intègre aucun client réseau ni mécanisme de téléchargement de code distant. Pour contrôler l’intégrité du ZIP, utilisez le fichier `SHA256SUMS` publié avec la même version sur [GitHub Releases](https://github.com/yernsun/mac-cleaner/releases/latest). La commande `shasum -a 256 -c SHA256SUMS` vérifie uniquement cette archive. Vous pouvez aussi compiler directement le code que vous avez examiné.

### Comment désinstaller TidyMeter ?

Quittez TidyMeter et placez `TidyMeter Mac Cleaner.app` dans la corbeille. Il n’y a aucun service auxiliaire à désinstaller ni base de données d’analyses à supprimer. Si vous n’en avez plus besoin, supprimez séparément les archives ZIP et les rapports que vous avez enregistrés. macOS peut conserver les informations habituelles sur les fenêtres, les autorisations ou les diagnostics.

### TidyMeter supprime-t-il automatiquement les fichiers inutiles ?

Non. TidyMeter indique ce qui occupe de l’espace et affiche les éléments dans le Finder. Vous décidez quand vider le cache d’un navigateur, supprimer un programme d’installation ou vider la corbeille.

### Pourquoi le total d’un dossier dépasse-t-il la somme des tailles affichées ?

Ce total inclut les éléments de moins de 100 Mo. Chaque dossier comprend aussi ses sous-dossiers. Additionner les tailles de plusieurs niveaux revient donc à compter certaines données plusieurs fois. L’analyse mesure les blocs alloués sur le disque, reste sur un seul volume et ne suit pas les liens symboliques. Chaque fichier ayant plusieurs liens physiques ne compte qu’une fois par parcours.

### Pourquoi ai-je récupéré moins d’espace que la taille des fichiers supprimés ?

Les fichiers dans la corbeille, les blocs partagés APFS et les instantanés locaux peuvent encore occuper de l’espace. L’estimation de l’espace disponible fournie par macOS inclut déjà l’espace libre. Consultez les guides Apple sur la [capacité du disque](https://support.apple.com/guide/disk-utility/dskutl1005/mac) et les [instantanés locaux de Time Machine](https://support.apple.com/en-us/102154).

### Pourquoi certains dossiers sont-ils en lecture partielle ?

Les autorisations de macOS, les dossiers hors ligne et les fichiers modifiés pendant une analyse peuvent limiter les résultats. Ouvrez **Détails de l’analyse** pour voir les chemins ignorés. Le Terminal et l’interface graphique peuvent disposer d’autorisations différentes. **Examiner la corbeille** couvre uniquement la corbeille du dossier de départ de l’utilisateur actuel.

## Développement

TidyMeter utilise Swift et SwiftUI. Les traductions et les demandes d’autorisation localisées se trouvent dans [Resources](Resources). Les tests vérifient la concordance des clés de traduction et des paramètres de formatage, la sortie localisée de l’outil en ligne de commande et le calcul de l’espace occupé. Pour régénérer les captures d’écran sous macOS, exécutez `./Tools/screenshots.sh`. Le rendu utilise les [données d’exemple](Tools/Preview.swift) et les vues SwiftUI de l’app.
