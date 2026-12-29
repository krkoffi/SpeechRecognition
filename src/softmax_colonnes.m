function S = softmax_colonnes(Z)
% SOFTMAX_COLONNES  Softmax stable numériquement, colonne par colonne.
Z = Z - repmat(max(Z, [], 1), size(Z, 1), 1);
E = exp(Z);
S = E ./ repmat(sum(E, 1), size(Z, 1), 1);
end
