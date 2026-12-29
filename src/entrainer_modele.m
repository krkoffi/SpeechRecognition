function modele = entrainer_modele(X, y, methode, options)
% ENTRAINER_MODELE  Normalisation apprise sur X, puis classifieur 'knn' ou 'mlp'.
if nargin < 3, methode = 'knn'; end
if nargin < 4, options = struct(); end
[Xn, mu, sigma] = normaliser(X);
modele = struct('methode', methode, 'mu', mu, 'sigma', sigma, 'options', options);
switch methode
  case 'knn'
    modele.X = Xn;
    modele.y = y(:);
    if isfield(options, 'k'), modele.k = options.k; else, modele.k = 3; end
  case 'mlp'
    modele.reseau = mlp_entrainer(Xn, y(:), options);
  otherwise
    error('entrainer_modele:methode', 'Classifieur inconnu : %s', methode);
end
end
