function modele = mlp_entrainer(X, y, options)
% MLP_ENTRAINER  Réseau à une couche cachée (tanh) et sortie softmax, entraîné par Adam
%   sur l'entropie croisée avec régularisation L2. Remplace newff/train, dont l'équivalent
%   Octave (paquet nnet) n'est plus maintenu.
%   options : cachee (16), iterations (400), pas (0.02), l2 (1e-3), graine (1).
if nargin < 3, options = struct(); end
cachee = option(options, 'cachee', 16);
iterations = option(options, 'iterations', 400);
pas = option(options, 'pas', 0.02);
l2 = option(options, 'l2', 1e-3);
randn('state', option(options, 'graine', 1));
[n, d] = size(X);
classes = unique(y(:))';
nc = numel(classes);
Y = double(repmat(y(:), 1, nc) == repmat(classes, n, 1));
P = {randn(cachee, d) * sqrt(1 / d), zeros(cachee, 1), randn(nc, cachee) * sqrt(1 / cachee), zeros(nc, 1)};
m = cellfun(@(p) zeros(size(p)), P, 'UniformOutput', false);
v = m;
b1 = 0.9; b2 = 0.999;
for t = 1:iterations
  H = tanh(P{1} * X' + repmat(P{2}, 1, n));
  S = softmax_colonnes(P{3} * H + repmat(P{4}, 1, n));
  dZ2 = (S - Y') / n;
  dH = (P{3}' * dZ2) .* (1 - H.^2);
  G = {dH * X + l2 * P{1}, sum(dH, 2), dZ2 * H' + l2 * P{3}, sum(dZ2, 2)};
  for j = 1:4
    m{j} = b1 * m{j} + (1 - b1) * G{j};
    v{j} = b2 * v{j} + (1 - b2) * G{j}.^2;
    P{j} = P{j} - pas * (m{j} / (1 - b1^t)) ./ (sqrt(v{j} / (1 - b2^t)) + 1e-8);
  end
end
modele = struct('P', {P}, 'classes', classes);
end

function valeur = option(options, nom, defaut)
if isfield(options, nom), valeur = options.(nom); else, valeur = defaut; end
end
