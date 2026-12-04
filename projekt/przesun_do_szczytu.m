function dane = przesun_do_szczytu(t, xk, yk, xa, ya, pelne_cykle)
% t = 0 przy pierwszym wyraźnym wychyleniu kości udowej maksymalnie do tyłu.

t = t(:);
if nargin < 6
    pelne_cykle = false;
end
[alfa, ~] = geometria(xk(:), yk(:), xa(:), ya(:));
dt = median(diff(t));
% Wyraźne minima po stronie tylnej. Próg odnosi się do zakresu danej próby.
alfa_s = movmean(alfa, max(3, 2 * floor(0.025 / dt) + 1));
zakres = max(alfa_s) - min(alfa_s);
minima = islocalmin(alfa_s, 'MinProminence', 0.1 * zakres, ...
    'MinSeparation', max(2, round(0.35 / dt)));
idx = find(minima & alfa_s < min(alfa_s) + 0.35 * zakres);
if pelne_cykle
    if numel(idx) < 2
        error('Za mało wyraźnych minimów kąta wychylenia kości udowej, aby wybrać pełny cykl chodu.');
    end
    koniec = idx(end);
else
    koniec = numel(t);
    if isempty(idx)
        [~, idx] = min(alfa_s);
    end
end
fragment = idx(1):koniec;
dane.t = t(fragment) - t(idx(1));
dane.xk = xk(fragment);
dane.yk = yk(fragment);
dane.xa = xa(fragment);
dane.ya = ya(fragment);
dane.minima = idx;
end
