# Modelowanie chodu człowieka

Nasz projekt z modelowania matematycznego · Oliwia, Pati i Ziemek

**Na najbliższe konsultacje mamy już wyniki.** Zabieramy folder z czterema wykresami i tabelą. W środku jest też krótka ściąga z tym, co powiedzieć przy każdym obrazku. Wszystko da się obejrzeć bez uruchamiania MATLAB-a. [Otwórz ściągę na spotkanie](projekt/konsultacje/README.md)

## Co właściwie sprawdzamy?

Żeby pokazać obliczenia na żywo, otwórz w MATLAB-ie [konsultacje.m](projekt/konsultacje.m) i kliknij **Run**. Między wykresami przechodzimy dalej klawiszem Enter w Command Window.

Wyobraźmy sobie, że widzimy tylko, gdzie w kolejnych chwilach są kolano i kostka. Czy z ich ruchu da się odgadnąć długości kości udowej i kości piszczelowej, tempo chodu i to, jak noga się zgina? I czy taki prosty model poradzi sobie z nagraniem człowieka?

Najpierw sami ustawiliśmy pięć parametrów i wygenerowaliśmy ruch nogi. Potem daliśmy programowi same położenia stawów. Dla dwóch różnych zestawów odzyskał nasze liczby z dokładnością do zaokrąglenia. Sprawdziliśmy też, co się dzieje, kiedy położenia są trochę niedokładne. Im większy dodawaliśmy szum, tym dalej wyniki odbiegały od zadanych wartości.

## Co wyszło na nagraniach?

Porównaliśmy po dwa cykle ruchu lewej nogi u trzech osób. Model dobrze odtworzył rytm chodu, ale u wszystkich trzech osób zaniżył zgięcie kolana. Najłatwiej pokazać to na dolnym prawym wykresie. U trzeciej osoby kolano zgina się do około **60°**, a w modelu zaledwie do **5°**. [Zobacz porównanie kątów](projekt/konsultacje/03_katy_z_nagran.png)

Na spotkaniu chcemy pokazać właśnie tę różnicę. Po konsultacjach zbierzemy uwagi prowadzącego i na ich podstawie przygotujemy sprawozdanie. Gdyby trzeba było przypomnieć sobie, jak liczyliśmy parametry albo skąd wzięliśmy nagrania, szczegóły są w [notatce dla zespołu](projekt/notatka.md).
