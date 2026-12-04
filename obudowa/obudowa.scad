// Obudowa sterownika ESP32-S3 do rekuperatora Frapol OnyX Pride 400
// Elementy: ESP32-S3-DevKitC-1 (N16R8), moduł TTL485-V2.0 (MAX3485), przetwornica LM2596S.
// Zasilacz 230 V (HDR-30-24) zostaje POZA obudową – w środku jest tylko niskie napięcie.
//
// Plik jest parametryczny: zmierz swoje płytki suwmiarką i popraw wymiary w sekcjach poniżej.
// Eksport:  openscad -D 'czesc="obudowa"' -o obudowa.stl obudowa.scad
//           openscad -D 'czesc="pokrywa"' -o pokrywa.stl obudowa.scad
//
// Układ (widok od frontu, obudowa na ścianie, przepusty kablowe na dole):
//
//   +-----------------------------------------------------------+
//   |  STREFA ANTENY (pusta)   [ ESP32-S3  antena<      USB>  ]=|  <- wycięcie USB-C
//   |                                                           |
//   |  [ TTL485 ]                         [ LM2596S ]   ||||    |  <- wentylacja
//   +-----(RS485)-----------(1-Wire)----------(24 V)------------+
//
// Uzasadnienie układu:
//  * antena ESP w pustym rogu, z dala od przetwornicy impulsowej i od przewodów,
//  * każdy moduł tuż nad swoim przepustem – krótkie przewody, brak krzyżowania,
//  * piny 5V/GND ESP są przy końcu USB, czyli nad wyjściem przetwornicy,
//  * piny GPIO17/18 są w połowie ESP, czyli nad złączem TTL modułu RS485,
//  * GPIO4 i 3V3 (DS18B20) są przy końcu antenowym, czyli nad przepustem 1-Wire,
//  * przetwornica przy szczelinach wentylacyjnych (ciepło ucieka do góry).

/* [Co wygenerować] */
czesc = "podglad"; // [podglad, obudowa, pokrywa, uklad, zlozona]

/* [Wnętrze obudowy] */
L = 130;        // długość wnętrza (oś X)
W = 85;         // wysokość wnętrza na ścianie (oś Y)
H = 40;         // głębokość wnętrza (oś Z)
sc = 2.4;       // grubość ścian
dno = 2.4;      // grubość dna
r_nar = 4;      // promień zaokrąglenia naroży

/* [Pokrywa] */
pok_t = 2.4;    // grubość pokrywy
kolnierz_h = 3; // wysokość kołnierza wchodzącego w obudowę
kolnierz_t = 1.6;
luz = 0.3;      // luz pasowania

/* [Słupki i śruby pokrywy] */
slupek_d = 7.5;
slupek_off = 4.5;   // odległość osi słupka od ścian wewnętrznych
otw_wkret = 2.6;    // M3 wkręt samogwintujący; 4.0 dla wkładek wtapianych M3
otw_pokrywa = 3.4;  // otwór przelotowy w pokrywie
leb_d = 6.2;        // średnica łba (fazowanie)

/* [Przepusty kablowe PG7 (dolna ściana)] */
pg_d = 12.6;
pg_z = 16;          // wysokość osi przepustu nad dnem
pg_x = [22, 66, 97];
pg_opis = ["RS485", "1-WIRE", "24V DC"];

/* [ESP32-S3-DevKitC-1] */
esp_L = 69;         // klon N16R8 z 2× USB-C: 69 mm; oryginał Espressif: ok. 63 mm
esp_W = 26;
esp_z = 22;         // wysokość spodu PCB nad dnem (miejsce na wtyki dupont od spodu)
pcb_t = 1.6;
esp_y = 48;
esp_x = L - 2.5 - esp_L;  // koniec z USB 2,5 mm od prawej ściany
esp_podp = 2.5;     // głębokość podpórek pod końcami PCB
usb_h_gn = 3.3;     // wysokość gniazd USB-C nad PCB
usb_okno = [26, 10];// wycięcie w ścianie (szer. Y, wys. Z)
ekran_z = 3.2;      // wysokość puszki modułu WROOM nad PCB
ekran_x = 15;       // odległość środka puszki od końca antenowego

/* [LM2596S] */
lm_L = 43; lm_W = 21;
lm_x = 75; lm_y = 10;
// otwory po obróceniu: wejście (IN) z lewej, wyjście (OUT) z prawej – pod pinami 5V/GND ESP
lm_otw = [[36.7, 2.1], [7.2, 18.9]];
lm_h = 14;          // wysokość z elementami (do podglądu)

/* [TTL485-V2.0] */
tt_L = 53; tt_W = 21;
tt_x = 8; tt_y = 10;
// zaciski śrubowe RS485 z lewej (nad przepustem), listwa TTL z prawej
tt_otw = [[16.8, 2.8], [16.8, 18.4], [48.6, 2.8], [48.6, 18.4]];

/* [Dystanse pod moduły] */
dyst_h = 5;
dyst_d = 6;
dyst_otw = 2.6;     // M3 wkręt samogwintujący

