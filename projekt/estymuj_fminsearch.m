function wyn = estymuj_fminsearch(t, xk, yk, xa, ya, p0, opcje)
% Pięć parametrów z minimum sumy kwadratów współrzędnych.

t = t(:);
xk = xk(:);
yk = yk(:);
xa = xa(:);
ya = ya(:);

if nargin < 6 || isempty(p0)
    p0 = punkt_startowy(t, xk, yk, xa, ya);
end

if nargin < 7
    opcje = optimset(Display='off', MaxFunEvals=400, MaxIter=250, ...
        TolX=1e-6, TolFun=1e-8);
end
cel = @(x) funkcja_celu(x, t, xk, yk, xa, ya);

% Dwa starty: odczyt z danych oraz połowa częstości (gdy szum dubluje szczyty).
kand = [p0, p0];
kand(2).f = p0.f / 2;
if kand(2).f < 0.4
    kand(2).f = p0.f;
end

sse_k = [cel(param_do_wektor(kand(1))), cel(param_do_wektor(kand(2)))];
[~, i0] = min(sse_k);
p_start = kand(i0);
x0 = param_do_wektor(p_start);
[x, sse, status] = fminsearch(cel, x0, opcje);

wyn = wektor_do_param(x);
wyn.sse = sse;
wyn.status = status;
wyn.sse0 = cel(x0);
wyn.p0 = p_start;
[wyn.xk, wyn.yk, wyn.xa, wyn.ya, z] = trajektoria_modelu(t, wyn);
wyn.alfa_m = z(:, 1);
wyn.beta_m = z(:, 2);
end
