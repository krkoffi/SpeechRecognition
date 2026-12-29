function param = param_spectraux(x, fs)
% PARAM_SPECTRAUX  15 paramètres du spectre de Welch : fréquence moyenne, asymétrie,
%   aplatissement, fréquence médiane, fréquence du pic, énergie relative de 10 bandes.
x = double(x(:));
x = x - mean(x);
x = x / max(std(x), eps);
[s, f] = dsp_welch(x, fs, 256, 200);
m0 = sum(s);
fm = sum(f .* s) / m0;
v = sum((f - fm).^2 .* s) / m0;
asym = (sum((f - fm).^3 .* s) / m0) / max(v, eps)^1.5;
aplat = (sum((f - fm).^4 .* s) / m0) / max(v, eps)^2;
fmed = f(find(cumsum(s) >= m0 / 2, 1));
[~, k] = max(s);
fpic = f(k);
bornes = round(linspace(0, numel(s), 11));
bandes = zeros(10, 1);
for b = 1:10
  bandes(b) = sum(s(bornes(b)+1:bornes(b+1))) / m0;
end
param = [fm; asym; aplat; fmed; fpic; bandes];
end
