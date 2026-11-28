clear;
clc;
close all;

tutaj = fileparts(mfilename('fullpath'));
addpath(tutaj);
katalog = fullfile(tutaj, 'wyniki');
if ~exist(katalog, 'dir')
    mkdir(katalog);
end

p = parametry_nominalne();
dt = 0.01;
liczba_cykli = 3;
[t, z] = symuluj_chod(p, liczba_cykli / p.f, dt);
alfa = z(:, 1);
beta = z(:, 2);

alfa_wzor = -p.amax * cos(2 * pi * p.f * t);
fprintf('max |alfa - wzor| = %.3e rad\n', max(abs(alfa - alfa_wzor)));
fprintf('alfa: min %.3f deg, max %.3f deg, amax = %.3f deg\n', ...
    rad2deg(min(alfa)), rad2deg(max(alfa)), rad2deg(p.amax));
fprintf('beta: min %.3f deg, max %.3f deg, bmax = %.3f deg\n', ...
    rad2deg(min(beta)), rad2deg(max(beta)), rad2deg(p.bmax));

[xk, yk, xa, ya] = polozenie_stawow(alfa, beta, p.lf, p.lt);

p0 = punkt_startowy(t, xk, yk, xa, ya);
wypisz_parametry('start (maksima i odcinki)', p0);

fprintf('fminsearch, bez szumu...\n');
wyn = estymuj_fminsearch(t, xk, yk, xa, ya, p0);
wypisz_parametry('fminsearch, bez szumu', wyn);
fprintf('  SSE start = %.4g, SSE min = %.4g\n', wyn.sse0, wyn.sse);

p2 = p;
p2.f = 1.10;
p2.amax = deg2rad(22);
p2.bmax = deg2rad(40);
p2.lf = 40;
p2.lt = 34;
[t2, z2] = symuluj_chod(p2, 3 / p2.f, dt);
[xk2, yk2, xa2, ya2] = polozenie_stawow(z2(:, 1), z2(:, 2), p2.lf, p2.lt);
wyn2 = estymuj_fminsearch(t2, xk2, yk2, xa2, ya2);
wypisz_parametry('drugi zestaw, prawda', p2);
wypisz_parametry('drugi zestaw, fminsearch', wyn2);

blad_rzutu = sprawdz_rzut(t, xk, yk, xa, ya);
fprintf('max |blad rzutu Vicon -> model| = %.3e cm\n', blad_rzutu);

rng(1);
sigma = [0, 0.1, 0.5, 1, 2];
N = 10;
fprintf('badanie szumu, fminsearch, N = %d...\n', N);
tab = badanie_szumu(t, xk, yk, xa, ya, p, sigma, N);
zapis_tabeli(tab, fullfile(katalog, 'szum.txt'));
save(fullfile(katalog, 'szum.mat'), 'tab', 'p', 'sigma', 'N', 'wyn', 'wyn2', 'p2');

rng(1);
[xk_s, yk_s, xa_s, ya_s] = dodaj_szum(xk, yk, xa, ya, 1);
wyn_s = estymuj_fminsearch(t, xk_s, yk_s, xa_s, ya_s);

rysuj_fale(t, alfa, alfa_wzor, beta, p.bmax, katalog);
rysuj_noge(xk, yk, xa, ya, katalog);
rysuj_szum(tab, katalog);
rysuj_dopasowanie(t, xk, yk, xa, ya, wyn, katalog, 'dopasowanie_czyste.png');
rysuj_dopasowanie(t, xk_s, yk_s, xa_s, ya_s, wyn_s, katalog, 'dopasowanie_szum1cm.png');
rysuj_katy_szum(t, xk_s, yk_s, xa_s, ya_s, wyn_s, katalog);

fid = fopen(fullfile(katalog, 'podsumowanie.txt'), 'w');
fprintf(fid, 'zestaw1 prawda: f=%.4f amax=%.4f bmax=%.4f lf=%.4f lt=%.4f\n', ...
    p.f, rad2deg(p.amax), rad2deg(p.bmax), p.lf, p.lt);
fprintf(fid, 'zestaw1 start:  f=%.4f amax=%.4f bmax=%.4f lf=%.4f lt=%.4f\n', ...
    p0.f, rad2deg(p0.amax), rad2deg(p0.bmax), p0.lf, p0.lt);
fprintf(fid, 'zestaw1 est:    f=%.4f amax=%.4f bmax=%.4f lf=%.4f lt=%.4f sse=%.6g\n', ...
    wyn.f, rad2deg(wyn.amax), rad2deg(wyn.bmax), wyn.lf, wyn.lt, wyn.sse);
fprintf(fid, 'zestaw2 prawda: f=%.4f amax=%.4f bmax=%.4f lf=%.4f lt=%.4f\n', ...
    p2.f, rad2deg(p2.amax), rad2deg(p2.bmax), p2.lf, p2.lt);
fprintf(fid, 'zestaw2 est:    f=%.4f amax=%.4f bmax=%.4f lf=%.4f lt=%.4f sse=%.6g\n', ...
    wyn2.f, rad2deg(wyn2.amax), rad2deg(wyn2.bmax), wyn2.lf, wyn2.lt, wyn2.sse);
fprintf(fid, 'beta_max_z_modelu_deg %.6f  beta_max_z_przebiegu_deg %.6f\n', ...
    rad2deg(p.bmax), rad2deg(max(beta)));
fclose(fid);

fprintf('wyniki w %s\n', katalog);

function wypisz_parametry(nazwa, wyn)
fprintf('%s\n', nazwa);
fprintf('  f = %.4f Hz, amax = %.3f deg, bmax = %.3f deg, lf = %.3f cm, lt = %.3f cm\n', ...
    wyn.f, rad2deg(wyn.amax), rad2deg(wyn.bmax), wyn.lf, wyn.lt);
