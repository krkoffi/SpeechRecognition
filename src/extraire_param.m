function param = extraire_param(x, fs, methode)
% EXTRAIRE_PARAM  Vecteur ligne de paramètres d'un enregistrement.
%   methode : 'spectraux' (15), 'mfcc' (26) ou 'tout' (41, par défaut).
if nargin < 3, methode = 'tout'; end
x = rogner_silence(x, fs);
switch methode
  case 'spectraux', param = param_spectraux(x, fs);
  case 'mfcc', param = param_mfcc(x, fs);
  case 'tout', param = [param_spectraux(x, fs); param_mfcc(x, fs)];
  otherwise, error('extraire_param:methode', 'Méthode inconnue : %s', methode);
end
param = param(:)';
end
