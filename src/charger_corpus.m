function [X, y, noms, fichiers] = charger_corpus(dossier, methode)
% CHARGER_CORPUS  Lit dossier/<classe>/*.wav et calcule les paramètres de chaque fichier.
%   Chaque sous-dossier est une classe (un locuteur ou un mot).
if nargin < 2, methode = 'tout'; end
entrees = dir(dossier);
entrees = entrees([entrees.isdir] & ~strncmp({entrees.name}, '.', 1));
noms = sort({entrees.name});
if isempty(noms), error('charger_corpus:vide', 'Aucune classe dans %s', dossier); end
X = []; y = []; fichiers = {};
for c = 1:numel(noms)
  wavs = dir(fullfile(dossier, noms{c}, '*.wav'));
  for w = 1:numel(wavs)
    chemin = fullfile(dossier, noms{c}, wavs(w).name);
    [x, fs] = audioread(chemin);
    X = [X; extraire_param(mean(x, 2), fs, methode)]; %#ok<AGROW>
    y = [y; c]; %#ok<AGROW>
    fichiers{end+1, 1} = chemin; %#ok<AGROW>
  end
end
end
