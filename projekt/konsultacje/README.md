# Co pokazać na konsultacjach

**Cel projektu.** Z położenia kolana i kostki wyznaczamy pięć parametrów ruchu jednej nogi. W symulacji znamy wartości zadane i możemy sprawdzić dokładność programu. W nagraniu sprawdzamy, jak blisko model odtwarza zmierzony ruch.

| Otwórz | Co pokazać |
|---|---|
| [1. Kąty w symulacji](01_katy_z_symulacji.png) | Bez szumu program odzyskuje zadane 0,95 Hz, 18°, 30°, 36 cm i 32 cm. Zwróćcie uwagę na kolano. Przy parametrze 30° szczyt krzywej wypada przy 31,9°. |
| [2. Wpływ szumu](02_wplyw_szumu.png) | Do współrzędnych dodaliśmy błędy losowe i dla każdego dodatniego poziomu szumu powtórzyliśmy dopasowanie 10 razy. Przy szumie 1 cm błąd RMSE parametru kąta kolana wyniósł 0,23°, a przy 2 cm wzrósł do 0,36°. |
| [3. Kąty w nagraniach](03_katy_z_nagran.png) | Każda kolumna przedstawia dwa cykle lewej nogi innej osoby. Niebieska linia to pomiar, pomarańczowa to model. W dolnym rzędzie widać, jak mocno model zaniża zgięcie kolana. |
| [4. Położenie stawów](04_polozenie_stawow.png) | W dwóch dolnych rzędach prześledźcie kostkę. W poziomie model odtwarza jej ruch w przód i w tył. W pionie zaniża wysokość, na którą unosi się kostka. |
| [5. Wyniki dla trzech osób](05_parametry.csv) | Jeden wiersz odpowiada jednej osobie. Kolumna `RMSE_cm` podaje typowy błąd jednej współrzędnej. Wynosi on kolejno 4,36 cm, 4,59 cm i 4,75 cm. |

**Wniosek do powiedzenia.** W tych trzech próbach model odtwarza rytm chodu z różnicą poniżej 0,03 Hz. Gorzej wypada opis kolana. U trzeciej osoby zmierzone zgięcie sięgało 60°, a dopasowany model osiągał około 5°.
