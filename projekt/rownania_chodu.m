function dz = rownania_chodu(~, z, p)
% Prawa strona układu (1). Stan [alfa; beta; gamma].

alfa = z(1);
gamma = z(3);
faza = mod(atan2(gamma, alfa / p.amax), 2 * pi);

dz = zeros(3, 1);
dz(1) = -2 * pi * p.f * p.amax * gamma;
dz(2) = (4 / 3) * gamma^2 * p.bmax ...
    + (8 / 3) * gamma * alfa * (p.bmax / p.amax) * faza;
dz(3) = (2 * pi * p.f / p.amax) * alfa;
end
