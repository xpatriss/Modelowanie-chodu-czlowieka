# Projekt 1 — notatka dla zespołu

Zespół 1: Oliwia Partyka, Patrycja Borkowska.
Kod: folder `projekt2`. Uruchomienie: w MATLAB-ie `cd` do tego folderu i `main`.
Wstępny raport: `raport_wstepny.tex` (złożyć razem z katalogiem `wyniki/`).

Metoda w kodzie jest zgodna z konsultacją: **`fminsearch`** na sumie kwadratów różnic współrzędnych kolana i kostki.

## Zadanie w jednym akapicie

Model jednej nogi, biodro w (0, 0). Pięć liczb: `f`, `amax`, `bmax`, `lf`, `lt`. Najpierw sami generujemy chód, udajemy że liczb nie znamy i odzyskujemy je z `x,y`. Potem dokładamy losowy błąd. Na końcu to samo na nagraniu Vicon (jeszcze nie ściągniętym).

Jeden herc to jeden krok na sekundę. Krok to jeden pełny obieg: od postawienia stopy do następnego.

## Co prowadzący podkreślił o kątach

`amax` jest naprawdę największym wychyleniem uda. W symulacji `alfa` chodzi od −18° do +18°.

`bmax` nie jest największym `beta`. W tym samym przebiegu `bmax = 30°`, a `beta` dochodzi do 31,9° i ma dwie górki na krok. Start bierzemy jako `max(beta)`, a `fminsearch` schodzi do właściwego `bmax`.

## Jak liczymy te pięć liczb

1. Z geometrii: długości odcinków (mediana), kąty.
2. Punkt startowy: `f` z odstępu między maksimami `alfa` (po lekkim wygładzeniu, bo szum dubluje szczyty), `amax = max(alfa)`, `bmax = max(beta)`, długości z odcinków.
3. Funkcja celu: rozwiązujemy układ, liczymy `x,y` kolana i kostki, sumujemy kwadraty różnic względem pomiaru.
4. `fminsearch` schodzi do minimum. Parametry trzymane dodatnie przez logarytm (`param_do_wektor`).

Na nagraniu najpierw odejmujemy biodro, potem przesuwamy czas tak, żeby `t = 0` było w pierwszym szczycie uda do tyłu. Warunek początkowy modelu jest wtedy ten sam co w instrukcji.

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

Najszybciej psuje się `bmax`, potem kąt uda i długości. Tempo prawie stoi.

## Nagranie (do zrobienia)

Zbiór: https://doi.org/10.6084/m9.figshare.c.6503791 — zdrowi dorośli, nie osoby po udarze.

Potrzebny MoCap Toolbox: https://github.com/mocaptoolbox/mocaptoolbox

Kody Plug-in Gait, jedna noga:

| kod | staw |
|---|---|
| `LFEP` albo `RFEP` | biodro |
| `LFEO` albo `RFEO` | kolano |
| `LTIO` albo `RTIO` | kostka |

Po wczytaniu: `analizuj_nagranie('plik.c3d', 'L')`.

Na konsultacji wyników: kilka osób, nie 130. Na oko dwie górki kolana. Do sprawozdania suma kwadratów, jeden przykład trafiony i jeden słaby, potem ta sama miara na większej grupie. Wykres kątów i `x,y`.

## Pliki, które się liczą

| plik | rola |
|---|---|
| `main.m` | syntetyka, dwa zestawy, szum, rysunki |
| `estymuj_fminsearch.m` | wynik do oddania |
| `punkt_startowy.m` | maksima i odcinki |
| `funkcja_celu.m` | suma kwadratów |
| `trajektoria_modelu.m` | ode45 → x, y |
| `przesun_do_szczytu.m` | t = 0 w szczycie uda w tył |
| `wczytaj_c3d.m`, `konczyna_z_pig.m` | nagranie |
| `analizuj_nagranie.m` | cała ścieżka na `.c3d` |

`estymuj_dwuetapowo.m` zostaje w folderze, **nie jest metodą ze sprawozdania**.

Rysunki: `wyniki/fale.png`, `noga.png`, `dopasowanie_czyste.png`, `dopasowanie_szum1cm.png`, `katy_szum1cm.png`, `szum.png`.
