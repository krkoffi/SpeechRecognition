function [Xn, mu, sigma] = normaliser(X, mu, sigma)
% NORMALISER  Centre et réduit chaque colonne. Avec mu et sigma fournis, applique
%   la normalisation apprise sur la base d'entraînement.
if nargin < 2
  mu = mean(X, 1);
  sigma = std(X, 0, 1);
  sigma(sigma < eps) = 1;
end
Xn = (X - repmat(mu, size(X, 1), 1)) ./ repmat(sigma, size(X, 1), 1);
end
