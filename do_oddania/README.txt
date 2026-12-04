Modelowanie chodu człowieka
Zadanie projektowe nr 1 · Modelowanie matematyczne

Zawartość

• projekt/main.m odtwarza doświadczenia na danych syntetycznych.
• projekt/analiza_grupy.m odtwarza analizę nagrań chodu.
• projekt/funkcjepomocnicze/ zawiera funkcje wywoływane przez oba programy.
• projekt/wyniki/ zawiera tabele i wykresy z obu części projektu. Podsumowanie testów syntetycznych jest w podsumowanie.txt, a podsumowanie 138 nagrań w podsumowanie_grupy.csv.

Uruchamianie w MATLAB-ie

Obliczenia wykonano w MATLAB-ie R2025b. Ustaw folder roboczy na projekt.

1. Uruchom main, aby odtworzyć dwa testy na danych syntetycznych i badanie wpływu szumu. Wyniki zapiszą się w projekt/wyniki/.

2. Do analizy nagrań pobierz archiwum 138_HealthyPiG.zip z danymi zdrowych osób dorosłych i rozpakuj je do projekt/narzedzia/dane/. Możesz zachować katalogi uczestników z archiwum.
   Dane Van Criekinge i in. w Figshare
   https://doi.org/10.6084/m9.figshare.24192480.v1

3. Rozpakuj MoCap Toolbox do projekt/narzedzia/mocaptoolbox/ tak, aby plik mcread.m znajdował się bezpośrednio w tym folderze.
   Wersja użyta w obliczeniach
   https://github.com/mocaptoolbox/mocaptoolbox/tree/a2c34462f2423bbdd9f464728493437504368ce6

4. Uruchom analiza_grupy, aby odtworzyć wyniki w projekt/wyniki/. Program wybiera pierwszą dostępną próbę chodu każdej osoby i analizuje lewą kończynę. W tabeli wyniki_osob.csv kolumna status zawiera przyczyny pominięcia prób, a RMSE_beta_deg opisuje błąd całego przebiegu kąta zgięcia w stawie kolanowym, wyrażony w stopniach.
