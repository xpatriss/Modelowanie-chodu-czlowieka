function dane = wczytaj_c3d(sciezka, strona)
% strona: 'L' (LFEP, LFEO, LTIO) albo 'R' (RFEP, RFEO, RTIO).
% Wymaga MoCap Toolbox i funkcji mcread.

if exist('mcread', 'file') ~= 2
    error(['Brak mcread. Dodaj MoCap Toolbox do sciezki MATLABa ', ...
        '(https://github.com/mocaptoolbox/mocaptoolbox).']);
end

d = mcread(sciezka);
if upper(strona) == 'L'
    kody = {'LFEP', 'LFEO', 'LTIO'};
else
    kody = {'RFEP', 'RFEO', 'RTIO'};
end

biodro = punkt_c3d(d, kody{1});
kolano = punkt_c3d(d, kody{2});
kostka = punkt_c3d(d, kody{3});
dane = konczyna_z_pig(biodro, kolano, kostka, d.freq);
dane.zrodlo = sciezka;
dane.strona = upper(strona);
end

function xyz = punkt_c3d(d, kod)
nazwy = cellfun(@char, d.markerName(:), 'UniformOutput', false);
idx = find(strcmpi(nazwy, kod), 1);
if isempty(idx)
    dolne = lower(nazwy);
    idx = find(endsWith(dolne, lower(kod)), 1);
end
if isempty(idx)
    error('Brak %s. Nazwy w pliku: %s', kod, strjoin(nazwy, ', '));
end

kol = (idx - 1) * 3 + (1:3);
xyz = d.data(:, kol);
% MoCap może zwrócić trzy zera w klatce bez pozycji stawu.
xyz(all(xyz == 0,2),:) = NaN;
end
