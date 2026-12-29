% SPEECH_KNN  Version d'origine du TP, réécrite pour Octave : 10 prises par personne au micro,
% puis 5 tests reconnus par les 3 plus proches voisins.
demarrer;
dossier = fullfile(tempdir, 'speech_knn');
enregistrer_corpus(dossier, {'personne1', 'personne2'}, 10);
[X, y, noms] = charger_corpus(dossier);
modele = entrainer_modele(X, y, 'knn', struct('k', 3));
for i = 1:5
  input('Nouveau test : Entrée puis parle ', 's');
  c = predire(modele, extraire_param(enregistrer_micro(2, 8000), 8000));
  fprintf('  → %s\n', noms{c});
end
