function wyn = analizuj_nagranie(sciezka, strona)
% c3d -> układ biodra -> t = 0 w szczycie uda w tył -> fminsearch.

if nargin < 2
    strona = 'L';
end

surowe = wczytaj_c3d(sciezka, strona);
dane = przesun_do_szczytu(surowe.t, surowe.xk, surowe.yk, surowe.xa, surowe.ya);
p0 = punkt_startowy(dane.t, dane.xk, dane.yk, dane.xa, dane.ya);
wyn = estymuj_fminsearch(dane.t, dane.xk, dane.yk, dane.xa, dane.ya, p0);
wyn.dane = dane;
wyn.surowe = surowe;
end
