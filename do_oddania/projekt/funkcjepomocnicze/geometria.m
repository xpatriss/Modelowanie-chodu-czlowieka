function [alfa, beta, lf, lt] = geometria(xk, yk, xa, ya)
% Kąty i chwilowe długości kości. Biodro w (0, 0).

lf = hypot(xk, yk);
lt = hypot(xa - xk, ya - yk);
alfa = atan2(xk, -yk);
beta = alfa + atan2(xk - xa, yk - ya);
end
