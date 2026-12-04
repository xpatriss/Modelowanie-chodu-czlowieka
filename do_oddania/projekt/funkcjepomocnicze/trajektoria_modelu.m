function [xk, yk, xa, ya, z] = trajektoria_modelu(t, p)
% Współrzędne z układu (1). t = 0: kość udowa maksymalnie z tyłu.

t = t(:);
opcje = odeset(RelTol=1e-6, AbsTol=1e-8);
[tt, z] = ode45(@(tt, zz) rownania_chodu(tt, zz, p), t, [-p.amax; 0; 0], opcje);
if numel(tt) ~= numel(t)
    z = interp1(tt, z, t);
end
[xk, yk, xa, ya] = polozenie_stawow(z(:, 1), z(:, 2), p.lf, p.lt);
end
