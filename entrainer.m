% ENTRAINER  Apprend un modèle sur le corpus enregistré et le sauve dans modele.mat.
% Réglages : dossier, methode ('spectraux', 'mfcc', 'tout'), classifieur ('knn', 'mlp').
demarrer;
if ~exist('dossier', 'var'), dossier = 'donnees'; end
if ~exist('methode', 'var'), methode = 'tout'; end
if ~exist('classifieur', 'var'), classifieur = 'mlp'; end
[X, y, noms] = charger_corpus(dossier, methode);
res = validation_croisee(X, y, classifieur, min(5, min(accumarray(y, 1))));
fprintf('%d enregistrements, %d classes, exactitude estimée %.1f %%\n', numel(y), numel(noms), 100 * res.exactitude);
afficher_confusion(res.confusion, noms);
modele = entrainer_modele(X, y, classifieur);
modele.noms = noms;
modele.param = methode;
save('modele.mat', 'modele');
fprintf('Modèle enregistré dans modele.mat\n');
