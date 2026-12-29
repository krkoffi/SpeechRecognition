function res = validation_croisee(X, y, methode, nplis, options, graine)
% VALIDATION_CROISEE  Validation croisée stratifiée en nplis plis (5 par défaut).
%   res.exactitude : taux de bonnes réponses sur l'ensemble des plis
%   res.confusion  : matrice de confusion (lignes : vraie classe, colonnes : prédite)
%   res.par_pli    : exactitude de chaque pli
if nargin < 4, nplis = 5; end
if nargin < 5, options = struct(); end
if nargin < 6, graine = 1; end
y = y(:);
classes = unique(y)';
rand('state', graine);
pli = zeros(size(y));
for c = classes
  idx = find(y == c);
  idx = idx(randperm(numel(idx)));
  pli(idx) = mod(0:numel(idx)-1, nplis)' + 1;
end
prediction = zeros(size(y));
par_pli = zeros(1, nplis);
for p = 1:nplis
  test = pli == p;
  modele = entrainer_modele(X(~test, :), y(~test), methode, options);
  prediction(test) = predire(modele, X(test, :));
  par_pli(p) = mean(prediction(test) == y(test));
end
nc = numel(classes);
confusion = zeros(nc);
for i = 1:nc
  for j = 1:nc
    confusion(i, j) = sum(y == classes(i) & prediction == classes(j));
  end
end
res = struct('exactitude', mean(prediction == y), 'confusion', confusion, ...
  'par_pli', par_pli, 'classes', classes, 'prediction', prediction);
end
