function podsumuj_grupe(wyniki,przebiegi,katalog)
% Statystyki po osobach: do rozkładu każda poprawna próba wnosi jeden RMSE.
ok = find(wyniki.status == "OK");
assert(~isempty(ok),'Brak poprawnych dopasowań: %s',strjoin(unique(wyniki.status),'; '));
blad = wyniki.RMSE_beta_deg(ok);
[minimum,lepszy] = min(blad);
[maksimum,slabszy] = max(blad);
med = median(blad);
ile_zanizonych = nnz(wyniki.szczyt_model_deg(ok) < wyniki.szczyt_pomiar_deg(ok));
podsumowanie = table(height(wyniki),numel(ok),height(wyniki)-numel(ok),med, ...
    mean(blad),minimum,maksimum,wyniki.SUBJ(ok(lepszy)),wyniki.SUBJ(ok(slabszy)), ...
    ile_zanizonych,'VariableNames',{'liczba_osob','poprawne','pominiete', ...
    'mediana_RMSE_deg','srednia_RMSE_deg','min_RMSE_deg','max_RMSE_deg', ...
    'SUBJ_min','SUBJ_max','zanizony_szczyt_kolana'});
writetable(podsumowanie,fullfile(katalog,'podsumowanie_grupy.csv'));
disp(podsumowanie)

widoczne = matlab.lang.OnOffSwitchState(usejava('desktop') && ~batchStartupOptionUsed);
fig = figure('Visible',widoczne,'Theme','light','Position',[60 60 800 430]);
histogram(blad,'BinWidth',2,'FaceColor',[0.12 0.41 0.61]);
xline(med,'--',sprintf('Mediana %.2f°',med),'LineWidth',1.5);
xlabel('RMSE kąta zgięcia w stawie kolanowym [°]'); ylabel('Liczba osób');
title(sprintf('Błąd dopasowania dla lewej kończyny (n = %d)',numel(ok)));
grid on
exportgraphics(fig,fullfile(katalog,'histogram_RMSE.png'),'Resolution',150);
if ~widoczne, close(fig); end

fig = figure('Visible',widoczne,'Theme','light','Position',[60 60 950 480]);
tiledlayout(fig,1,2,'TileSpacing','compact','Padding','compact');
wybrane = ok([lepszy,slabszy]);
opisy = ["Najmniejszy RMSE","Największy RMSE"];
for j = 1:2
    i = wybrane(j);
    p = przebiegi{i};
    ax(j) = nexttile;
    plot(p(:,1),p(:,2),'LineWidth',1.6); hold on
    plot(p(:,1),p(:,3),'--','LineWidth',1.6);
    xlabel('Czas od początku fragmentu [s]');
    ylabel('Kąt zgięcia w stawie kolanowym β [°]');
    title({sprintf('%s — SUBJ%02d',opisy(j),wyniki.SUBJ(i)), ...
        sprintf('Próba %d, RMSE %.2f°',wyniki.proba(i),wyniki.RMSE_beta_deg(i))});
    legend('Pomiar','Model','Location','best'); grid on
end
linkaxes(ax,'y');
exportgraphics(fig,fullfile(katalog,'przyklady_kolano.png'),'Resolution',150);
if ~widoczne, close(fig); end
end
