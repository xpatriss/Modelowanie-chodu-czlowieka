function tab = badanie_szumu(t, xk, yk, xa, ya, p, sigma, N)
% fminsearch. Przy sigma = 0 jedno powtórzenie.

nazwy = {'f', 'amax_deg', 'bmax_deg', 'lf', 'lt'};
prawda = [p.f, rad2deg(p.amax), rad2deg(p.bmax), p.lf, p.lt];
tab = struct();

for i = 1:numel(sigma)
    s = sigma(i);
    powt = N;
    if s == 0
        powt = 1;
    end

    blad = zeros(powt, 5);
    sse = zeros(powt, 1);
    for k = 1:powt
        [xk_s, yk_s, xa_s, ya_s] = dodaj_szum(xk, yk, xa, ya, s);
        wyn = estymuj_fminsearch(t, xk_s, yk_s, xa_s, ya_s);
        est = [wyn.f, rad2deg(wyn.amax), rad2deg(wyn.bmax), wyn.lf, wyn.lt];
        blad(k, :) = est - prawda;
        sse(k) = wyn.sse;
    end

    tab(i).sigma = s;
    tab(i).n = powt;
    tab(i).sse_srednie = mean(sse);
    for j = 1:5
        tab(i).(nazwy{j}).obciazenie = mean(blad(:, j));
        tab(i).(nazwy{j}).odchylenie = std(blad(:, j), 0);
        tab(i).(nazwy{j}).rmse = sqrt(mean(blad(:, j).^2));
    end
    fprintf('  sigma = %.2f cm, RMSE f = %.4f Hz, bmax = %.3f deg\n', ...
        s, tab(i).f.rmse, tab(i).bmax_deg.rmse);
end
end
