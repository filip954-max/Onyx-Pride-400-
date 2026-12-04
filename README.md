# Frapol OnyX Pride 400 → Home Assistant (ESPHome + Modbus RTU)

Sterowanie trybami i odczyt parametrów rekuperatora Frapol OnyX Pride 400
(sterownik Frapol SMART = Plum ecoVENT) przez Modbus RTU na porcie **COM3 ISO**.

## Sprzęt
- ESP32-S3 DevKitC-1 (N16R8)
- Moduł TTL485-V2.0 (MAX3485, TTL↔RS485, automatyczny kierunek, zasilany 3,3 V)
- Mean Well HDR-30-24 + przetwornica step-down LM2596S (ADJ) 24 V → 5 V
- Czujnik DS18B20 + rezystor 4,7 kΩ
- Zabezpieczenie 230 V: C2 (lub T1A–T2A), obwód za RCD 30 mA

## Połączenia
| Od | Do | Kolor przewodu |
|---|---|---|
| HDR-30-24 +V / −V | Przetwornica IN+ / IN− | biały / brązowy |
| Przetwornica OUT+ / OUT− | ESP 5V / GND | fioletowy / szary |
| ESP 3V3 | TTL485 VCC | pomarańczowy |
| ESP GND | TTL485 GND | niebieski |
| ESP GPIO17 (TX) | TTL485 **RXD** | zielony |
| ESP GPIO18 (RX) | TTL485 **TXD** | żółty |
| TTL485 D+/A / D−/B | COM3 ISO D+ / D− | skrętka: niebieski / biały |
| TTL485 GND | COM3 ISO GND (pin +5V zostaje wolny) | brązowy |
| ESP 3V3 / GPIO4 / GND | DS18B20 VDD / DQ / GND (4,7 kΩ DQ↔VDD) | czerwony / żółty / czarny |

Moduł TTL485-V2.0 opisuje piny od swojej strony: jego TXD to wyjście, więc idzie do RX w ESP, a RXD idzie do TX w ESP.
Zworka 120_S (terminator 120 Ω) zostaje wyłączona.

![Schemat połączeń](docs/schemat.svg)

Złącze COM3 ISO na płycie ma 4 piny, w kolejności z nadruku: **GND, D−, D+, +5V**. Pin +5V to izolowane zasilanie portu – nie podłączaj go.
Wcześniej do COM3 ISO był podłączony moduł „CORE v1.0” (niebieski, na szynie DIN). Trzeba go odłączyć, bo dwa urządzenia nadrzędne na jednej magistrali sobie przeszkadzają. Rekuperator działa bez niego normalnie.

Panel Basic zostaje na zacisku PANEL bez zmian. Brak komunikacji → najpierw zamień A/B, potem TXD/RXD.

## Konfiguracja sterownika
Menu instalatora → Ustawienia Modbus: Aktywowanie = Tak, Edycja parametrów = Tak,
Sterowanie rekuperatorem = Tak, adres 1, 19200 bps, parzystość brak, 2 bity stopu (8N2). Wymagany soft S003.96+ (sprawdź w Informacje).

## Uwagi
- Mapa rejestrów pochodzi z tabeli Modbus Plum ecoVENT MIDI (S003.08+) — **zweryfikuj odczyty z panelem przed zapisem**.
- Skala temperatur (×0,1 lub ×1) do potwierdzenia.
- Nie zmieniaj trybów zbyt często z automatyzacji (zapis do pamięci sterownika).

## Skaner rejestrów
[`esphome/skaner-rejestrow.yaml`](esphome/skaner-rejestrow.yaml) to tymczasowy firmware, który tylko odczytuje rejestry holding 0–299, niczego nie zapisuje.
Po starcie wypisuje w logu każdy rejestr (`REG  17 =     1 | s16      1 | 0x0001`), a potem tylko te, które się zmieniły.
Zmień coś na panelu i sprawdź, który rejestr zareagował. Po zakończeniu wgraj z powrotem `rekuperator.yaml`.

## Obudowa (druk 3D)
![Układ elementów](docs/obudowa-uklad.png)
![Obudowa złożona](docs/obudowa-zlozona.png)

Model jest w pliku [`obudowa/obudowa.scad`](obudowa/obudowa.scad) (OpenSCAD, parametryczny). Gotowe pliki do druku to [`obudowa.stl`](obudowa/obudowa.stl) i [`pokrywa.stl`](obudowa/pokrywa.stl).
Wymiary zewnętrzne to 135 × 90 × 45 mm. Obudowę montuje się na ścianie, z przepustami kablowymi na dole.

