function sse = funkcja_celu(x, t, xk, yk, xa, ya)
% Suma kwadratów różnic x, y kolana i kostki.

p = wektor_do_param(x);
if p.f < 0.2 || p.f > 3 || p.amax < deg2rad(1) || p.bmax < deg2rad(1) ...
        || p.lf < 5 || p.lt < 5 || p.lf > 80 || p.lt > 80
    sse = 1e12;
    return
end

try
    [xk_m, yk_m, xa_m, ya_m] = trajektoria_modelu(t, p);
    r = [xk_m - xk; yk_m - yk; xa_m - xa; ya_m - ya];
    sse = r' * r;
catch
    sse = 1e12;
end
end
