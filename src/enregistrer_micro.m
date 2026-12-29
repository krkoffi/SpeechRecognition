function x = enregistrer_micro(duree, fs)
% ENREGISTRER_MICRO  Enregistre duree secondes au micro, en mono 16 bits.
%   Sous Octave, audiorecorder demande une version compilée avec PortAudio.
r = audiorecorder(fs, 16, 1);
recordblocking(r, duree);
x = getaudiodata(r);
end
