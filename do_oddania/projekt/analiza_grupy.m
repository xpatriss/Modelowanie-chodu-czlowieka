function wyniki = analiza_grupy(katalog_danych)
% Run: pierwsza dostępna próba chodu każdej osoby, lewa kończyna.
% Archiwum 138_HealthyPiG.zip można rozpakować do narzedzia/dane.
% Nagrania: Van Criekinge i in., https://doi.org/10.6084/m9.figshare.24192480.v1
% Można też wskazać katalog rozpakowanego zbioru: analiza_grupy(katalog).
% Dopasowanie minimalizuje SSE współrzędnych kolana i kostki. RMSE kąta
% kolana [°] służy do oceny tego dopasowania na wybranych pełnych cyklach.
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root,'funkcjepomocnicze'));
if nargin < 1
    katalog_danych = fullfile(root,'narzedzia','dane');
end
toolbox = fullfile(root,'narzedzia','mocaptoolbox');
if isfolder(toolbox), addpath(toolbox); end
assert(exist('mcread','file') == 2,'Do odczytu nagrań potrzebny jest MoCap Toolbox.');

pliki = dir(fullfile(katalog_danych,'**','*.c3d'));
assert(~isempty(pliki),'Brak plików C3D w katalogu %s.',katalog_danych);
% Numery porównujemy jako liczby. Próba 0 to kalibracja na stojąco.
indeks = nan(numel(pliki),2);
for k = 1:numel(pliki)
    numery = regexpi(pliki(k).name,'^SUBJ(\d+)\s*\((\d+)\)\.c3d$','tokens','once');
    if ~isempty(numery), indeks(k,:) = str2double(numery); end
end

osoby = (1:138)';
kolumny = {'proba','cykle','N','f_model_Hz','amax_deg','bmax_deg','lf_cm','lt_cm', ...
    'SSE_cm2','RMSE_wspolrzednej_cm','RMSE_beta_deg','szczyt_pomiar_deg','szczyt_model_deg', ...
    'f_pomiar_Hz','RMSE_alfa_deg','lf_pomiar_2D_cm','lt_pomiar_2D_cm'};
wyniki = [table(osoby,'VariableNames',{'SUBJ'}), ...
    array2table(nan(numel(osoby),numel(kolumny)),'VariableNames',kolumny)];
wyniki.strona = repmat("L",numel(osoby),1);
wyniki.wznowiono = false(numel(osoby),1);
wyniki.status = strings(numel(osoby),1);
przebiegi = cell(numel(osoby),1);

for i = 1:numel(osoby)
    proby = find(indeks(:,1) == osoby(i) & indeks(:,2) > 0);
    if isempty(proby)
        wyniki.status(i) = "Brak próby chodu";
        continue
    end
    nr = min(indeks(proby,2));
    wybrany = proby(indeks(proby,2) == nr);
    wyniki.proba(i) = nr;
    if numel(wybrany) ~= 1
        wyniki.status(i) = "Kilka plików tej samej próby";
        continue
    end
    plik = pliki(wybrany);
    try
        w = analizuj_nagranie(fullfile(plik.folder,plik.name),'L',true);
        d = w.dane;
        if w.status == 0
            % Po wyczerpaniu limitu wracamy do znalezionych parametrów.
            % Próg zmiany całej sumy kwadratów to teraz 0,001 cm².
            wyniki.wznowiono(i) = true;
            opcje = optimset(Display='off',MaxFunEvals=2000,MaxIter=1200, ...
                TolX=1e-5,TolFun=1e-3);
            w = estymuj_fminsearch(d.t,d.xk,d.yk,d.xa,d.ya,w,opcje);
        end
        assert(w.status == 1,'Optymalizacja nie osiągnęła zbieżności.');
        [alfa,beta,lf,lt] = geometria(d.xk,d.yk,d.xa,d.ya);
        pomiar = rad2deg(beta);
        model = rad2deg(w.beta_m);
        n = numel(d.t);
        assert(all(isfinite([pomiar;model;w.sse])) && w.sse < 1e12, ...
            'Niepoprawny wynik dopasowania.');
        assert(all(d.yk < 0) && all(d.ya < d.yk),'Niepoprawna geometria stawów.');
        rmse = sqrt(mean((model-pomiar).^2));
        cykle = numel(d.minima)-1;
        alfa_model = -w.amax*cos(2*pi*w.f*d.t);
        wyniki{i,kolumny} = [nr,cykle,n,w.f,rad2deg(w.amax), ...
            rad2deg(w.bmax),w.lf,w.lt,w.sse,sqrt(w.sse/(4*n)), ...
            rmse,max(pomiar),max(model),cykle/(d.t(end)-d.t(1)), ...
            sqrt(mean(rad2deg(alfa_model-alfa).^2)),median(lf),median(lt)];
        przebiegi{i} = [d.t,pomiar,model];
        wyniki.status(i) = "OK";
        fprintf('SUBJ%02d (%d/138): RMSE kolana %.2f°\n',osoby(i),i,rmse);
    catch blad
        wyniki.status(i) = string(blad.message);
        fprintf('SUBJ%02d pominięty: %s\n',osoby(i),blad.message);
    end
end

katalog = fullfile(root,'wyniki');
if ~isfolder(katalog), mkdir(katalog); end
podsumuj_grupe(wyniki,przebiegi,katalog);
writetable(wyniki,fullfile(katalog,'wyniki_osob.csv'));
end
