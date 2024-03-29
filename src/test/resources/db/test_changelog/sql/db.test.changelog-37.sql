
-- ========= TRP ORDER EXTRA PAGES ==================================================================================
INSERT INTO enm_typ_wal_faktury (nazwa) VALUES
('PLN'),
('w-p/wal-PLN'),
('w-p/wal-wal'),
('waluta');

INSERT INTO enm_nasz_bank_konto (nazwa) VALUES
('Citi');

-- TEST CUSTOMERS FOR EXTRA PAGES ----------------------
INSERT INTO kontrahent (nazwa_skrocona,vat_nr) VALUES
('Stefaniak s.j.','PL7897894545'),
('Stefania Głąba i mąż','PL1112225533'),
('CosmosTRANS S.A.','DE89895255'),
('Micha & Wspólnicy Szybcy','PL8885556622'),
('MTB Frenzy Ltd.','FR55522255668');

INSERT INTO klient (id, klient_pl_zagr, data_wal_transp, data_wal_zwyk) VALUES
(1,'PL','OBOW. dzień ZAŁAD.','OBOW. dzień SPRZED.'),
(2,'PL','OBOW. dzień ROZŁAD.','OBOW. dzień WYSTAW.'),
(3,'foreign','OBOW. dzień WYSTAW.','OBOW. dzień WYSTAW.'),
(4,'PL','OBOW. dzień ROZŁAD.','OBOW. dzień WYSTAW.'),
(5,'foreign','OBOW. dzień WYSTAW.','OBOW. dzień SPRZED.');


-- RELATION TABLE FOR EXTRA PAGES ----------------------
INSERT INTO dictionary_ordertrp_extra_page (dictionary_text_id,customer_id,formprint_field_ingredient_id) VALUES
(48,2,12),
(49,3,13),
(50,3,14),
(51,1,12);


-- ========= FORM FIELD INGREDIENTS =================================================================================
-- FORM FIELD INGREDIENT (family of optional texts in this place)
INSERT INTO dictionary_enm_formprint_field_ingredient (formprint_field_id,name) VALUES
(12, 'klient czystość naczepy'),
(12, 'klient edscha'),
(13, 'neutralizacja'),
(16, 'poi edscha'),
(16, 'poi neutralny'),
(16, 'POI załadunek górą'),
(12, 'załadunek terminowy');


