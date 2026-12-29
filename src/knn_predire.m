function etiquettes = knn_predire(Xapp, yapp, Xtest, k)
% KNN_PREDIRE  k plus proches voisins, distance euclidienne, vote majoritaire.
%   En cas d'égalité, la classe du voisin le plus proche parmi les ex aequo l'emporte.
%   Remplace knnclassify, retiré de MATLAB et absent d'Octave.
if nargin < 4, k = 3; end
k = min(k, size(Xapp, 1));
etiquettes = zeros(size(Xtest, 1), 1);
for i = 1:size(Xtest, 1)
  d = sum((Xapp - repmat(Xtest(i, :), size(Xapp, 1), 1)).^2, 2);
  [~, ordre] = sort(d);
  voisins = yapp(ordre(1:k));
  classes = unique(voisins);
  votes = arrayfun(@(c) sum(voisins == c), classes);
  gagnants = classes(votes == max(votes));
  for v = voisins(:)'
    if any(gagnants == v), etiquettes(i) = v; break; end
  end
end
end
