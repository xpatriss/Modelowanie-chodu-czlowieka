function [xk, yk, xa, ya] = polozenie_stawow(alfa, beta, lf, lt)
% Kolano i kostka przy biodrze w (0, 0). y w górę.

xk = lf .* sin(alfa);
yk = -lf .* cos(alfa);
xa = xk - lt .* sin(beta - alfa);
ya = yk - lt .* cos(beta - alfa);
end
