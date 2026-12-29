# Audit et migration vers Octave

Décembre 2026. Code d'origine : `Speech_KNN.m`, `Speech_NN.m`, `ext_param.m` (MATLAB).

## Ce qui ne marchait pas

- **Plantage du découpage en bandes.** `pwelch` sur 256 points rend 129 valeurs ; `Lseg = Len/10` vaut 12,9 et `s(Lseg*i+1 : …)` produit des indices non entiers. MATLAB refuse l'indexation (« Subscript indices must be real positive integers »). Bornes désormais entières.
- **Impossible sous Octave.**
  - Le `pwelch` d'Octave attend un recouvrement en fraction (0,78) et non en échantillons (200), et retire la moyenne par défaut, contrairement à MATLAB.
  - `knnclassify` n'existe pas dans Octave ; il a aussi été retiré de MATLAB au profit de `fitcknn`.
  - `newff`, `train` et `sim` relèvent du paquet nnet d'Octave, qui n'est plus maintenu.
- **Asymétrie et aplatissement mal normalisés.** Les moments étaient calculés sans diviser par la puissance totale : les valeurs dépendaient de la longueur de la densité spectrale.
- **Fréquence du pic multiple.** `find(s==max(s))` peut rendre plusieurs indices, ce qui change la taille du vecteur de paramètres.
- **Puissance totale inutile.** Le signal étant d'abord réduit à variance unité, `M0` est presque constant : le paramètre a été retiré.
- **Aucune normalisation des paramètres.** Le kNN comparait des fréquences en hertz (centaines) à des énergies relatives (inférieures à 1) : les premières écrasaient les secondes.
- **Aucune mesure de la qualité.** Les tests au micro ne donnaient qu'une impression, sans exactitude ni matrice de confusion.
- **Le réseau `[4 5 1]`.** Trois couches pour 20 exemples, avec une sortie `tansig` sur des cibles ±1, apprend au hasard d'une exécution à l'autre (pas de graine).
- **Le silence comptait.** Les deux secondes enregistrées contiennent surtout du silence, qui pèse dans le spectre.

## Ce qui a été fait

- Estimateur de Welch propre au projet, identique à `pwelch` de MATLAB (vérifié contre le paquet signal d'Octave).
- Paramètres corrigés, plus 13 MFCC (moyenne et écart type), silence retiré.
- kNN et réseau softmax écrits dans le projet, normalisation apprise sur l'entraînement seulement, graine fixe.
- Corpus en fichiers `.wav` : on enregistre une fois, on peut ensuite tester toutes les variantes sans parler à nouveau.
- Validation croisée stratifiée et matrice de confusion ; plus de deux classes.
- Générateur de voyelles synthétiques et démo sans micro.
- 17 tests et intégration continue.

## Résultats de la démo (voyelles synthétiques, 60 prises, validation croisée 5 plis)

À bruit faible, toutes les variantes dépassent 98 %. À bruit moyen (0,3), les MFCC font mieux que les paramètres spectraux (80 à 82 % contre 73 à 77 %). À bruit fort (0,6), plus aucune variante ne se détache ; le réseau perd l'avantage. Sur un vrai corpus, mesurer avant de choisir : c'est ce que fait `entrainer`.

## Limites restantes

- Paramètres globaux (moyenne sur tout l'enregistrement) : suffisant pour reconnaître un locuteur ou un mot isolé, pas pour enchaîner des mots. L'étape suivante serait un alignement temporel (DTW) ou un modèle de séquence.
- Dix prises par classe restent peu : l'exactitude annoncée a une marge d'erreur large.