-- ========= TEST VARIABLE TEXTS =====================================================================================
INSERT INTO dictionary_text (text_pl,text_en) VALUES
('UWAGA: przed wjazdem na załadunek kierowca ma obowiązek sprawdzenia czystości i szczelności naczepy - samochód brudny, z insektami, mokrą podłogą nie zostanie załadowany.
Samochód czysty, szczelny, bez obcych zapachów, nie po przewozie wyr gumowych . Kier'
,'NOTE: before entering the loading area, the driver is obliged to check the cleanliness and tightness of the trailer - a dirty car, with insects or a wet floor will not be loaded.
The car is clean, tight, free of foreign odors, and has not been transporte'),

('!! BARDZO WAZNE !!
Proszę się upewnić że w CMR jest wpisane: skorki Grube / pancerniki wąskie łuskowate.
Nie może być wpisane RECYKLING albo WASTE OF GOOD PIZZA!!!

Wymagana naczepa czysta, sucha, szczelna, bez obcych zapachów, pasy mocujące, pełny strój'
,'!! VERY IMPORTANT !!
Please make sure that the following information is entered in the CMR: thick earwigs / narrow scaly armadillos.
RECYCLING or WASTE OF GOOD PIZZA cannot be entered!!!

Required trailer: clean, dry, tight, free of foreign odors, fas'),

('>> Na załadunku kierowca podaje nazwę naszej firmy, po czym podaje nr załadunku. << PRZESTRZEGAĆ GODZIN PODSTAWIENIA POD ZAŁADUNEK I ROZŁADUNEK!!! WYSOKOŚĆ NACZEPY MIN. 2,70 m z boku POD BELKĄ i PODNOSZONY DACH - WARUNEK KONIECZNY. Wymagane 16 pasów. >> B'
,'>> During loading, the driver gives the name of our company and then gives the loading number. << OBSERVE THE HOURS OF AVAILABILITY FOR LOADING AND UNLOADING!!! HEIGHT OF SEMI-TRAILER MIN. 2.70 m on the side UNDER THE BEAM and LIFTING ROOF - A NECESSARY C'),

('dach EDSCHA - zsuwany '
,'EDSCHA roof - retractable'),



('Ważne jest, aby dbać o pacjenta, być za pacjentem, ale stanie się to w takim czasie, w którym jest dużo pracy i bólu. Wracając do najdrobniejszych szczegółów, nikt nie powinien wykonywać żadnej pracy, jeśli nie czerpie z niej jakiejś korzyści. Nie gniewaj'
,'It is important to take care of the patient, to be followed by the patient, but it will happen at such a time that there is a lot of work and pain. For to come to the smallest detail, no one should practice any kind of work unless he derives some benefit '),

('na jakąkolwiek pracę, chyba że można z niej uzyskać jakąś korzyść. Nie gniewaj się na ból w naganie w przyjemności chce być o włos od bólu w nadziei, że nie będzie hodowli. Chyba, że ​​są ślepi'
,'on any work except that some advantage may be obtained from it. Do not be angry with the pain in the reprimand in the pleasure he wants to be a hair from the pain in the hope that there is no breeding. Unless they are blind'),

('pracy, z tą różnicą, że część z niej może odnieść korzyść. Duis aute irure ból w repr'
,'of labor, except that some of it may benefit. Duis aute irure pain in the repr'),

('będzie zrobione, edukacja będzie kontynuowana, ale stanie się to w takim momencie, że dla innych będzie to trudne i bolesne'
,'it will be done, the education will be pursued, but it will happen at such a time that it will be difficult and painful for others'),


('>> WYMAGANE 5 DESEK NA PRZĘSŁO ORAZ 3 STOP BARY! ZLECENIOBIORCA PO ZAŁADUNKU MA OBOWIĄZEK UDZIELIĆ INFORMACJI O POŁOZENIU AUTA 2 RAZY DZIENIE - RANO DO 9:00 ORAZ PO POŁUDNIU DO 14:00.
WYMAGANA NACZEPA SUCHA, SZCZELNA, BEZ OBCYCH ZAPACHÓW, PEŁNE ODESKOWAN'
,'>> 5 BOARDS PER SPAN AND 3 STOP BARS REQUIRED! AFTER LOADING, THE CONTRACTOR IS REQUIRED TO PROVIDE INFORMATION ABOUT THE LOCATION OF THE CAR 2 TIMES A DAY - IN THE MORNING UNTIL 9:00 AM AND IN THE AFTERNOON UNTIL 2:00 PM.
REQUIRED TRAILER DRY, TIGHT, WI'),

('NIEPRZEKRACZALNY TERMIN DOSTAWY!'
,'FIX TERMIN OF DELIVERY!
ALWAYS REPORT IN LOADING PLACE AS RUDNICCY-MAGETRA !!!
In CMR 16. write RUDNICCY-MAGETRA as a main haulier.
After annulation by a Carrier, 100€ will be invoiced to you for searching another truck.'),

('ZAWSZE ZGŁASZAJ SIĘ W MIEJSCU ZAŁADUNKU JAKO RUDNICCY-MAGETRA !!!'
,'During loading, the driver is obliged to pay attention to the proper securing of the goods in order to avoid possible later complaints. PLEASE COUNT THE GOODS ACCURATELY!!!!!! If during unloading it turns out that the goods or their packaging are damaged,'),


('ZAŁADUNEK TERMINOWY!!'
,'LOADING DATE AND TIME MUST BE KEPT!!'),

('ZAWSZE ZGŁASZAJ SIĘ W MIEJSCU ZAŁADUNKU JAKO RUDNICCY-MAGETRA!!!
W CMR 16. jako główny przewoźnik wpisz RUDNICCY-MAGETRA. Po anulowaniu przez Przewoźnika, za przeszukanie innej ciężarówki zostanie Ci zafakturowana kwota 100€.
NAPRAW TERMIN!'
,'ALWAYS REPORT IN LOADING PLACE AS RUDNICCY-MAGETRA !!!
In CMR 16. write RUDNICCY-MAGETRA as a main haulier. After annulation by a Carrier, 100€ will be invoiced to you for searching another truck.
FIX TERMIN !'),

('Brak możliwości doładowania innego towaru.
Kierowca ma obowiązek kontrolować podczas załadunku ( albo tuż po nim) ilość i stan załadowanego towaru. Wszelkie braki, uszkodzenia towaru lub ich opakowania koniecznie należy zgłosić zanim kierowca wyjedzie z f'
,'It is not possible to top up other goods.
The driver is obliged to check the quantity and condition of the loaded goods during loading (or immediately after it). Any shortages or damage to the goods or their packaging must be reported before the driver l'),

('Celem należytego zabezpieczenia przesyłek w czasie przewozu, wymagane jest aby każdy pojazd był
wyposażony w co najmniej:
· 8 pasów transportowych
· 16 podkładek zabezpieczających (kątowników)
· 3 belki rozporowe
· 1 klin pod koła'
,'In order to properly secure shipments during transport, it is required that each vehicle is
equipped with at least:
· 8 transport belts
· 16 securing washers (angles)
· 3 expansion beams
· 1 wheel chock'),

('Do faktury koniecznie dołączyć podbite oryginały CMR + Lieferschein. Brak obu dokumentów z każdego miejsca rozładunku spowoduje brak zapłaty za transport.Pojazd musi być wyposażony w minimum 4 belki rozporowe.Kierowca musi być obecny podczas załadunku. Po'
,'It is necessary to attach the stamped originals of CMR + Lieferschein to the invoice. Lack of both documents from each unloading place will result in non-payment for transport. The vehicle must be equipped with at least 4 spreader beams. The driver must b'),

('Shippeo => GPS

UWAGA: przed wjazdem na załadunek kierowca ma obowiązek sprawdzenia czystości i szczelności naczepy - samochód brudny, z insektami, mokrą podłogą nie zostanie załadowany.'
,'Shippeo => GPS

ATTENTION: before entering the loading area, the driver is obliged to check the cleanliness and tightness of the trailer - a dirty car, with insects or a wet floor will not be loaded.'),

('AUTO PROSZĘ PRAKOWAĆ TYLKO NA PARKINGACH DOBRZE OSWIETLONYCH, BEZPIECZNYCH JEŚLI SIĘ UDA NA STRZEŻONYCH  - TOWAR TO BUTY - DZIĘKUJĘ. Płacimy według tabeli A - dziękuję.'
,'PLEASE PARK YOUR CAR ONLY IN WELL-LIGHTED AND SAFE PARKING PARKS IF YOU ARE GUARDED - THE GOODS ARE SHOES - THANK YOU. We pay according to table A - thank you.'),





('Załadunek i rozładunek górą/bok. Ładunek całopojazdowy, waga towaru do 24 ton/ 3 krążki.'
,'Loading and unloading from the top/side. Full truck load, goods weight up to 24 tons/3 discs.'),

('załadunek górą EDSCHA'
,'top loading EDSCHA'),

('woda 33-34 palet, waga 24000 kg, 13,60LDM'
,'water 33-34 pallets, weight 24000 kg, 13.60LDM'),

('towar neutralny, 13,6m zalad/rozlad bok,tyl; potrzebne 15-18 pasow spinajacych. KIEROWCA WINIEN ZA KAZDYM RAZEM WPISYWAC W CMR GODZINY PRZYJAZDU I WYJAZDU NA MIEJSCE ZALADUNKU I
ROZLADUNKU'
,'neutral goods, 13.6 m loading/unloading side, rear; 15-18 fastening belts needed. THE DRIVER SHOULD ENTER THE TIME OF ARRIVAL AND DEPARTURE TO THE LOADING PLACE EACH TIME IN THE CMR
UNLOADING'),

('Neutral na paletach - 24t '
,'Neutral on pallets - 24t'),

('Ładunek: ARTYKUŁY PRZEMYSŁOWE
Ilość: 33 x Europaleta (Wymiary, cm:120x80x180); (Waga, kg:10000)'
,'Cargo: INDUSTRIAL GOODS
Quantity: 33 x Europallet (Dimensions, cm: 120x80x180); (Weight,kg:10000)'),

('dywany, ładowane bokiem. Towar na RUS, odprawa w miejscu załadunku'
,'carpets, loaded sideways. Goods on RUS, clearance at the place of loading'),

('drzwi i ościeżnice na paletach'
,'doors and door frames on pallets'),

('33 pal, 4.800 kg/ bez wymiany palet.'
,'33 pallets, 4,800 kg/without pallet replacement.'),

('30 palet, 15.008 kg,  karma dla zwierząt  BEZ WYMIANY PALET.'
,'30 pallets, 15,008 kg, animal food WITHOUT REPLACEMENT OF PALLETS.'),

('1 skrzynia , (0.86 x 0.69 x 0.59 m), 120 kg, bez wymiany palet.'
,'1 box, (0.86 x 0.69 x 0.59 m), 120 kg, without changing pallets.'),


('FIX TERMIN OF DELIVERY!
ALWAYS REPORT IN LOADING PLACE AS RUDNICCY-MAGETRA !!!
In CMR 16. write RUDNICCY-MAGETRA as a main haulier.
After annulation by a Carrier, 100€ will be invoiced to you for searching another truck.'
,'FIX TERM OF DELIVERY!
ALWAYS REPORT IN LOADING PLACE AS RUDNICCY-MAGETRA!!!
In CMR 16. write RUDNICCY-MAGETRA as a main haulier.
After cancellation by a Carrier, 100€ will be invoked to you for searching another truck.
'),

('Instrukcje dot załadunku: naczepa musi sie otwierać z boku i z góry, wymagane pełne wyposażenie BHP kierowcy oraz naczepa czysta, sucha, szczelna, pasy, maty, narozniki i belka zabezpieczająca. W przypadku jakichkolwiek niezgodności lub zastrzeżeń, obowią'
,'Loading instructions: the trailer must open from the side and top, the driver must have full occupational health and safety equipment and a clean, dry, tight trailer, belts, mats, corners and a safety beam. In the event of any discrepancies or reservation'),

('Kara za nieprzestrzeganie zasad BHP w kwocie 500zł netto'
,'Penalty for non-compliance with health and safety rules in the amount of PLN 500 net'),

('KAŻDY CMR I KAŻDY BON D LIFRAISON MUSI MIEC CZYTELNY PODPIS, DATĘ I PIECZĄTKĘ Z ROZŁADUNKU!!! Bez tego klient nie rozliczy nam transportu.
SAMOCHÓD STANDARD Z PLANDEKĄ O ŁADOWNOŚCI 24T, DŁUGOŚCI 13.60M I WYSOKOŚCI CO NAJMNIEJ 2,75M, ZAŁADUNEK BOCZNY OBUST'
,'EVERY CMR AND EVERY D LIFRAISON VOUCHER MUST HAVE A CLEAR SIGNATURE, DATE AND UNLOADING STAMP!!! Without this, the customer will not bill us for the transport.
STANDARD VEHICLE WITH TARPUS WITH LOAD CAPACITY 24T, 13.60M LENGTH AND AT LEAST 2.75M HEIGHT, '),

('Kierowca musi dokonać neutralizacji dok.
Wymagana naczepa czysta, sucha, szczelna, bez obcych zapachów, pasy mocujące, pełny strój BHP
kierowcy. Każdy brak lub uszkodzenie ładunku/ opakowania musi być niezwłocznie zgłoszone do
spedytora prowadzącego, zan'
,'The driver must neutralize the dock.
Required trailer: clean, dry, tight, free of foreign odors, fastening belts, full health and safety attire
drivers. Any missing or damaged cargo/packaging must be reported immediately to
the leading freight forwarde');



-- RELATION FOR TEST VARIABLE TEXTS -------------------
INSERT INTO dictionary_formprint_text_variable (dictionary_text_id,formprint_field_id,formprint_field_ingredient_id,customer_id) VALUES
(148,10,15,2),
(149,10,null,null),
(150,10,null,1),
(151,10,16,null),

(152,11,null,null),
(153,11,null,null),
(154,11,null,5),
(155,11,null,5),

(156,12,null,null),
(157,12,null,3),
(158,12,null,null),

(159,13,21,null),
(160,13,null,1),
(161,13,null,1),
(162,13,null,1),
(163,13,null,null),
(164,13,null,5),
(165,13,null,null),

(166,15,20,null),
(167,15,18,null),
(168,15,null,null),
(169,15,null,null),
(170,15,19,null),
(171,15,null,null),
(172,15,null,null),
(173,15,null,null),
(174,15,null,null),
(175,15,null,null),
(176,15,null,null),

(177,16,null,4),
(178,16,null,4),
(179,16,null,null),
(180,16,null,5),
(181,16,17,4);


COMMIT;
