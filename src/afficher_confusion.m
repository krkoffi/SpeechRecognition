function afficher_confusion(confusion, noms)
% AFFICHER_CONFUSION  Matrice de confusion lisible dans la console.
fprintf('%8s', 'vrai/vu');
fprintf('%8s', noms{:});
fprintf('\n');
for i = 1:numel(noms)
  fprintf('%8s', noms{i});
  fprintf('%8d', confusion(i, :));
  fprintf('\n');
end
end
