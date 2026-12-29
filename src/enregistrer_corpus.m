function enregistrer_corpus(dossier, noms, n, duree, fs)
% ENREGISTRER_CORPUS  Enregistre n prises de duree secondes pour chaque classe au micro
%   et les range dans dossier/<classe>/NN.wav. Les prises déjà présentes sont gardées.
%   Exemple : enregistrer_corpus('donnees', {'oui', 'non'}, 10)
if nargin < 3, n = 10; end
if nargin < 4, duree = 2; end
if nargin < 5, fs = 8000; end
for c = 1:numel(noms)
  cible = fullfile(dossier, noms{c});
  if ~exist(cible, 'dir'), mkdir(cible); end
  deja = numel(dir(fullfile(cible, '*.wav')));
  for i = deja + (1:n)
    input(sprintf('[%s] prise %d/%d : Entrée puis parle pendant %g s ', noms{c}, i - deja, n, duree), 's');
    x = enregistrer_micro(duree, fs);
    audiowrite(fullfile(cible, sprintf('%02d.wav', i)), x, fs);
  end
end
fprintf('Corpus enregistré dans %s\n', dossier);
end