**Układ elementów:**
- Antena ESP jest w pustym górnym rogu, z dala od przetwornicy i przewodów.
- Każdy moduł jest tuż nad swoim przepustem, więc przewody są krótkie i się nie krzyżują.
- Wyjście przetwornicy jest pod pinami 5V/GND ESP (koniec z USB).
- Złącze TTL modułu RS485 jest pod GPIO17/18.
- Przepust 1-Wire jest pod GPIO4 i 3V3.
- Gniazdo USB-C jest dostępne przez otwór w prawej ścianie.

**Montaż:**
- **LM2596S i TTL485:** przykręcane wkrętami M3 do dystansów.
- **ESP32-S3:** leży na dwóch podpórkach z prowadnicami, a dwa kołki w pokrywie dociskają go od góry (na gniazdach USB i na puszce modułu). Pod płytką jest 22 mm miejsca na wtyki dupont.
- **Zasilacz 230 V (HDR-30-24):** zostaje poza obudową, na szynie DIN. W środku jest tylko niskie napięcie.

**Potrzebne elementy:**
- 3 × dławik PG7 (kabel 3–6,5 mm),
- 4 × wkręt M3×10 do pokrywy,
- 6 × wkręt M3×6 do modułów,
- 2 × wkręt do ściany Ø 3,5–4 mm z łbem stożkowym.

**Druk:** PETG lub PLA, warstwa 0,2 mm, 3 obrysy, 20 % wypełnienia, bez podpór. Pokrywę drukuj napisem do stołu.

Przed drukiem zmierz swoje płytki suwmiarką i popraw wymiary na początku pliku `.scad`. Dotyczy to długości ESP (`esp_L`: klon 69 mm, oryginał ok. 63 mm), wymiarów i otworów modułów (`tt_*`, `lm_*`) oraz `esp_z`. Potem wyeksportuj nowe STL:
```
openscad -D 'czesc="obudowa"' -o obudowa.stl obudowa.scad
openscad -D 'czesc="pokrywa"' -o pokrywa.stl obudowa.scad
```

Konfiguracja: [`esphome/rekuperator.yaml`](esphome/rekuperator.yaml) · Schemat: [`docs/schemat.svg`](docs/schemat.svg)

## Karta w Home Assistant
![Podgląd karty](docs/podglad-karty.png)

1. Skopiuj [`ha/rekuperator.svg`](ha/rekuperator.svg) i [`ha/rekuperator-bypass.svg`](ha/rekuperator-bypass.svg) (nakładka pokazywana przy otwartym bypassie) do `/config/www/` w Home Assistant. Jeśli folderu `www` wcześniej nie było, zrestartuj HA.
2. Na dashboardzie wybierz Dodaj kartę → Ręcznie i wklej [`ha/karta-rekuperator.yaml`](ha/karta-rekuperator.yaml).
3. Porównaj ID encji z listą w Ustawienia → Urządzenia → Rekuperator (w karcie jest prefiks `garaz_dom_rekuperator_`).

Kliknięcie trybu pracy, odzysku ciepła albo temperatury zadanej otwiera okno zmiany. Ikony w dolnym pasku włączają i wyłączają tryby czasowe Wietrzenie, Wyjście i Party (aktywny ma żółtą ikonę). Otwarty bypass jest podświetlony na niebiesko ([podgląd](docs/podglad-karty-bypass-otwarty.png)), zamknięty jest szary, a przepustnica stoi wtedy w poprzek kanału. Czerwone etykiety alarmów (przegląd serwisowy, filtr zabrudzony, oszronienie) pojawiają się tylko wtedy, gdy alarm jest aktywny. Napisy skalują się z szerokością ekranu, więc karta jest czytelna także na telefonie.

### Historia i eksport danych
[`ha/karta-historia.yaml`](ha/karta-historia.yaml) to karta z linkami 24 h / 7 dni / 30 dni dla grup encji (temperatury i sprawność, wentylatory, tryby i bypass, alarmy, wszystko razem). Link otwiera stronę Historia z wybranymi encjami. Plik CSV pobierzesz z menu ⋮ → „Pobierz dane”. HA domyślnie przechowuje historię 10 dni (`recorder: purge_keep_days`).
