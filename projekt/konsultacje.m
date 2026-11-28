function tabela = konsultacje()
% Uruchom w MATLAB-ie poleceniem konsultacje z folderu projekt.
root = fileparts(mfilename('fullpath'));
zaplecze = fullfile(root, 'zaplecze');
toolbox = fullfile(zaplecze, 'mocaptoolbox');
if isfolder(toolbox)
    addpath(toolbox);
end
katalog = fullfile(root, 'konsultacje');
if ~isfolder(katalog)
    mkdir(katalog);
end

for i = 1:3
    plik = sprintf('SUBJ%d (1).c3d', i);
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
copyfile(fullfile(root,'wyniki','fale.png'),fullfile(katalog,'01_katy_z_symulacji.png'));
copyfile(fullfile(root,'wyniki','szum.png'),fullfile(katalog,'02_wplyw_szumu.png'));
writetable(tabela, fullfile(katalog,'05_parametry.csv'));
rysuj_porownanie(czas, katy, model_katy, {'Udo α [°]', 'Kolano β [°]'}, ...
    'Kąty lewej nogi', fullfile(katalog,'03_katy_z_nagran.png'));
rysuj_porownanie(czas, polozenia, model_polozenia, ...
    {'Kolano x [cm]','Kolano y [cm]','Kostka x [cm]','Kostka y [cm]'}, ...
    'Położenie względem biodra', fullfile(katalog,'04_polozenie_stawow.png'));
disp(tabela)
end

function rysuj_porownanie(czas, pomiar, model, etykiety, naglowek, plik)
liczba = numel(etykiety);
fig = figure('Visible','off','Position',[40 40 1260 210*liczba+90], ...
    'Theme','light','Color','white');
zamknij = onCleanup(@() close(fig));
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
        if k == liczba, xlabel('Czas od wychylenia uda do tyłu [s]'); end
    end
    linkaxes(ax,'y');
end
lg = legend(ax(end),{'Pomiar','Model'},'Orientation','horizontal');
lg.Layout.Tile = 'south';
exportgraphics(fig,plik,'Resolution',150);
end
