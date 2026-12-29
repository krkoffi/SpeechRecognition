% DEMO_SANS_MICRO  Chaîne complète sur des voyelles synthétiques : corpus, paramètres,
% validation croisée des deux classifieurs, matrice de confusion. Aucun micro nécessaire.
demarrer;
for bruit = [0.01 0.3 0.6]
  dossier = fullfile(tempdir, sprintf('corpus_voyelles_%g', bruit));
  if ~exist(fullfile(dossier, 'a'), 'dir'), generer_corpus_synthetique(dossier, 20, 8000, 7, bruit); end
  fprintf('Bruit %.2f\n', bruit);
  for methode = {'spectraux', 'mfcc', 'tout'}
    [X, y, noms] = charger_corpus(dossier, methode{1});
    knn = validation_croisee(X, y, 'knn', 5, struct('k', 3));
    mlp = validation_croisee(X, y, 'mlp', 5);
    fprintf('  %-10s %2d paramètres  kNN %5.1f %%   réseau %5.1f %%\n', methode{1}, size(X, 2), ...
      100 * knn.exactitude, 100 * mlp.exactitude);
  end
end
fprintf('\nMatrice de confusion du réseau (paramètres « tout ») :\n');
afficher_confusion(mlp.confusion, noms);
