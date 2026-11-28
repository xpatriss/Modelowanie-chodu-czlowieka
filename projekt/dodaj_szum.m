function [xk, yk, xa, ya] = dodaj_szum(xk, yk, xa, ya, sigma)
% Niezależny błąd N(0, sigma^2) w każdej współrzędnej i każdej chwili. sigma w cm.

xk = xk + sigma * randn(size(xk));
yk = yk + sigma * randn(size(yk));
xa = xa + sigma * randn(size(xa));
ya = ya + sigma * randn(size(ya));
end
