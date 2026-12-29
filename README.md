# Reconnaissance vocale par apprentissage — version Octave

Reconnaître qui parle, ou quel mot est prononcé, à partir de quelques enregistrements de deux secondes. Le projet tourne avec [GNU Octave](https://octave.org), gratuit, et reste compatible MATLAB. Il n'a besoin d'aucune boîte à outils : l'analyse spectrale, les k plus proches voisins et le réseau de neurones sont écrits dans le projet.

## Démarrer

Installer Octave (Linux : `sudo apt install octave`, macOS : `brew install octave`, Windows : installateur sur octave.org), puis, dans le dossier du projet :

```
octave demo_sans_micro.m
```

La démo fabrique des voyelles artificielles (« a », « i », « ou »), à trois niveaux de bruit, et affiche l'exactitude de chaque combinaison de paramètres et de classifieur en validation croisée, puis une matrice de confusion. Aucun micro n'est nécessaire.

## Avec sa propre voix

```
octave
>> demarrer
>> enregistrer_corpus('donnees', {'oui', 'non'}, 10)   % 10 prises de 2 s par mot
>> entrainer                                            % estime l'exactitude, sauve modele.mat
>> reconnaitre                                          % reconnaissance au micro, en boucle
```

Chaque sous-dossier de `donnees/` est une classe : on peut y déposer ses propres fichiers `.wav` au lieu d'enregistrer. Avant `entrainer`, on peut choisir `methode = 'mfcc'` (ou `'spectraux'`, `'tout'`) et `classifieur = 'knn'` (ou `'mlp'`).

Sous Octave, l'enregistrement au micro suppose une version compilée avec PortAudio (c'est le cas des paquets officiels Windows et macOS, et du paquet `octave` sous Ubuntu).

Les scripts d'origine du TP, `Speech_KNN.m` et `Speech_NN.m`, sont conservés sous le même nom et suivent le même déroulé (deux personnes, dix prises chacune, puis des tests au micro).

## Ce que fait la chaîne

1. **Silence retiré** avant et après la parole (énergie par trames de 20 ms).
2. **Paramètres** :
   - 15 paramètres spectraux sur la densité de Welch : fréquence moyenne, asymétrie, aplatissement, fréquence médiane, fréquence du pic, énergie relative de 10 bandes ;
   - 26 paramètres cepstraux (moyenne et écart type de 13 MFCC), insensibles au volume ;
   - ou les deux (41).
3. **Normalisation** apprise sur la base d'entraînement seulement.
4. **Classification** :
   - k plus proches voisins (k = 3) ;
   - ou réseau à une couche cachée, sortie softmax, entraîné par Adam, reproductible à graine fixe.
5. **Évaluation** : validation croisée stratifiée en 5 plis et matrice de confusion.

Plus de deux classes sont possibles : autant de locuteurs ou de mots que de sous-dossiers.

## Tests

```
octave --eval "run('tests/run_tests.m')"
```

17 vérifications, dont l'accord exact de l'estimateur de Welch avec `pwelch` et une chaîne complète sur un petit corpus. Elles tournent à chaque push (GitHub Actions).

## Organisation

- `src/` : fonctions (analyse, paramètres, classifieurs, corpus, évaluation) ;
- `demo_sans_micro.m`, `entrainer.m`, `reconnaitre.m` : scripts d'usage ;
- `Speech_KNN.m`, `Speech_NN.m` : scripts d'origine du TP, réécrits sur la nouvelle base ;
- `tests/run_tests.m` : tests ;
- `AUDIT.md` : ce qui a été corrigé et pourquoi.

Les enregistrements de voix sont des données personnelles : `donnees/` et les fichiers `.wav` sont exclus du dépôt.

## Licence

Code sous licence MIT, voir `LICENSE`.
