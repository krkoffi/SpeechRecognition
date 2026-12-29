% RECONNAITRE  Reconnaissance au micro avec le modèle de modele.mat. Ctrl+C pour arrêter.
demarrer;
load('modele.mat', 'modele');
fs = 8000;
while true
  input('Entrée puis parle pendant 2 s (Ctrl+C pour quitter) ', 's');
  x = enregistrer_micro(2, fs);
  c = predire(modele, extraire_param(x, fs, modele.param));
  fprintf('  → %s\n', modele.noms{c});
end
