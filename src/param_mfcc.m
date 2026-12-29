function param = param_mfcc(x, fs, ncoef)
% PARAM_MFCC  Moyenne et écart type de ncoef coefficients cepstraux en échelle mel
%   (trames de 25 ms, pas de 10 ms, 26 filtres, c0 exclu pour ne pas dépendre du volume).
if nargin < 3, ncoef = 13; end
x = double(x(:));
x = x / max(max(abs(x)), eps);
x = filter([1 -0.97], 1, x);
long = round(0.025 * fs);
pas = round(0.010 * fs);
nfft = 2^nextpow2(long);
nt = max(1, 1 + floor((numel(x) - long) / pas));
if numel(x) < long, x = [x; zeros(long - numel(x), 1)]; end
w = 0.54 - 0.46 * cos(2 * pi * (0:long-1)' / (long - 1));
nfiltres = 26;
mel = @(h) 2595 * log10(1 + h / 700);
hz = @(m) 700 * (10.^(m / 2595) - 1);
points = hz(linspace(mel(0), mel(fs / 2), nfiltres + 2));
cases = floor((nfft + 1) * points / fs) + 1;
banc = zeros(nfiltres, nfft/2 + 1);
for m = 1:nfiltres
  g = cases(m); c = cases(m+1); d = cases(m+2);
  if c > g, banc(m, g:c) = ((g:c) - g) / (c - g); end
  if d > c, banc(m, c:d) = (d - (c:d)) / (d - c); end
end
dct = cos(pi * (1:ncoef)' * ((0:nfiltres-1) + 0.5) / nfiltres);
coefs = zeros(ncoef, nt);
for t = 1:nt
  trame = x((t-1)*pas + (1:long)) .* w;
  spectre = abs(fft(trame, nfft)).^2;
  coefs(:, t) = dct * log(banc * spectre(1:nfft/2+1) + eps);
end
param = [mean(coefs, 2); std(coefs, 0, 2)];
end
