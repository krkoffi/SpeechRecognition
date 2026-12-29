function y = rogner_silence(x, fs)
% ROGNER_SILENCE  Retire le silence avant et après la parole (énergie par trames de 20 ms).
x = double(x(:));
n = max(1, round(0.02 * fs));
nt = floor(numel(x) / n);
if nt < 3, y = x; return; end
e = sum(reshape(x(1:nt*n), n, nt).^2, 1);
actives = find(e > 0.02 * max(e));
if isempty(actives), y = x; return; end
debut = (actives(1) - 1) * n + 1;
fin = min(numel(x), actives(end) * n);
y = x(debut:fin);
if numel(y) < 0.1 * fs, y = x; end
end
