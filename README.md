# Frapol OnyX Pride 400 → Home Assistant (ESPHome + Modbus RTU)

Sterowanie trybami i odczyt parametrów rekuperatora Frapol OnyX Pride 400
(sterownik Frapol SMART = Plum ecoVENT) przez Modbus RTU na porcie **COM3 ISO**.

## Sprzęt
- ESP32-S3 DevKitC-1 (N16R8)
- Moduł MAX3485 TTL↔RS485 (automatyczny kierunek, 3,3 V)
- Mean Well HDR-30-24 + przetwornica step-down 24 V → 5 V (min. 1 A)
- Czujnik DS18B20 + rezystor 4,7 kΩ
- Zabezpieczenie 230 V: C2 (lub T1A–T2A), obwód za RCD 30 mA

## Połączenia
| Od | Do |
|---|---|
| Przetwornica OUT+ / OUT− | ESP 5V / GND |
| ESP 3V3 / GND | MAX3485 VCC / GND |
| ESP GPIO17 | MAX3485 TXD |
| ESP GPIO18 | MAX3485 RXD |
| MAX3485 A / B / GND | COM3 ISO D+ / D− / GND (pin +5V zostaje wolny) |
| ESP 3V3 / GPIO4 / GND | DS18B20 VDD / DQ / GND (4,7 kΩ DQ↔VDD) |

![Schemat połączeń](docs/schemat.svg)

Złącze COM3 ISO na płycie ma 4 piny, w kolejności z nadruku: **GND, D−, D+, +5V**. Pin +5V to izolowane zasilanie portu – nie podłączaj go.
Wcześniej do COM3 ISO był podłączony moduł „CORE v1.0” (niebieski, na szynie DIN). Trzeba go odłączyć, bo dwa urządzenia nadrzędne na jednej magistrali sobie przeszkadzają. Rekuperator działa bez niego normalnie.

Panel Basic zostaje na zacisku PANEL bez zmian. Brak komunikacji → zamień TXD/RXD, potem A/B.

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

Konfiguracja: [`esphome/rekuperator.yaml`](esphome/rekuperator.yaml) · Schemat: [`docs/schemat.svg`](docs/schemat.svg)

## Karta w Home Assistant
![Podgląd karty](docs/podglad-karty.png)

1. Skopiuj [`ha/rekuperator.svg`](ha/rekuperator.svg) i [`ha/rekuperator-bypass.svg`](ha/rekuperator-bypass.svg) (nakładka pokazywana przy otwartym bypassie) do `/config/www/` w Home Assistant.
2. Na dashboardzie wybierz Dodaj kartę → Ręcznie i wklej [`ha/karta-rekuperator.yaml`](ha/karta-rekuperator.yaml).
3. Porównaj ID encji z listą w Ustawienia → Urządzenia → Rekuperator.

Kliknięcie trybu otwiera okno zmiany. Kliknięcie ikony w dolnym pasku przełącza tryb specjalny. Otwarty bypass jest podświetlony na niebiesko, zamknięty jest szary, a przepustnica jest ustawiona w poprzek kanału ([podgląd](docs/podglad-karty-bypass-zamkniety.png)). Czerwone komunikaty (awaria, filtry, oszronienie) pojawiają się tylko wtedy, gdy alarm jest aktywny.