end

function zapis_tabeli(tab, sciezka)
nazwy = {'f', 'amax_deg', 'bmax_deg', 'lf', 'lt'};
fid = fopen(sciezka, 'w');
fprintf(fid, 'sigma_cm  parametr  obciazenie  odchylenie  rmse  n  sse_srednie\n');
for i = 1:numel(tab)
    for j = 1:numel(nazwy)
        w = tab(i).(nazwy{j});
        fprintf(fid, '%.2f  %s  %.6g  %.6g  %.6g  %d  %.6g\n', ...
            tab(i).sigma, nazwy{j}, w.obciazenie, w.odchylenie, w.rmse, ...
            tab(i).n, tab(i).sse_srednie);
    end
end
fclose(fid);

fprintf('sigma [cm] | RMSE f [Hz] | amax [deg] | bmax [deg] | lf [cm] | lt [cm]\n');
for i = 1:numel(tab)
    fprintf('%10.2f | %11.4f | %10.3f | %10.3f | %7.3f | %7.3f\n', ...
        tab(i).sigma, tab(i).f.rmse, tab(i).amax_deg.rmse, ...
        tab(i).bmax_deg.rmse, tab(i).lf.rmse, tab(i).lt.rmse);
end
end

function rysuj_fale(t, alfa, alfa_wzor, beta, bmax, katalog)
fig = figure('Visible', 'off');
tiledlayout(2, 1);
nexttile;
plot(t, rad2deg(alfa), t, rad2deg(alfa_wzor), '--');
grid on;
xlabel('t [s]');
ylabel('\alpha [deg]');
legend('ode45', 'wzor', 'Location', 'best');
nexttile;
plot(t, rad2deg(beta));
yline(rad2deg(bmax), '--');
grid on;
xlabel('t [s]');
ylabel('\beta [deg]');
legend('\beta(t)', '\beta_{max}', 'Location', 'best');
exportgraphics(fig, fullfile(katalog, 'fale.png'));
close(fig);
end

function rysuj_noge(xk, yk, xa, ya, katalog)
fig = figure('Visible', 'off');
hold on;
grid on;
axis equal;
n = numel(xk);
wybrane = round(linspace(1, n, 8));
for i = wybrane
    plot([0, xk(i), xa(i)], [0, yk(i), ya(i)], '-o');
end
xlabel('x [cm]');
ylabel('y [cm]');
exportgraphics(fig, fullfile(katalog, 'noga.png'));
close(fig);
end

function rysuj_szum(tab, katalog)
fig = figure('Visible', 'off');
s = [tab.sigma];
plot(s, arrayfun(@(w) w.f.rmse, tab), '-o', ...
    s, arrayfun(@(w) w.amax_deg.rmse, tab), '-o', ...
    s, arrayfun(@(w) w.bmax_deg.rmse, tab), '-o', ...
    s, arrayfun(@(w) w.lf.rmse, tab), '-o', ...
    s, arrayfun(@(w) w.lt.rmse, tab), '-o');
grid on;
xlabel('\sigma [cm]');
ylabel('RMSE');
legend('f [Hz]', '\alpha_{max} [deg]', '\beta_{max} [deg]', 'l_f [cm]', 'l_t [cm]', ...
    'Location', 'best');
exportgraphics(fig, fullfile(katalog, 'szum.png'));
close(fig);
end

function rysuj_dopasowanie(t, xk, yk, xa, ya, wyn, katalog, nazwa)
fig = figure('Visible', 'off');
tiledlayout(2, 1);
nexttile;
plot(t, xk, t, wyn.xk, '--', t, xa, t, wyn.xa, '--');
grid on;
xlabel('t [s]');
ylabel('x [cm]');
legend('x_k', 'model', 'x_a', 'model', 'Location', 'best');
nexttile;
plot(t, yk, t, wyn.yk, '--', t, ya, t, wyn.ya, '--');
grid on;
xlabel('t [s]');
ylabel('y [cm]');
legend('y_k', 'model', 'y_a', 'model', 'Location', 'best');
exportgraphics(fig, fullfile(katalog, nazwa));
close(fig);
end

function rysuj_katy_szum(t, xk, yk, xa, ya, wyn, katalog)
[alfa, beta] = geometria(xk, yk, xa, ya);
fig = figure('Visible', 'off');
tiledlayout(2, 1);
nexttile;
plot(t, rad2deg(alfa), t, rad2deg(wyn.alfa_m), '--');
grid on;
xlabel('t [s]');
ylabel('\alpha [deg]');
legend('z pomiaru', 'model', 'Location', 'best');
nexttile;
plot(t, rad2deg(beta), t, rad2deg(wyn.beta_m), '--');
grid on;
xlabel('t [s]');
ylabel('\beta [deg]');
legend('z pomiaru', 'model', 'Location', 'best');
exportgraphics(fig, fullfile(katalog, 'katy_szum1cm.png'));
close(fig);
end

function blad = sprawdz_rzut(t, xk, yk, xa, ya)
kat = deg2rad(25);
e = [cos(kat), sin(kat)];
n = numel(t);
biodro = [t * 80 * e, zeros(n, 1)];
kolano = biodro + xk * [e, 0] + yk * [0, 0, 1];
kostka = biodro + xa * [e, 0] + ya * [0, 0, 1];
dane = konczyna_z_pig(biodro * 10, kolano * 10, kostka * 10, 1 / median(diff(t)));
blad = max([abs(dane.xk - xk); abs(dane.yk - yk); abs(dane.xa - xa); abs(dane.ya - ya)]);
end
