# Projekt 1 — notatka dla zespołu

Zespół 1 · Oliwia, Patrycja i Ziemek.

W MATLAB-ie ustaw folder roboczy na `projekt`. Polecenie `main` odtwarza doświadczenia syntetyczne. Polecenie `konsultacje` odtwarza tabelę i oba wykresy dla trzech nagrań. Gotowe materiały można również otworzyć bez MATLAB-a.

Metoda w kodzie jest zgodna z konsultacją: **`fminsearch`** na sumie kwadratów różnic współrzędnych kolana i kostki.

## Zadanie w jednym akapicie

Model jednej nogi, biodro w (0, 0). Szukamy pięciu liczb określających częstotliwość, wychylenie kości udowej i zgięcie w stawie kolanowym oraz długości dwóch odcinków nogi. Najpierw sami generujemy chód i odzyskujemy znane parametry z położeń stawów. Potem dodajemy do położeń losowy błąd. Na końcu dopasowujemy model do pomiarów Vicon.

Jeden herc oznacza jeden pełny cykl tej samej nogi na sekundę.

## Co prowadzący podkreślił o kątach

`amax` jest naprawdę największym wychyleniem kości udowej. W symulacji `alfa` chodzi od −18° do +18°.

`bmax` nie jest największym `beta`. W tym samym przebiegu `bmax = 30°`, a `beta` dochodzi do 31,9° i ma dwie górki na krok. Start bierzemy jako `max(beta)`, a `fminsearch` schodzi do właściwego `bmax`.

## Jak liczymy te pięć liczb

1. Z geometrii: długości odcinków (mediana), kąty.
2. Punkt startowy: `f` z odstępu między maksimami `alfa` (po lekkim wygładzeniu, bo szum dubluje szczyty), `amax = max(alfa)`, `bmax = max(beta)`, długości z odcinków.
3. Funkcja celu: rozwiązujemy układ, liczymy `x,y` kolana i kostki, sumujemy kwadraty różnic względem pomiaru.
4. `fminsearch` schodzi do minimum. Parametry trzymane dodatnie przez logarytm (`param_do_wektor`).

W każdej klatce odejmujemy położenie biodra. Ustawiamy oś poziomą w kierunku chodu, a pionową w górę. Początek porównania przypada na wychylenie kości udowej do tyłu. W tej chwili model zakłada wyprostowane kolano (β = 0°). W nagraniu kolano może być już zgięte.

## Co już wychodzi

Bez szumu, zestaw z instrukcji: start `f ≈ 0,949`, `bmax ≈ 31,7°`; po `fminsearch` dokładnie `0,95 Hz`, `18°`, `30°`, `36 cm`, `32 cm`. SSE spada z 84 do praktycznie zera.

Drugi zestaw (`1,10 Hz`, `22°`, `40°`, `40 cm`, `34 cm`) też wraca do prawdy.

Szum, 10 powtórzeń, RMSE:

| σ [cm] | f [Hz] | amax [deg] | bmax [deg] | lf [cm] | lt [cm] |
|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 0 | 0 |
| 0,1 | 0,0000 | 0,006 | 0,026 | 0,007 | 0,012 |
| 0,5 | 0,0001 | 0,030 | 0,084 | 0,036 | 0,041 |
| 1 | 0,0002 | 0,104 | 0,230 | 0,065 | 0,076 |
| 2 | 0,0005 | 0,137 | 0,361 | 0,126 | 0,168 |

Spośród dwóch parametrów kątowych większy błąd ma `bmax`. Przy szumie 2 cm błąd częstotliwości wyniósł około 0,0005 Hz. Każdą kolumnę czytamy w jej własnych jednostkach.

## Co pokazać na konsultacjach

1. Otwórz [kąty w symulacji](wyniki/fale.png). Dla parametrów z zadania kąt wychylenia kości udowej osiąga 18°, a kolano dochodzi do 31,9° przy zadanym `bmax = 30°`. Bez szumu program odzyskuje wszystkie pięć zadanych wartości z dokładnością do zaokrąglenia.
2. Pokaż tabelę szumu powyżej. Przy szumie 1 cm błąd RMSE parametru kąta kolana wynosi około 0,23°. Pomiary syntetyczne powstały z tych samych równań, które potem dopasowujemy.
3. Otwórz [porównanie kątów](konsultacje/03_katy_z_nagran.png) oraz [położenie kolana i kostki](konsultacje/04_polozenie_stawow.png). Każda kolumna to jedna osoba. Niebieska linia przedstawia pomiar, a pomarańczowa dopasowany model.

