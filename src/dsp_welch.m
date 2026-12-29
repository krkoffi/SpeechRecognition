function [p, f] = dsp_welch(x, fs, nfft, recouvrement)
% DSP_WELCH  Densité spectrale de puissance par la méthode de Welch, fenêtre de Hamming.
%   Même convention que pwelch(x, hamming(nfft), recouvrement, nfft, fs) de MATLAB,
%   sans dépendre d'une boîte à outils (le pwelch d'Octave attend un recouvrement en fraction).
if nargin < 3, nfft = 256; end
if nargin < 4, recouvrement = floor(nfft / 2); end
x = double(x(:));
if numel(x) < nfft
  x = [x; zeros(nfft - numel(x), 1)];
end
w = 0.54 - 0.46 * cos(2 * pi * (0:nfft-1)' / (nfft - 1));
pas = nfft - recouvrement;
nseg = floor((numel(x) - recouvrement) / pas);
acc = zeros(nfft, 1);
for k = 0:nseg-1
  seg = x(k*pas + (1:nfft)) .* w;
  acc = acc + abs(fft(seg)).^2;
end
p = acc / (nseg * fs * sum(w.^2));
p = p(1:floor(nfft/2) + 1);
p(2:end-1) = 2 * p(2:end-1);
f = (0:floor(nfft/2))' * fs / nfft;
end
