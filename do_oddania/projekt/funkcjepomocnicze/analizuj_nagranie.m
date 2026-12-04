function wyn = analizuj_nagranie(sciezka, strona, pelne_cykle)
% c3d -> układ biodra -> t = 0 w maksymalnym wychyleniu kości udowej w tył -> fminsearch.

if nargin < 2
    strona = 'L';
end

if nargin < 3
    pelne_cykle = false;
end
surowe = wczytaj_c3d(sciezka, strona);
dane = przesun_do_szczytu(surowe.t, surowe.xk, surowe.yk, surowe.xa, surowe.ya, pelne_cykle);
p0 = punkt_startowy(dane.t, dane.xk, dane.yk, dane.xa, dane.ya);
opcje = optimset(Display='off', MaxFunEvals=2000, MaxIter=1200, ...
    TolX=1e-6, TolFun=1e-8);
wyn = estymuj_fminsearch(dane.t, dane.xk, dane.yk, dane.xa, dane.ya, p0, opcje);
wyn.dane = dane;
wyn.surowe = surowe;
end