| Osoba | Częstotliwość z pomiaru [Hz] | Z modelu [Hz] | Największe zgięcie kolana w pomiarze [°] | W modelu [°] | RMSE współrzędnej [cm] |
|---|---:|---:|---:|---:|---:|
| SUBJ01 | 0,94 | 0,96 | 65,4 | 25,3 | 4,36 |
| SUBJ02 | 0,97 | 0,98 | 60,7 | 15,3 | 4,59 |
| SUBJ03 | 0,85 | 0,87 | 60,2 | 5,2 | 4,75 |

W tych trzech próbach model odtwarza rytm cyklu z różnicą poniżej 0,03 Hz. Na wykresie kostki dobrze widać okresowość ruchu w poziomie. Gdy osoba zgina kolano i unosi kostkę, model zaniża zarówno duży szczyt zgięcia, jak i wysokość uniesienia. Największą różnicę szczytów kolana widać u SUBJ03 (około 55°). Celem optymalizacji jest dopasowanie czterech współrzędnych łącznie. Dobry rytm nie gwarantuje zgodności każdego kąta.

[Pełna tabela](konsultacje/05_parametry.csv) zawiera pięć dopasowanych parametrów i granice wykorzystanych fragmentów. SSE jest sumą kwadratów różnic dla czterech współrzędnych kolana i kostki we wszystkich N klatkach. RMSE współrzędnej to √(SSE / (4N)), w centymetrach. Częstotliwość pomiarową liczymy jako liczbę pełnych cykli podzieloną przez ich łączny czas. Kąty pomiarowe obliczamy z kierunków dwóch odcinków nogi w płaszczyźnie chodu.

## Jak odtworzyć pomiary rzeczywiste

Wybraliśmy pierwsze trzy osoby z części zbioru dla zdrowych dorosłych, zawsze próbę chodu nr 1 i lewą nogę. Wszystkie trzy nagrania mają 100 klatek/s. W każdym porównujemy dwa pełne cykle. Granice wyznaczają pierwszy i ostatni wyraźny dołek kąta wychylenia kości udowej w ciągłym odcinku z poprawnymi danymi. Wygładzanie obejmuje 5 próbek i służy wyłącznie do wybrania granic. Do dopasowania wykorzystujemy oryginalne współrzędne.

Na tym komputerze wystarczy uruchomić `konsultacje` w folderze `projekt`. Po sklonowaniu repozytorium na inny komputer trzeba uzupełnić dwa lokalne katalogi pomijane przez Git.

- Do `projekt/narzedzia/dane/` skopiuj pliki `SUBJ1 (1).c3d`, `SUBJ2 (1).c3d`, `SUBJ3 (1).c3d` z folderów SUBJ01–SUBJ03 w archiwum `138_HealthyPiG.zip`. Próba oznaczona (0) jest kalibracją na stojąco. [Van Criekinge i in., Figshare](https://doi.org/10.6084/m9.figshare.24192480.v1)
- Umieść MoCap Toolbox w `projekt/narzedzia/mocaptoolbox/`, tak aby bezpośrednio w tym katalogu leżał `mcread.m`. Skrypt sam dodaje ten katalog do ścieżki MATLAB-a. Przeliczono w MATLAB-ie R2025b z rewizją toolboxa `a2c34462f2423bbdd9f464728493437504368ce6`. [MoCap Toolbox](https://github.com/mocaptoolbox/mocaptoolbox/tree/a2c34462f2423bbdd9f464728493437504368ce6)

Kody Plug-in Gait, jedna noga:

| kod | staw |
|---|---|
| `LFEP` albo `RFEP` | biodro |
| `LFEO` albo `RFEO` | kolano |
| `LTIO` albo `RTIO` | kostka |

Pojedynczą próbę można też przeanalizować przez `analizuj_nagranie('narzedzia/dane/SUBJ1 (1).c3d', 'L', true)` po dodaniu MoCap Toolbox do ścieżki.

## Pliki, które się liczą

| plik | rola |
|---|---|
| `main.m` | syntetyka, dwa zestawy, szum, rysunki |
| `estymuj_fminsearch.m` | wynik do oddania |
| `punkt_startowy.m` | maksima i odcinki |
| `funkcja_celu.m` | suma kwadratów |
| `trajektoria_modelu.m` | ode45 → x, y |
| `przesun_do_szczytu.m` | t = 0 w maksymalnym wychyleniu kości udowej w tył |
| `wczytaj_c3d.m`, `konczyna_z_pig.m` | nagranie |
| `analizuj_nagranie.m` | cała ścieżka na `.c3d` |

Rysunki: `wyniki/fale.png`, `noga.png`, `dopasowanie_czyste.png`, `dopasowanie_szum1cm.png`, `katy_szum1cm.png`, `szum.png`.
