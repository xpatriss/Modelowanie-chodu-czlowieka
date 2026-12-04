function tabela = konsultacje()
root = fileparts(mfilename('fullpath'));
zaplecze = fullfile(root, 'narzedzia');
toolbox = fullfile(zaplecze, 'mocaptoolbox');
if isfolder(toolbox)
    addpath(toolbox);
end
assert(exist('mcread','file') == 2, 'Dodaj MoCap Toolbox do projekt/narzedzia/mocaptoolbox.');
for i = 1:3
    plik = fullfile(zaplecze, 'dane', sprintf('SUBJ%d (1).c3d',i));
    assert(isfile(plik), 'Brakuje nagrania: %s', plik);
end
katalog = fullfile(root, 'konsultacje');
if ~isfolder(katalog)
    mkdir(katalog);
end
pokaz = usejava('desktop') && ~batchStartupOptionUsed;

%% 1. Generujemy trzy cykle i odzyskujemy parametry z położeń stawów.
p = parametry_nominalne();
[t,z] = symuluj_chod(p, 3/p.f, 0.01);
[xk,yk,xa,ya] = polozenie_stawow(z(:,1),z(:,2),p.lf,p.lt);
start = punkt_startowy(t,xk,yk,xa,ya);
wyn = estymuj_fminsearch(t,xk,yk,xa,ya,start);
parametry = @(s) [s.f,rad2deg(s.amax),rad2deg(s.bmax),s.lf,s.lt];
disp('1. Odzyskiwanie parametrów z pomiaru bez szumu')
disp(array2table([parametry(p);parametry(wyn.p0);parametry(wyn)], ...
    'RowNames',{'Zadane','Start','Dopasowane'}, ...
    'VariableNames',{'f [Hz]','αmax [°]','βmax [°]','Kość udowa [cm]','Kość piszczelowa [cm]'}))
fprintf('SSE od %.2f do %.3g cm². Szczyt zgięcia kolana %.2f°.\n', ...
    wyn.sse0,wyn.sse,max(rad2deg(z(:,2))));
fig = okno('1. Kąty w symulacji',pokaz,[850 580]);
tiledlayout(fig,2,1);
nexttile;
plot(t,rad2deg(z(:,1)),t,-rad2deg(p.amax)*cos(2*pi*p.f*t),'--');
grid on; ylabel('Zgięcie w stawie biodrowym α [°]');
legend('ode45','Wzór analityczny','Location','best');
nexttile;
plot(t,rad2deg(z(:,2))); yline(rad2deg(p.bmax),'--');
grid on; ylabel('Zgięcie w stawie kolanowym β [°]'); xlabel('Czas [s]');
legend('Kąt z modelu','Parametr βmax','Location','best');
zapisz_wykres(fig,katalog,'01_katy_z_symulacji.png',pokaz);
dalej(pokaz,'badanie szumu');

%% 2. Dodajemy losowy błąd do czterech współrzędnych i ponawiamy estymację.
disp('2. Badanie szumu — po 10 losowań dla każdego dodatniego poziomu.')
rng(1,'twister');
sigma = [0 0.1 0.5 1 2];
tab = badanie_szumu(t,xk,yk,xa,ya,p,sigma,10);
fig = okno('2. Wpływ szumu',pokaz,[900 620]);
tiledlayout(fig,3,1,'TileSpacing','compact');
nexttile; plot(sigma,arrayfun(@(w) w.f.rmse,tab),'-o');
grid on; ylabel('RMSE [Hz]'); legend('Częstotliwość cyklu','Location','best');
nexttile; plot(sigma,arrayfun(@(w) w.amax_deg.rmse,tab),'-o', ...
    sigma,arrayfun(@(w) w.bmax_deg.rmse,tab),'-s');
grid on; ylabel('RMSE [°]'); legend('αmax','βmax','Location','best');
nexttile; plot(sigma,arrayfun(@(w) w.lf.rmse,tab),'-o', ...
    sigma,arrayfun(@(w) w.lt.rmse,tab),'-s');
grid on; ylabel('RMSE [cm]'); xlabel('Odchylenie szumu σ [cm]');
legend('Długość kości udowej','Długość kości piszczelowej','Location','best');
zapisz_wykres(fig,katalog,'02_wplyw_szumu.png',pokaz);
dalej(pokaz,'trzy nagrania chodu');