/* [Mocowanie do ściany (otwory w dnie)] */
sciana_otw = [[14, 48], [68, 22]];
sciana_d = 4.5;

/* [Wentylacja] */
went_x = [108, 118]; // zakres szczelin w dolnej i górnej ścianie

$fn = 48;
e = 0.01;

// ---------------------------------------------------------------- pomocnicze
module zaokr_prost(x, y, z, r) {
    hull() for (i = [r, x - r], j = [r, y - r]) translate([i, j, 0]) cylinder(r = r, h = z);
}
module slupki_poz() {
    for (i = [slupek_off, L - slupek_off], j = [slupek_off, W - slupek_off]) translate([i, j, 0]) children();
}

// ---------------------------------------------------------------- obudowa
module obudowa() {
    difference() {
        union() {
            difference() {
                translate([-sc, -sc, -dno]) zaokr_prost(L + 2*sc, W + 2*sc, H + dno, r_nar);
                translate([0, 0, 0]) zaokr_prost(L, W, H + 1, max(r_nar - sc, 0.6));
            }
            // słupki pokrywy
            slupki_poz() cylinder(d = slupek_d, h = H);
            // dystanse modułów
            for (p = lm_otw) translate([lm_x + p[0], lm_y + p[1], 0]) cylinder(d = dyst_d, h = dyst_h);
            for (p = tt_otw) translate([tt_x + p[0], tt_y + p[1], 0]) cylinder(d = dyst_d, h = dyst_h);
            esp_uchwyt();
        }
        // otwory w słupkach i dystansach
        slupki_poz() translate([0, 0, 4]) cylinder(d = otw_wkret, h = H);
        for (p = lm_otw) translate([lm_x + p[0], lm_y + p[1], 1]) cylinder(d = dyst_otw, h = dyst_h + 1);
        for (p = tt_otw) translate([tt_x + p[0], tt_y + p[1], 1]) cylinder(d = dyst_otw, h = dyst_h + 1);
        // przepusty PG7 + opisy
        for (i = [0 : len(pg_x) - 1]) {
            translate([pg_x[i], -sc - 1, pg_z]) rotate([-90, 0, 0]) cylinder(d = pg_d, h = sc + 2);
            translate([pg_x[i], -sc + 0.6, pg_z - pg_d/2 - 3.2])
                rotate([90, 0, 0]) linear_extrude(1)
                    text(pg_opis[i], size = 3.6, halign = "center", valign = "top", font = "Liberation Sans:style=Bold");
        }
        // wycięcie USB-C w prawej ścianie
        translate([L - 1, esp_y + esp_W/2 - usb_okno[0]/2, esp_z + pcb_t + usb_h_gn/2 - usb_okno[1]/2])
            cube([sc + 2, usb_okno[0], usb_okno[1]]);
        // szczeliny wentylacyjne: dolna i górna ściana nad przetwornicą
        for (x = [went_x[0] : 3.2 : went_x[1]]) {
            translate([x, -sc - 1, 4]) cube([1.6, sc + 2, 24]);
            translate([x, W - 1, 6]) cube([1.6, sc + 2, 26]);
        }
        // otwory do ściany z fazowaniem pod łeb stożkowy
        for (p = sciana_otw) translate([p[0], p[1], -dno - 1]) {
            cylinder(d = sciana_d, h = dno + 2);
            translate([0, 0, dno + 1 - 2.2]) cylinder(d1 = sciana_d, d2 = sciana_d + 4.4, h = 2.2 + e);
        }
        // oznaczenie strefy anteny na dnie (grawer 0,6 mm)
        translate([esp_x / 2, esp_y + esp_W/2 + 8, -0.6]) linear_extrude(1)
            text("ANTENA", size = 5, halign = "center", font = "Liberation Sans:style=Bold");
        translate([esp_x / 2, esp_y + esp_W/2 + 1, -0.6]) linear_extrude(1)
            text("nic tu nie montuj", size = 3.2, halign = "center", font = "Liberation Sans");
    }
}

// podpórki ESP: oba końce PCB leżą na półkach, boki prowadzą płytkę,
// z przodu (koniec antenowy) ogranicznik; od góry płytkę dociskają kołki pokrywy
module esp_uchwyt() {
    for (k = [0, 1]) {
        x0 = k == 0 ? esp_x : esp_x + esp_L - esp_podp;
        // półka pod PCB
        translate([x0, esp_y - 1.6, 0]) cube([esp_podp, esp_W + 3.2, esp_z]);
        // prowadnice boczne
        for (y = [esp_y - 1.6 - luz, esp_y + esp_W + luz])
            translate([x0, y, 0]) cube([esp_podp, 1.6, esp_z + pcb_t + 1.2]);
    }
    // ogranicznik końca antenowego (do wysokości wierzchu PCB)
    translate([esp_x - 1.6 - luz, esp_y + esp_W/2 - 7, 0]) cube([1.6, 14, esp_z + pcb_t]);
}

