% RUN_TESTS  Tests de la chaîne de reconnaissance. Sortie non nulle au premier échec.
%   octave --no-gui --eval "run('tests/run_tests.m')"
racine = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(racine, 'src'));
nb = 0;
verifier = @(condition, message) assert(condition, message);
fs = 8000;
t = (0:2*fs-1)' / fs;

% Welch : pic au bon endroit, puissance conservée, accord avec le pwelch du paquet signal
x = sin(2 * pi * 1000 * t);
[p, f] = dsp_welch(x, fs, 256, 200);
[~, k] = max(p);
verifier(abs(f(k) - 1000) <= fs / 256, 'pic de Welch mal placé'); nb = nb + 1;
verifier(abs(sum(p) * (f(2) - f(1)) - var(x)) < 0.02, 'puissance de Welch non conservée'); nb = nb + 1;
if exist('OCTAVE_VERSION', 'builtin') && ~isempty(ver('signal'))
  pkg load signal
  bruit = randn(4000, 1);
  [p1, f1] = dsp_welch(bruit, fs, 256, 200);
  [p2, f2] = pwelch(bruit, hamming(256), 200 / 256, 256, fs, 'onesided', 'none');
  verifier(max(abs(p1 - p2)) / max(p2) < 1e-6 && max(abs(f1 - f2)) < 1e-9, 'écart avec pwelch (sans retrait de tendance, comme MATLAB)'); nb = nb + 1;
end

% Paramètres spectraux : 15 valeurs, bandes qui somment à 1, plus de plantage d'indice
param = param_spectraux(x, fs);
verifier(numel(param) == 15 && all(isfinite(param)), 'paramètres spectraux invalides'); nb = nb + 1;
verifier(abs(sum(param(6:15)) - 1) < 1e-12, 'bandes non normalisées'); nb = nb + 1;
verifier(abs(param(5) - 1000) <= fs / 256, 'fréquence du pic fausse'); nb = nb + 1;
verifier(isequal(size(ext_param(int16(1000 * x), fs)), [15 1]), 'ext_param incompatible'); nb = nb + 1;

% Silence : retiré avant et après
avec_blancs = [zeros(fs, 1); x(1:fs); zeros(fs, 1)];
verifier(abs(numel(rogner_silence(avec_blancs, fs)) - fs) < 0.05 * fs, 'silence non retiré'); nb = nb + 1;

% MFCC : 26 valeurs, insensibles au volume
voix = filter(1, [1 -1.6 0.8], randn(fs, 1));
m1 = param_mfcc(voix, fs); m2 = param_mfcc(10 * voix, fs);
verifier(numel(m1) == 26 && max(abs(m1 - m2)) < 1e-9, 'MFCC sensibles au volume'); nb = nb + 1;

% kNN : vote majoritaire et départage par le plus proche
Xa = [0 0; 0 1; 5 5; 5 6]; ya = [1; 1; 2; 2];
verifier(isequal(knn_predire(Xa, ya, [0.2 0.3; 5.1 5.4], 3), [1; 2]), 'kNN faux'); nb = nb + 1;
verifier(knn_predire(Xa, ya, [0.1 0.1], 2) == 1, 'départage kNN faux'); nb = nb + 1;

% Réseau : apprend deux nuages séparables, reproductible à graine fixe
randn('state', 3);
X = [randn(40, 2) - 2; randn(40, 2) + 2]; y = [ones(40, 1); 2 * ones(40, 1)];
modele = entrainer_modele(X, y, 'mlp');
verifier(mean(predire(modele, X) == y) >= 0.95, 'réseau qui n''apprend pas'); nb = nb + 1;
bis = entrainer_modele(X, y, 'mlp');
verifier(isequal(modele.reseau.P{1}, bis.reseau.P{1}), 'réseau non reproductible'); nb = nb + 1;
[~, proba] = mlp_predire(modele.reseau, normaliser(X, modele.mu, modele.sigma));
verifier(max(abs(sum(proba, 2) - 1)) < 1e-12, 'probabilités qui ne somment pas à 1'); nb = nb + 1;

% Validation croisée : chaque exemple testé une fois, plis stratifiés
res = validation_croisee(X, y, 'knn', 4);
verifier(sum(res.confusion(:)) == 80 && res.exactitude >= 0.95, 'validation croisée fausse'); nb = nb + 1;

% Chaîne complète sur un petit corpus synthétique
dossier = tempname; mkdir(dossier);
generer_corpus_synthetique(dossier, 8, fs, 11);
[Xc, yc, noms] = charger_corpus(dossier);
verifier(isequal(noms, {'a', 'i', 'ou'}) && size(Xc, 1) == 24 && size(Xc, 2) == 41, 'corpus mal lu'); nb = nb + 1;
verifier(validation_croisee(Xc, yc, 'knn', 4).exactitude >= 0.8, 'chaîne complète trop faible'); nb = nb + 1;
confirm_recursive_rmdir(false); rmdir(dossier, 's');

fprintf('%d vérifications réussies\n', nb);
