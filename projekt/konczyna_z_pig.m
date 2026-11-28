function dane = konczyna_z_pig(biodro, kolano, kostka, fs)
% Jedna noga, srodki stawow z Plug-in Gait, do ukladu modelu.
% Kolumny: X, Y poziomo, Z w gore (uklad laboratorium Vicon).
% Jednostka: mm, jesli odcinek biodro-kolano ma mediane powyzej 80.

biodro = biodro(:, 1:3);
kolano = kolano(:, 1:3);
kostka = kostka(:, 1:3);

ok = all(isfinite([biodro, kolano, kostka]), 2);
% Wybierz ciągły fragment, aby luki w nagraniu nie skracały czasu cyklu.
granice = diff([false; ok; false]);
pocz = find(granice == 1);
kon = find(granice == -1) - 1;
if isempty(pocz)
    error('Brak wspólnych poprawnych klatek dla trzech stawów.');
end
[~, j] = max(kon - pocz + 1);
ok = pocz(j):kon(j);
biodro = biodro(ok, :);
kolano = kolano(ok, :);
kostka = kostka(ok, :);

if median(vecnorm(kolano - biodro, 2, 2)) > 80
    biodro = biodro / 10;
    kolano = kolano / 10;
    kostka = kostka / 10;
end

rel_k = kolano - biodro;
rel_a = kostka - biodro;

przes = biodro(end, 1:2) - biodro(1, 1:2);
if norm(przes) < 1
    e_chod = [1, 0];
else
    e_chod = przes / norm(przes);
end

dane.xk = rel_k(:, 1) * e_chod(1) + rel_k(:, 2) * e_chod(2);
dane.yk = rel_k(:, 3);
dane.xa = rel_a(:, 1) * e_chod(1) + rel_a(:, 2) * e_chod(2);
dane.ya = rel_a(:, 3);
dane.t = (0:numel(dane.xk) - 1).' / fs;
dane.fs = fs;
dane.pierwsza_probka = pocz(j);

% W modelu kolano jest ponizej biodra.
if median(dane.yk) > 0
    dane.yk = -dane.yk;
    dane.ya = -dane.ya;
end
end
