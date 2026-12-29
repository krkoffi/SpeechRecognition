function generer_corpus_synthetique(dossier, n, fs, graine, bruit)
% GENERER_CORPUS_SYNTHETIQUE  Fabrique des voyelles artificielles « a », « i » et « ou »
%   (source glottique à hauteur variable filtrée par deux formants, bruit, silence)
%   pour tester toute la chaîne sans micro. bruit : écart type du bruit blanc ajouté
%   (0.01 par défaut ; 0.3 rend la tâche nettement plus difficile).
if nargin < 2, n = 20; end
if nargin < 3, fs = 8000; end
if nargin < 4, graine = 7; end
if nargin < 5, bruit = 0.01; end
rand('state', graine); randn('state', graine);
voyelles = struct('nom', {'a', 'i', 'ou'}, 'formants', {[730 1090], [270 2290], [300 870]});
for v = voyelles
  cible = fullfile(dossier, v.nom);
  if ~exist(cible, 'dir'), mkdir(cible); end
  for i = 1:n
    f0 = 100 + 120 * rand;
    duree = 0.6 + 0.5 * rand;
    t = (0:round(duree * fs) - 1)' / fs;
    source = zeros(size(t));
    for h = 1:floor(0.45 * fs / f0)
      source = source + sin(2 * pi * h * f0 * t * (1 + 0.003 * randn)) / h;
    end
    signal = source;
    for F = v.formants .* (1 + 0.1 * randn(1, 2))
      r = exp(-pi * 90 / fs);
      signal = filter(1 - r, [1, -2 * r * cos(2 * pi * F / fs), r^2], signal);
    end
    signal = signal / max(abs(signal)) .* sin(pi * t / duree).^0.5;
    blanc = zeros(round(0.3 * fs * (0.5 + rand)), 1);
    x = [blanc; signal; blanc] + bruit * randn(numel(signal) + 2 * numel(blanc), 1);
    audiowrite(fullfile(cible, sprintf('%02d.wav', i)), 0.9 * x / max(abs(x)), fs);
  end
end
end
