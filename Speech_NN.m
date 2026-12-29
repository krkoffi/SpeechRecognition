% SPEECH_NN  Version d'origine du TP, réécrite pour Octave : 10 prises par personne au micro,
% puis 10 tests reconnus par un petit réseau de neurones.
demarrer;
dossier = fullfile(tempdir, 'speech_nn');
enregistrer_corpus(dossier, {'personne1', 'personne2'}, 10);
[X, y, noms] = charger_corpus(dossier);
modele = entrainer_modele(X, y, 'mlp');
for i = 1:10
  input('Nouveau test : Entrée puis parle ', 's');
  c = predire(modele, extraire_param(enregistrer_micro(2, 8000), 8000));
  fprintf('  → %s\n', noms{c});
end
