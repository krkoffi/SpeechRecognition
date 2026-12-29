function etiquettes = predire(modele, X)
% PREDIRE  Applique la normalisation du modèle puis son classifieur.
Xn = normaliser(X, modele.mu, modele.sigma);
switch modele.methode
  case 'knn', etiquettes = knn_predire(modele.X, modele.y, Xn, modele.k);
  case 'mlp', etiquettes = mlp_predire(modele.reseau, Xn);
end
end