// ---------------------------------------------------------------- pokrywa
module pokrywa() {
    difference() {
        union() {
            translate([-sc, -sc, 0]) zaokr_prost(L + 2*sc, W + 2*sc, pok_t, r_nar);
            // kołnierz
            translate([0, 0, -kolnierz_h]) difference() {
                translate([luz, luz, 0]) zaokr_prost(L - 2*luz, W - 2*luz, kolnierz_h + e, max(r_nar - sc, 0.6));
                translate([luz + kolnierz_t, luz + kolnierz_t, -1])
                    cube([L - 2*luz - 2*kolnierz_t, W - 2*luz - 2*kolnierz_t, kolnierz_h + 2]);
            }
            // docisk ESP: na gniazdach USB-C i na puszce modułu
            translate([esp_x + esp_L - 5.5, esp_y + esp_W/2 - 11, -(H - (esp_z + pcb_t + usb_h_gn + luz))])
                cube([4, 22, H - (esp_z + pcb_t + usb_h_gn + luz) + e]);
            translate([esp_x + ekran_x - 3, esp_y + esp_W/2 - 6, -(H - (esp_z + pcb_t + ekran_z + luz))])
                cube([6, 12, H - (esp_z + pcb_t + ekran_z + luz) + e]);
        }
        // wycięcia kołnierza wokół słupków
        slupki_poz() translate([0, 0, -kolnierz_h - 1]) cylinder(d = slupek_d + 1.2, h = kolnierz_h + 1);
        // otwory na śruby z fazą
        slupki_poz() {
            translate([0, 0, -kolnierz_h - 1]) cylinder(d = otw_pokrywa, h = pok_t + kolnierz_h + 2);
            translate([0, 0, pok_t - 1.6]) cylinder(d1 = otw_pokrywa, d2 = leb_d, h = 1.6 + e);
        }
        // szczeliny wentylacyjne nad przetwornicą
        for (x = [lm_x + 6 : 4 : lm_x + lm_L - 6]) translate([x, lm_y + 3, -1]) cube([2, lm_W - 6, pok_t + 2]);
        // napis
        translate([42, W - 24, pok_t - 0.6]) linear_extrude(1)
            text("REKUPERATOR", size = 6, halign = "center", font = "Liberation Sans:style=Bold");
        translate([42, W - 33, pok_t - 0.6]) linear_extrude(1)
            text("ESP32 · Modbus", size = 4, halign = "center", font = "Liberation Sans");
    }
}

// ---------------------------------------------------------------- podgląd płytek
module plytki() {
    // LM2596S
    color("#1f4fa8") translate([lm_x, lm_y, dyst_h]) cube([lm_L, lm_W, 1.6]);
    color("#222") translate([lm_x + 12, lm_y + 4, dyst_h + 1.6]) cube([12, 12, 7]);
    color("#bbb") translate([lm_x + 5, lm_y + 10, dyst_h + 1.6]) cylinder(d = 8, h = 10);
    color("#bbb") translate([lm_x + 38, lm_y + 10, dyst_h + 1.6]) cylinder(d = 8, h = 10);
    // TTL485-V2.0
    color("#c62828") translate([tt_x, tt_y, dyst_h]) cube([tt_L, tt_W, 1.6]);
    color("#1565c0") translate([tt_x + 1, tt_y + 2, dyst_h + 1.6]) cube([8, 17, 10]);
    color("#111") translate([tt_x + tt_L - 5, tt_y + 5.5, dyst_h + 1.6]) cube([2.5, 10, 9]);
    // ESP32-S3
    color("#111") translate([esp_x, esp_y, esp_z]) cube([esp_L, esp_W, pcb_t]);
    color("#999") translate([esp_x + 6, esp_y + 4, esp_z + pcb_t]) cube([18, 18, ekran_z]);
    color("#2e7d32") translate([esp_x - 0.5, esp_y + 4, esp_z + pcb_t]) cube([6, 18, 0.9]);
    color("#ccc") for (dy = [-7, 7]) translate([esp_x + esp_L - 7.3, esp_y + esp_W/2 + dy - 4.5, esp_z + pcb_t]) cube([7.5, 9, usb_h_gn]);
    // listwy pinów (w dół)
    color("#333") for (y = [esp_y + 0.3, esp_y + esp_W - 2.8]) translate([esp_x + 6, y, esp_z - 8.5]) cube([56, 2.5, 8.5]);
    // przepusty PG7
    color("#444") for (x = pg_x) translate([x, -sc, pg_z]) rotate([90, 0, 0]) cylinder(d = 15, h = 12);
}

// ---------------------------------------------------------------- wybór
if (czesc == "obudowa") obudowa();
else if (czesc == "pokrywa") rotate([180, 0, 0]) pokrywa();   // do druku: wierzch na stole
else if (czesc == "uklad") { color("#e0e0e0") obudowa(); plytki(); }
else if (czesc == "zlozona") { color("#e0e0e0") obudowa(); color("#cfd8dc") translate([0, 0, H]) pokrywa(); }
else {
    color("#e0e0e0") obudowa();
    plytki();
    %translate([0, 0, H + 25]) pokrywa();
}