%% 3. Wczytujemy pliki C3D i dopasowujemy model do każdej osoby.
for i = 1:3
    plik = sprintf('SUBJ%d (1).c3d', i);
    fprintf('Dopasowanie %d/3 — %s, lewa noga.\n',i,plik);
    w = analizuj_nagranie(fullfile(zaplecze, 'dane', plik), 'L', true);
    assert(w.status == 1, 'Optymalizacja dla %s nie osiągnęła zbieżności.', plik);
    d = w.dane;
    [alfa, beta] = geometria(d.xk, d.yk, d.xa, d.ya);
    n = numel(d.t);
    roznice = [w.xk-d.xk, w.yk-d.yk, w.xa-d.xa, w.ya-d.ya];
    assert(all(isfinite(roznice), 'all') && all(d.yk < 0) && all(d.ya < d.yk));
    assert(abs(sum(roznice.^2,'all') - w.sse) < 1e-6 * max(1,w.sse));
    katy{i} = rad2deg([alfa, beta]); %#ok<AGROW>
    model_katy{i} = rad2deg([w.alfa_m, w.beta_m]); %#ok<AGROW>
    polozenia{i} = [d.xk, d.yk, d.xa, d.ya]; %#ok<AGROW>
    model_polozenia{i} = [w.xk, w.yk, w.xa, w.ya]; %#ok<AGROW>
    czas{i} = d.t; %#ok<AGROW>

    % Numery próbek względem początku pliku C3D, liczone od 1.
    brzegi = w.surowe.pierwsza_probka - 1 + d.minima([1,end]);
    cykle = numel(d.minima)-1;
    blad_katow = sqrt(mean((katy{i}-model_katy{i}).^2,1));
    wiersze(i,:) = [i, 1, w.surowe.fs, brzegi(:).', n, cykle, ...
        cykle/d.t(end), w.f, rad2deg(w.amax),rad2deg(w.bmax), w.lf,w.lt, ...
        w.sse, sqrt(w.sse/(4*n)), blad_katow, ...
        max(katy{i}(:,2)), max(model_katy{i}(:,2))]; %#ok<AGROW>
end
tabela = array2table(wiersze, 'VariableNames', {'SUBJ','proba','fs_Hz', ...
    'od_probki','do_probki','N','cykle','f_pomiar_Hz','f_model_Hz', ...
    'amax_deg','bmax_deg','lf_cm','lt_cm','SSE_cm2','RMSE_cm', ...
    'RMSE_alfa_deg','RMSE_beta_deg','szczyt_beta_pomiar_deg','szczyt_beta_model_deg'});
tabela.strona = repmat("L",height(tabela),1);
writetable(tabela, fullfile(katalog,'05_parametry.csv'));
rysuj_porownanie(czas, katy, model_katy, {'Staw biodrowy α [°]', 'Staw kolanowy β [°]'}, ...
    'Kąty lewej nogi', katalog,'03_katy_z_nagran.png',pokaz);
dalej(pokaz,'położenia stawów i tabela wyników');
rysuj_porownanie(czas, polozenia, model_polozenia, ...
    {'Kolano x [cm]','Kolano y [cm]','Kostka x [cm]','Kostka y [cm]'}, ...
    'Położenie względem biodra', katalog,'04_polozenie_stawow.png',pokaz);
disp(tabela(:,{'SUBJ','f_pomiar_Hz','f_model_Hz','szczyt_beta_pomiar_deg', ...
    'szczyt_beta_model_deg','RMSE_cm'}))
fprintf('Pełna tabela i cztery wykresy: %s\n',katalog);
end

function rysuj_porownanie(czas, pomiar, model, etykiety, naglowek, katalog, plik, pokaz)
liczba = numel(etykiety);
fig = okno(naglowek,pokaz,[1260 210*liczba+90]);
uklad = tiledlayout(fig,liczba,3,'TileSpacing','compact','Padding','compact');
title(uklad,[naglowek ' — próba 1, lewa noga']);
for k = 1:liczba
    for i = 1:3
        ax(i) = nexttile(uklad);
        plot(czas{i},pomiar{i}(:,k),'Color',[0 .3 .55],'LineWidth',1.6);
        hold on
        plot(czas{i},model{i}(:,k),'--','Color',[.75 .25 .04],'LineWidth',1.6);
        grid on
        xlim([0 czas{i}(end)]);
        if i == 1, ylabel(etykiety{k}); end
        if k == 1, title(sprintf('SUBJ%02d',i)); end
        if k == liczba, xlabel('Czas od początku cyklu [s]'); end
    end
    linkaxes(ax,'y');
end
lg = legend(ax(end),{'Pomiar','Model'},'Orientation','horizontal');
lg.Layout.Tile = 'south';
zapisz_wykres(fig,katalog,plik,pokaz);
end

function fig = okno(nazwa,pokaz,rozmiar)
fig = figure('Name',nazwa,'NumberTitle','off','Visible',matlab.lang.OnOffSwitchState(pokaz), ...
    'Position',[40 40 rozmiar],'Theme','light','Color','white');
end

function zapisz_wykres(fig,katalog,plik,pokaz)
drawnow;
exportgraphics(fig,fullfile(katalog,plik),'Resolution',150);
if ~pokaz
    close(fig);
end
end

function dalej(pokaz,nastepny_etap)
if pokaz
    input(sprintf('Dalej: %s. Naciśnij Enter w Command Window. ',nastepny_etap),'s');
end
end
