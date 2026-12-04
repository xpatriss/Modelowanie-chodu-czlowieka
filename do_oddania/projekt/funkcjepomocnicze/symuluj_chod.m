function [t, z] = symuluj_chod(p, t_koniec, dt)
% Całkowanie od warunku "kość udowa maksymalnie z tyłu". t = 0 w tej chwili.

opcje = odeset(RelTol=1e-8, AbsTol=1e-10);
z0 = [-p.amax; 0; 0];
t = (0:dt:t_koniec).';
[t, z] = ode45(@(tt, zz) rownania_chodu(tt, zz, p), t, z0, opcje);
end
