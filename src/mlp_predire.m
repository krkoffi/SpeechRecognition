function [etiquettes, probabilites] = mlp_predire(modele, X)
% MLP_PREDIRE  Classe la plus probable et probabilités (une ligne par échantillon).
P = modele.P;
n = size(X, 1);
H = tanh(P{1} * X' + repmat(P{2}, 1, n));
S = softmax_colonnes(P{3} * H + repmat(P{4}, 1, n));
[~, k] = max(S, [], 1);
etiquettes = modele.classes(k)';
probabilites = S';
end
