ROLLBACK;
BEGIN;

-- prev table
DELETE FROM dictionary_ordertrp_extra_page;
ALTER SEQUENCE dictionary_ordertrp_extra_page_id_seq RESTART WITH 1;

DELETE FROM dictionary_inv_entry_cost;
ALTER SEQUENCE dictionary_inv_entry_cost_id_seq RESTART WITH 1;

DELETE FROM dictionary_inv_entry_sale;
ALTER SEQUENCE dictionary_inv_entry_sale_id_seq RESTART WITH 1;

DELETE FROM dictionary_inv_entry_category;
ALTER SEQUENCE dictionary_inv_entry_category_id_seq RESTART WITH 1;

DELETE FROM dictionary_formprint_text_variable;
ALTER SEQUENCE dictionary_formprint_text_variable_id_seq RESTART WITH 1;

DELETE FROM dictionary_formprint_text_fixed;
ALTER SEQUENCE dictionary_formprint_text_fixed_id_seq RESTART WITH 1;

DELETE FROM dictionary_text;
ALTER SEQUENCE dictionary_text_id_seq RESTART WITH 1;

DELETE FROM dictionary_enm_formprint_field_ingredient;
ALTER SEQUENCE dictionary_enm_formprint_field_ingredient_id_seq RESTART WITH 1;

DELETE FROM dictionary_enm_formprint_field;
ALTER SEQUENCE dictionary_enm_formprint_field_id_seq RESTART WITH 1;

DELETE FROM dictionary_enm_formprint;
ALTER SEQUENCE dictionary_enm_formprint_id_seq RESTART WITH 1;


-- ========= DICTIONARY ENUMS ========================================================================================
-- FORM AND PRINTOUT TYPE
INSERT INTO dictionary_enm_formprint (name) VALUES
('customer'),
('order-trp'),
('order-trp-from-customer'),
('order-trp-for-carrier'),
('order-trp-confirmation'),
('poi'),
('mail'),
('invoice-sale'),
('invoice-cost'),
('payment-demand');

-- FORMPRINT_FIELD
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES
(4, 'trp-header-company'),
(4, 'trp-header-capital'),
(4, 'trp-header-office-hours'),
(4, 'trp-conditions-for-customer'),
(4, 'trp-conditions-for-carrier'),
(4, 'trp-payment-conditions'),
(10, 'payment-demand-1'),
(10, 'payment-demand-2'),
(10, 'payment-demand-3'),
(3, 'customer-remarks-for-carrier'),
(2, 'trp-remarks-for-our-staff'),
(2, 'trp-remarks-from-customer'),
(2, 'trp-remarks-for-carrier'),
(2, 'trp-remarks-on-confirmaton-for-customer'),
(6, 'poi-cargo-description'),
(6, 'poi-remarks-for-carrier'),
(7, 'mail-title'),
(7, 'mail-content'),
(8, 'invoice-sale-entry'),
(8, 'invoice-sale-entry-multitransport'),
(9, 'invoice-cost-entry');

--  DICTIONARY INVOICE ENTRY CATEGORY
INSERT INTO dictionary_inv_entry_category (name,account_assign,is_sale) VALUES
('transport ładunku','703-2-30',true),
('inne przychody operac.','761-10',true),
('inne','7',true);


-- FORM FIELD INGREDIENT (family of optional texts in this place)
INSERT INTO dictionary_enm_formprint_field_ingredient (formprint_field_id,name) VALUES
(17, 'MAIL_TRP_TEMAT'),
(17, 'MAIL_TRP_TEMAT_ANULACJA'),
(17, 'MAIL_TRP_TEMAT_KOREKTA'),
(18, 'MAIL_OFERTA_TEMAT'),
(18, 'MAIL_OFERTA_TREŚĆ'),
(18, 'MAIL_HELLO'),
(18, 'MAIL_REGARDS'),
(18, 'MAIL_TRP_TREŚĆ_ZLECENIE'),
(18, 'MAIL_TRP_TREŚĆ_ANULACJA'),
(17, 'RODO_SUBJECT'),
(17, 'RODO_MESSAGE'),
(18, '2 strona ogólna'),
(17, '2 strona mg mr'),
(17, '2 strona mg mulda');


-- ========= FIXED TEXTS =========================================================================================
INSERT INTO dictionary_text (text_pl,text_en) VALUES (
'W odpowiedzi na Państwa zamówienie składamy ofertę na organizację transportu określonego poniżej. Brak Państwa odpowiedzi w ciągu 30 min oznaczać będzie akceptację zaproponowanych warunków oraz przyjęcie przez Waszą firmę zobowiązania do zapłaty frachtu oraz ewentualnych innych kosztów realizacji tego transportu.',
'Following your request we hereby offer you organisation of transport specified below. Lack of answer from you within 30 min will mean that you confirm all the conditions and you will bear all costs of this order.');

INSERT INTO dictionary_text (text_pl,text_en) VALUES (
'Warunki płatności oraz realizacji zlecenia:

Samochód może być pozostawiany jedynie na parkingach strzeżonych! Od piątku godz. 24.00 do niedzieli godz. 24.00 i w dni świąteczne - tylko w zamkniętym garażu lub magazynie w przypadku przewozu: papierosów, cygar, alkoholi, leków, kosmetyków, ubrań, butów, wyrobów skórzanych, sprzętu radiowo-telewizyjnego, wideo, komputerów i  wszelkich do nich akcesoriów, kamer, aparatów fotograficznych, elektrycznego sprzętu AGD, zegarków, wyrobów jubilerskich i narzędzi!

Przewoźnik/spedytor ma obowiązek w pełni ubezpieczyć ładunek co do jego wartości i zakresu terytorialnego przewozu w/g konwencji CMR. Jeśli przewoźnik/spedytor nie okaże stosownej polisy na 1 dzień roboczy przed załadunkiem do godziny 14:00, zleceniodawca ma prawo ubezpieczyć całą wartość ładunku i obciążyć przewoźnika/spedytora pełnym kosztem tego ubezpieczenia. W przypadku braku ważnego ubezpieczenia OCP przewoźnik ponosi pełną odpowiedzialność za wszelkie szkody związane z przewozem oraz zobowiązuje się zwolnić zleceniodawcę z zobowiązań wynikających z roszczeń zgłoszonych przez nadawcę lub odbiorcę ładunku. Przewoźnik bezwzględnie musi dopilnować zgodności towaru z dokumentami przewozowymi.

Wszelkie z góry wydrukowane w CMR zapisy dotyczące stanu towaru lub opakowania albo udziału przewoźnika w załadunku lub rozładunku są bezskuteczne.

W chwili przyjęcia towaru, przewoźnik (kierowca) winien sprawdzić zarówno dokładność danych wpisanych do listu przewozowego, jak również widoczny stan towaru i jego opakowania. W przypadku braku możliwości sprawdzenia widocznego stanu towaru lub opakowania w czasie załadunku przewoźnik (kierowca) obowiązany jest niezwłocznie (przed rozpoczęciem transportu) zawiadomić o tym RM, pod rygorem utraty prawa do powoływania się na powyższe okoliczności, oraz dokonać wpisu w CMR. W przypadku braku możliwości obserwowania rozładunku towaru z samochodu przewoźnik (kierowca) jest obowiązany niezwłocznie (przed zakończeniem rozładunku) powiadomić RM, pod rygorem utraty prawa do powoływania się na tę okoliczność, oraz dokonać wpisu w CMR.

Wszystkie załączniki do tego zlecenia stanowią jego integralną część.

Postoje do 24 godzin w miejscu załadunku i rozładunku oraz w soboty, niedziele i święta są wolne od opłat postojowych. Dłuższy postój musi być udokumentowany. Wszelkie przestoje i koszty nie objęte zleceniem muszą natychmiast być zgłoszone na piśmie, inaczej zastrzegamy sobie prawo odmowy zapłaty dodatkowych obciążeń. Kara umowna za nie podstawienie samochodu wynosi 500 EUR. Kara umowna za każdy dzień opóźnienia - 150 EUR (zachodzi gdy mimo opóźnienia usługa została wykonana), łącznie nie więcej niż wysokość frachtu. Bezpośredni kontakt z naszym klientem w jakiejkolwiek formie po otrzymaniu tego zlecenia przez okres 5 lat zakazany pod rygorem kary umownej 50000 EUR. Zastrzeżenie kary umownej nie uniemożliwia dochodzenia odszkodowania. Spory wynikłe z niniejszego zlecenia rozstrzygać będzie sąd właściwy dla miejsca siedziby zleceniodawcy. Brak pisemnej odpowiedzi w ciągu 0,5 godz. oznacza przyjęcie zlecenia do realizacji.

W przypadku sprzeczności między ww. warunkami standardowymi a warunkami szczegółowymi podanymi na tej lub na kolejnych stronach, w aneksach lub załącznikach do tego zlecenia wiążące są postanowienia szczegółowe. Warunki zapłaty za usługę: dostarczenie kompletu dokumentów w oryginałach, w szczególności: podpisanego i ostemplowanego CMR, dokumentów tranzytowych (T1, T2, TC10, TC11, EX1, EU, kopii karnetu TIR), podanie numeru naszego zlecenia na fakturze. W przypadku nie spełnienia tych warunków wynagrodzenie zostanie zapłacone tylko w przypadku jeżeli my otrzymamy wynagrodzenie od naszego zleceniodawcy, po jego wpływie do naszej firmy i może być ono obniżone o kwotę o jaką obniżył je nasz zleceniodawca.

Wskazanie na fakturze innego terminu zapłaty niż podany na niniejszym zleceniu będzie bezskuteczne wobec zleceniodawcy. Istnieje możliwość, przy zniżce frachtu 5%, zapłaty w 2 dni robocze od dostarczenia faktury zgodnie z warunkami podanymi powyżej. Wystawiając fakturę za wykonanie niniejszej umowy (zlecenia) zleceniobiorca potwierdza w formie pisemnej, że z chwilą przyjęcia jej do realizacji nieodwracalnie zaakceptował wszystkie jej postanowienia.
',
'The truck is only allowed to be left in officially guarded parking places! From 12PM on Friday till 12PM on Sunday and during holidays - only in a closed garage or a closed warehouse in case of transport of: cigarettes, cigars, liquors, medicines, cosmetics, clothes, shoes, leather products, radio or TV equipment, video equipment, computers and all accessories for them, cameras nd video-cameras, electric hausehold appliances, watches, jewellery products and tools!

The carrier/forwarder is obliged to provide insurance for the whole value of the cargo and whole route of the transport according to CMR convention. If the carrier/forwarder does not present Rudniccy-Magetra with appropriate insurance policy 1 day before the loading date till 2PM, Rudniccy-Magetra has the right to buy appropriate insurance for the whole value of the cargo and charge the carrier/forwarder with the full cost of it. In case of absence of valid insurance the carrier will be held fully responsible for any loss involved in the transport and the carrier accepts that Rudniccy-Magetra will be free from any liabilities towards the sender or the receiver of the cargo. The carrier is unconditionally obliged to check if the transport documents are appropriate for the cargo actually loaded.

All entries in CMR put there in advance, concerning the condition of the cargo or the packing or the carrier''s presence or their taking part in loading or unloading will be null and void.

During loading the carrier (the driver) is obliged to check both correctness of CMR entries and the cargo and its packing condition. In case such check is impossible during the loading the carrier (the driver) is obliged to immediately (before leaving the loading place) notify Rudniccy-Magetra about this, under penalty of loosing right to call the fact in case of any claim, and put the fact in CMR. In case watching the loading from the truck cockpit is not possible the carrier (the driver) is obliged to immediately (before the loading is finished) notify Rudniccy-Magetra about this, under the penalty of loosing right to call the fact in case of any claim, and put the fact in CMR.

All appendixes to this order constitute an integral part of it.

Demurrage up to 24 hrs at the loading and unloading places and on Saturdays, Sundays and during holidays is free of charge. Longer demurrage must be documented. We must be immediately informed in writing about any demurrages and additional costs not included in this order or we will have the right to refuse any refunds or additional charges. Penalty for no-show of the truck is 500 EUR. For every day of delay – 150 EUR, (provided the transport has been effectively carried out), with the upper limit equal to the freightrate. Any kind of direct contact with our customer after reception of this order and during following 5 years is strictly forbidden under penalty of 50000 EUR. The penalties as above do not preclude charges to the amount of full cover of possible claims. All disputes relating to this transport order will be within the exclusive competence of the courts in Gdańsk.

In case of contradiction between the standard conditions and specific conditions put on this or on following pages or appendixes to this order the specific conditions will be in force. Conditions of accepting the invoice: supplying coplete documents in originals, particularly: signed and stamped CMR, transit documents (T1, T2, EX, EU, TC10, TC11, TIR Carnet copy), putting our transport order No on your invoice. In case of  violation of the above conditions freight for the transport will be paid only after our customer have paid us for the transport, the payment has been booked in our bank account. Payment may be reduced by full amount of our freightrate reduction executed by our customer.

Putting a different payment term on the invoice than the one indicated on this order will be null and void. We offer  payment within 2 working days from the reception of the invoice issued in accordance with the above conditions if discount of 5% is deducted form the freightrate. By issuing an invoice following this agreement (this transport order) the carrier confirms in writing that the moment he accepted this agreement he also irreversably accepted all of its regulations.
');
INSERT INTO dictionary_text (text_pl,text_en) VALUES (
'Faktura w PLN na wartość w/g kursu kupna obowiązujacej w dniu załadunku tab. C NBP - kwoty: #1 EUR + VAT, all in.
Płatne #2 dni dni po dostarczeniu faktury wraz z wymaganymi dokumentami, w Gdańsku, zgodnie z warunkami podanymi poniżej.',
'#1 EUR all in, excl. VAT.
Payable 45 days from reception of the invoice with all required documents, in Gdańsk, according to all conditions of this order.');

INSERT INTO dictionary_text (text_pl,text_en) VALUES ('Rudniccy-Magetra sp. z o.o.
ul.Abrahama 1A/3.01, 80-307 Gdańsk
NIP: PL5842394781 ',
'Rudniccy-Magetra sp. z o.o.
ul.Abrahama 1A/3.01, 80-307 Gdańsk
VAT No: PL5842394781 ');

INSERT INTO dictionary_text (text_pl,text_en) VALUES ('kap.zakł. 700.000 PLN, KRS:0000000337, Sąd Rej. w Gdańsku','capital 700.000 PLN, KRS:0000000337, Sąd Rej. w Gdańsku');
INSERT INTO dictionary_text (text_pl,text_en) VALUES ('Biuro czynne pon.-piąt., 8:30 - 16:30','Open: Mon-Fri, 8:30 - 16:30');

INSERT INTO dictionary_text (text_pl,text_en) VALUES (
'Na podstawie art. 476 kodeksu cywilnego (Dz.U. z 1964 r. Nr 16, poz. 93 z późn.zm.) wzywamy do uregulowania należnej nam kwoty zgodnie z podanym obliczeniem.Wymienioną kwotę prosimy przekazać na nasz rachunek w ciągu 5 dni od daty otrzymania niniejszego wezwania.
Jeżeli wymienione w wezwaniu faktury zostały zapłacone prosimy o przesłanie mailem dowodu wpłaty.',
'On the power of art. 476 of Civil Code (Dz.U. z 1964 r. Nr 16, poz. 93 z późn.zm.) hereby we call you to pay the amount due for us according to the calculation below.
Please remit the amount in queston to our bank account within 5 days from reception of this reminder.
If the invoices listed below have already been paid - please send us the bank confirmation by fax.');

INSERT INTO dictionary_text (text_pl,text_en) VALUES (
'Na podstawie art. 476 kodeksu cywilnego (Dz.U. z 1964 r. Nr 16, poz. 93 z późn.zm.) wzywamy do uregulowania należnej nam kwoty zgodnie z podanym obliczeniem wraz z należnymi odsetkami za zwłokę.
Wymienioną kwotę prosimy przekazać na nasz rachunek w ciągu 5 dni od daty otrzymania niniejszego wezwania.
Jeżeli wymienione w wezwaniu faktury zostały zapłacone prosimy o przesłanie mailem dowodu wpłaty.',
'On the power of art. 476 of Civil Code (Dz.U. z 1964 r. Nr 16, poz. 93 z późn.zm.) hereby we call you AGAIN to pay the amount due for us according to the calculation below adding interest due because of delay in payment, calculated according to law.
Please remit the amount in queston to our bank account within 5 days from reception of this reminder.
If the invoices listed below have already been paid - please send us the bank confirmation by fax.');

INSERT INTO dictionary_text (text_pl,text_en) VALUES (
'Na podstawie art. 476 kodeksu cywilnego (Dz.U. z 1964 r. Nr 16, poz. 93 z późn.zm.) wzywamy do uregulowania należnej nam kwoty zgodnie z podanym obliczeniem wraz z należnymi odsetkami za zwłokę.
Wymienioną kwotę prosimy przekazać na nasz rachunek w ciągu 3 dni od daty otrzymania niniejszego wezwania.
W przypadku nie przekazania należnej nam kwoty sprawę skierujemy do postepowania  sądowego bez ponownego wezwania do zapłaty.
Jeżeli wymienione w wezwaniu faktury zostały zapłacone prosimy o przesłanie mailem dowodu wpłaty.',
'On the power of art. 476 of Civil Code (Dz.U. z 1964 r. Nr 16, poz. 93 z późn.zm.) hereby we call you for the LAST TIME to pay the amount due for us according to the calculation below adding interest due because of delay in payment, calculated according to law.
Please remit the amount in queston to our bank account within 3 days from reception of this reminder.');


-- RELATION FOR FIXED -----------------
INSERT INTO dictionary_formprint_text_fixed (dictionary_text_id,formprint_field_id) VALUES
(1,4),
(2,5),
(3,6),
(4,1),
(5,2),
(6,3),
(7,7),
(8,8),
(9,9);



-- ========= INVOICE ENTRY SALE =======================================================================================
INSERT INTO dictionary_text (text_pl,text_en) VALUES

('Transport ładunku na trasie: '
,'Cargo transport on the route:'),

('Usługi promowe'
,'Ferry services'),

('Przeładowanie samochodu'
,'Overloading the car'),

('Postojowe'
,'Demurrage'),

('Opłata drogowa w Niemczech'
,'Road Toll in Germany'),

('Opłata za winietę'
,'Vignette fee'),

('Odprawa fito-sanitarna'
,'Phyto-sanitary clearance'),

('Przekaz T-1'
,'T-1 document'),

('Uszkodzenie towaru w transporcie'
,'Damage to goods during transport'),

('Kątowniki ochronne'
,'Cargo-protection corners'),

('Multistop'
,'Multistop'),

('Usługi transportowe wg specyfikacji'
,'Transport services according to the specification'),

('Usługi promowe wg specyfikacji'
,'Ferry services according to the specification'),


('Kara za nie podstawienie samochodu'
,'Penalty - no truck arrived'),

('Koszty zarządzania,administracji i obsługi biurowej za okres '
,'Management, administration and office costs for the period'),

('Koszty mediów za okres '
,'Utility costs for the period'),

('Koszty obsługi technicznej za okres '
,'Maintenance costs per period'),

('Pozostałe koszty za okres '
,'Other costs for the period'),

('Fundusz remontowo-rezerwowy za okres '
,'Renovation and reserve fund for the period'),

('Opłata za gospodarowanie odpadami '
,'Waste management fee'),

('Obsługa techniczna lokal biurowy (60 mkw. x 1 m-c x 4,50) '
,'Technical service office premises (60 sq m x 1 month x 4.50)'),

('Zużycie mediów lokale biurowe (60 mkw. x 1 m-c x 6,53) '
,'Utilities consumption in office premises (60 sq m x 1 month x 6.53)'),

('Refaktura zużycia energii elektrycznej wg. faktury'
,'Reinvoicing of electricity consumption according to invoices'),


('Usługi promowe wg specyfikacji.'
,'Ferry services according to specifications.'),

('Usługi spedycyjne wg specyfikacji'
,'Forwarding services according to specifications'),

('Przewalutowania - ryczałt'
,'Foreign exchange transactions - flat'),

('Utrzymywanie i rozbudowa systemu infomatycznego firmy.'
,'IT system development and maintenance');



-- RELATION FOR -------------------
INSERT INTO dictionary_inv_entry_sale (dictionary_text_id,inv_entry_category_id) VALUES

(10,1),
(11,1),
(12,1),
(13,1),
(14,1),
(15,1),
(16,1),
(17,1),
(18,1),
(19,1),
(20,1),
(21,1),
(22,1),

(23,2),
(24,2),
(25,2),
(26,2),
(27,2),
(28,2),
(29,2),
(30,2),
(31,2),
(32,2),

(33,3),
(34,3),
(35,3),
(36,3);



-- ========= VARIABLE TEXTS =========================================================================================
INSERT INTO dictionary_text (text_pl,text_en) VALUES

('Zlecenie transportowe: #1 (#2 => #3)#4'
,'Transport order: #1 (#2 => #3)#4'),

(' - ANULACJA'
,' - CANCELLATION'),

(' - KOREKTA nr #5'
,' - CORRECTION No #5'),


('Oferta transportowa: #2 => #3'
,'Transport offer: #2 => #3'),

('Witam,\n\n~~Załączam ofertę na transport na trasie: #2 => #3.\n\n~~Pozdrawiam,\n'
,'Hallo,\n\n~~Attached you will find our transport offer for route: #2 => #3.\n\n~~Best regards,\n'),


('Witam,\n\n'
,'Hallo,\n\n'),

('\n\n\n~Pozdrawiam,\n'
,'\n\n\n~Best regards,\n'),


('~~MAIL_HELLO_PL~~Załączam zlecenie transportowe nr: #1#4.\n~~Trasa: #2 => #3.#6~~MAIL_REGARDS_PL~~'
,'~~MAIL_HELLO_EN~~Attached you will find our transport order No: #1#4.\n~~Route: #2 => #3.#6~~MAIL_REGARDS_EN~~'),

('~~MAIL_HELLO_PL~~Załączam ANULACJĘ zlecenia transportowego nr: #1.\n~~Trasa: #2 => #3.\n\n~~MAIL_REGARDS_PL~~'
,'~~MAIL_HELLO_EN~~Attached you will find CANCELLATION of our transport order No: #1.\n~~Route: #2 => #3.\n\n~~MAIL_REGARDS_EN~~'),


('RODO: #1'
,'GDPR: #1'),

('#10'
,'#11');



-- RELATION FOR VARIABLE TEXTS -------------------
INSERT INTO dictionary_formprint_text_variable (dictionary_text_id,formprint_field_id,formprint_field_ingredient_id,customer_id) VALUES

(37,17,1,null),
(38,17,2,null),
(39,17,3,null),

(40,17,4,null),
(41,17,5,null),

(42,18,6,null),
(43,18,7,null),

(44,18,8,null),
(45,18,9,null),

(46,18,10,null),
(47,18,11,null);


-- ========= EXTRA PAGES ===========================================================================================
-- PAGE AR
INSERT INTO public.dictionary_text (text_pl,text_en) VALUES (

'_strona: **{trp-page}** zlecenia nr **{trp-order-no}**_

 ### <div style=text-align:center>Uwaga – wymagania dotyczące CMR-ów !!!

 1. **<div style=text-align:justify>Kierowca musi dopilnować aby po rozładunku odbiorca, oprócz daty i podpisu potwierdzających odbiór ładunku,
    umieścił w CMR NAZWĘ swojej firmy. Jeśli odbiorca nie postawi pieczątki z nazwą MUSI NAZWĘ WPISAĆ RĘCZNIE !! Nasz
    klient uprzedził, że CMR-y bez nazwy firmy odbiorcy nie będą akceptowane.**

 2. **<div style=text-align:justify>CMR oraz faktura za przewóz muszą zostać dostarczone do naszej firmy najpóźniej do 10-go kolejnego miesiąca po
    rozładunku!! Późniejsze dostarczenie spowoduje niemożność odliczenia VAT przez naszego klienta, a to może skutkować
    opóźnieniem zapłaty Państwa faktury!!**

 **<div style=text-align:center>Obowiązuje Państwa
 BEZWZGLĘDNY WYMÓG
 podstawienia samochodu na miejsce załadunku
 I dostarczenia ładunku do miejsc przeznaczenia
 W TERMINACH WSKAZANYCH NA NASZYM ZLECENIU**

 **<div style=text-align:justify>Ze względu na organizację pracy odbiorcy ładunku spóźnienie dostawy może spowodować zatrzymanie linii produkcyjnej. W
 przypadku spóźnienia z przyczyn leżących po stronie przewoźnika, na pokrycie spowodowanych tym strat może wówczas zostać
 naliczona kara przewyższająca wysokość frachtu. Kara ta obciąży Państwa firmę.**

 **<div style=text-align:justify>W przypadku zagrożenia spóźnieniem samochodu musimy o tym zostać natychmiast poinformowani. Po godzinach pracy naszego
 biura należy kontaktować się ze spedytorem wystawiającym to zlecenie lub z jakimkolwiek innym naszym spedytorem przez
 telefon GSM.**

 **Numery kontaktowe:**
 {all-forwarders-mobiles}

 _dalszy ciąg na str {trp-conditions-for-carrier-page}_',

'_page: **{trp-page}** of transport order No **{trp-order-no}**_

  ### <div style=text-align:center>Attention – new requirements for CMR-s !!!

  1. **<div style=text-align:justify>The driver is obliged to make sure that the consignee in the unloading place puts the
     NAME of his company in the CMR – together with date and signature confirming the goods reception. If the consignee
     does not put his stamp with his name on the CMR he must HAND-WRITE THE NAME ON THE CMR! Our customer has warned us
     that CMR without the consignee’s name on them will not be accepted.**

  2. **<div style=text-align:justify>The CMR and invoice for the transport must be delivered to our company latest on
     10-th day of the month following the unloading!! Later delivery of the documents will make it impossible for our
     customer to claim their VAT, what may cause huge delay in payment of your invoice!!**

  **<div style=text-align:center>Please note that you are
  UNCONDITIONALLY OBLIGED to have the truck at the loading place
  and deliver the goods to the unloading place
  LATEST IN TIMES INDICATED IN OUR ORDER.**

  **<div style=text-align:justify>Due to work organisation of the receiver of the cargo delay in delivery of the goods may cause their production line to
  stop. In case of delay caused by the carrier you may then be charged with penalty exceeding the freightrate - calculated
  to cover losses resulting from stopping the whole production line.**

  **<div style=text-align:justify>If there is risk of the truck coming late to any of those places we must be informed immediately. After our office
  opening hours you should contact the forwarder signed on this order or any other of our forwarders using their mobile
  phones.**

  **Contact:**
  {all-forwarders-mobiles}

  _continued on page {trp-conditions-for-carrier-page}_'
);


-- PAGE mg_ml -------------
INSERT INTO public.dictionary_text (text_pl,text_en) VALUES (

'_strona: **{trp-page}** zlecenia nr **{trp-order-no}**_

 <br/><br/>

 ### <div style=text-align:center>UWAGA: dotyczy wszystkich załadunków na coil-muldy!

 ### <div style=text-align:center>1.

 Kierowca musi posiadać:

 * **Kask ochronny**
 * **Buty ochronne**
 * **Kamizelkę odblaskową**
 * **Długie rękawy**
 * **Długie spodnie**
 * **Rękawice ochronne**
 * **Okulary ochronne**
 * **Tyczkę do przesuwania plandeki**
   <br/><br/>
   Kierowca ma obowiązek założyć wszystkie ww. elementy odzieży **zanim** wjedzie do fabryki Arcelor-Mittal i nie wolno
   mu zdejmować żadnego z nich aż do momentu jej opuszczenia.
   <br/><br/>
   Jeżeli Wasi kierowcy nie maja takiego wyposażenia, mogą je nabyć w:
   **DU PLANTY INDUSTRIES**
   **RUE DES CHASSEURS À PIED**
   **F-59570 LA LONGUEVILLE**

 ### <div style=text-align:center>2.

 **Samochód musi mieć łatwo rozsuwalny dach (typ Edscha).**

 ### <div style=text-align:center>3.

 **W przypadku zagrożenia spóźnieniem samochodu musimy o tym zostać natychmiast poinformowani. Po godzinach pracy naszego
 biura należy kontaktować się ze spedytorem wystawiającym to zlecenie lub z jakimkolwiek innym naszym spedytorem przez
 telefon GSM.**

 <br/><br/>
 **Numery kontaktowe:**
 {all-forwarders-mobiles}

 _dalszy ciąg na str {trp-conditions-for-carrier-page}_',

'_page: **{trp-page}** of transport order No **{trp-order-no}**_

 <br/><br/>

 ### <div style=text-align:center>ATTENTION: for all shipmens loaded on coil-carriers!

 ### <div style=text-align:center>1.

 All the drivers must wear:

 * **Safety helmet**
 * **Safety gloves**
 * **Safety googles**
 * **Safety shoes**
 * **Light-reflecting jacket**
 * **Long sleeves**
 * **Long trousers**
 * **Long pole for sliding tilt whilst standinig on the floor**
   <br/><br/>
   They must put the equipment on before they enter the Arcelor-Mittal plant and must not take it off **until** they have
   left the factory.
   <br/><br/>
   If your drivers do not have their own equipment, they can buy it at following address:
   **DU PLANTY INDUSTRIES**
   **RUE DES CHASSEURS À PIED**
   **F-59570 LA LONGUEVILLE**

 ### <div style=text-align:center>2.

 **All trucks must be equipped with quick opening roofs (Edsch type).**

 ### <div style=text-align:center>3.

 **If there is risk of the truck coming late to any of those places we must be informed immediately. After our office
 opening hours you should contact the forwarder signed on this order or any other of our forwarders using their mobile
 phones.**

 **Contact:**
 {all-forwarders-mobiles}

 _continued on page {trp-conditions-for-carrier-page}_'
);


-- PAGE mg_mr -------------
INSERT INTO public.dictionary_text (text_pl,text_en) VALUES (

'_strona: **{trp-page}** zlecenia nr **{trp-order-no}**_

 <br/><br/>

 ### <div style=text-align:center>UWAGA – dotyczy wszystkich załadunków w Myriad<br/><br/>F-59720 Louvroil !

 ### <div style=text-align:center>1.

 Kierowca musi posiadać:

 * **Kask ochronny**
 * **Buty ochronne**
 * **Kamizelkę odblaskową**
 * **Długie rękawy**
 * **Długie spodnie**
   <br/><br/>
   Kierowca ma obowiązek założyć wszystkie ww. elementy odzieży **zanim** wjedzie do fabryki Arcelor-Mittal i nie wolno
   mu zdejmować żadnego z nich aż do momentu br/>jej opuszczenia.
   <br/><br/>
   Jeżeli Wasi kierowcy nie maja takiego wyposażenia, mogą je nabyć w:
   **DU PLANTY INDUSTRIES**
   **RUE DES CHASSEURS À PIED**
   **F-59570 LA LONGUEVILLE**

 ### <div style=text-align:center>2.

 Samochód musi mieć:

 * **łatwo rozsuwalny dach (typ Edscha)**
 * **13 (trzynascie) pasów mocujących ładunek!**

 ## <div style=text-align:justify>Jeżeli te wymogi nie zostaną spełnione Wasze samochody nie będą mogły już więcej ładować w Louvroil.

 <br/><br/>
 **Numery kontaktowe:**
 {all-forwarders-mobiles}

 _dalszy ciąg na str {trp-conditions-for-carrier-page}_',

'_page: **{trp-page}** of transport order No **{trp-order-no}**_

 <br/><br/>

 ### <div style=text-align:center>ATTENTION: for all loads in Myriad<br/><br/>F-59720 Louvroil !

 <br/><br/>

 ### <div style=text-align:center>1.

 All the drivers must wear:

 * **Safety helmet**
 * **Safety shoes**
 * **Light-reflecting jacket**
 * **Long sleeves**
 * **Long trousers**
   <br/><br/>
   They must put the equipment on **before** they enter the Arcelor-Mittal plant and must not take it off until they have
   left the factory.
   <br/><br/>
   If your drivers do not have their own equipment, they can buy it at following address:
   **DU PLANTY INDUSTRIES**
   **RUE DES CHASSEURS À PIED**
   **F-59570 LA LONGUEVILLE**

 ### <div style=text-align:center>2.

 All trucks must be equipped with

 * **quick opening roofs (Edsch type).**
 * **21 (twenty one) fixing-belts for fixing the cargo!**

 ## <div style=text-align:justify>If these requirements are nor followed your trucks will never be loaded again in Louvroil.

 <br/><br/>
 **Contact:**
 {all-forwarders-mobiles}

 _continued on page {trp-conditions-for-carrier-page}_'
);


-- PAGE ro -------------
INSERT INTO public.dictionary_text (text_pl,text_en) VALUES (

'_strona: **{trp-page}** zlecenia nr **{trp-order-no}**_

 ### <div style=text-align:center>NIE DOSTOSOWANIE SIĘ do poniższych wytycznych<br/>skutkuje BRAKIEM ZAPŁATY ZA FRACHT<br/> oraz CESJĄ KOSZTÓW POWSTAŁYCH Z TEGO TYTUŁU.

 <br/><br/>
 ___

 #### <div style=text-align:center><font size=1>Dokumenty

 **NA MIEJSCU ZAŁADUNKU KIEROWCA PODAJE DANE FIRMY RUDNICCY-MAGETRA.**
 **CMR wystawia ZAŁADOWCA - w POLE NR 16 musi być wpisana firma RUDNICCY-MAGETRA !!!**
 **Kierowca dopisuje dane swojej firmy PO ZAŁADUNKU i WYJECHANIU z fabryki.**
 ___

 #### <div style=text-align:center>Naczepa

 **Typ naczepy: TYLKO NACZEPA XL, NIE COILMULDA.**
 **ZAKAZ podstawiania naczepy PO WCZEŚNIEJSZYM PRZEWOZIE WYROBÓW GUMOWYCH, SKÓRZANYCH i innych o WYCZUWALNYM ZAPACHU.**
 ****Naczepa musi być CZYSTA, SZCZELNA, wewnątrz SUCHA, BEZ OBCYCH ZAPACHÓW,**
 PRZED ZAŁADUNKIEM kierowca musi bezwzględnie WYSPRZĄTAĆ naczepę - zamieść podłogę oraz wytrzeć ściany i deski od
 wewnątrz!**
 **Odrzucenie samochodu przez załadowcę ze względu na stan czystości grozi karą finansową i obowiazkiem podstawienia
 innego
 samochodu w tym samym dniu.**
 ___

 #### <div style=text-align:center>Spóźnienie

 **W przypadku ZAGROŻENIA SPÓŹNIENIEM samochodu musimy o tym zostać natychmiast poinformowani.**
 **Jeżeli kierowca jest na miejscu załadunku PRZED WYZNACZONĄ GODZINĄ ZAŁADUNKU i czeka w kolejce do wagi lub rejestracji
 MUSI O TYM NAS NATYCHMIAST POWIADOMIĆ.**
 **BRAK INFORMACJI będzie traktowany jak SPÓŹNIENIE NA ZAŁADUNEK.**
 ___

 #### <div style=text-align:center>Odzież ochronna

 **Załadunek zostanie dokonany tylko jeżeli kierowca jest wyposażony w komplet odzieży ochronnej: KASK, RĘKAWICE, BUTY
 OCHRONNE, OKULARY OCHRONNE oraz KAMIZELKĘ ODBLASKOWĄ.**
 ___

 #### <div style=text-align:center>Waga

 **Na zleceniu znajduje się waga towaru brutto, który ma być załadowany. Jeżeli z powodu zbyt ciężkiego samochodu ilość
 załadowanego towaru zostanie zredukowana to przewoźne zostanie obniżone o:**
 **200 EUR gdy różnica jest mniejsza niż 1000 kG, 400 EUR gdy wynosi 1000 kG lub więcej**
 ___

 #### <div style=text-align:center>Załadunek

 **Przy załadunku naczepa wewnątrz musi być zupełnie PUSTA. Wszystkie pasy, skrzynki, itd. muszą być wyciągnięte z
 naczepy ZANIM samochód zostanie PODSTAWIONY POD RAMPĘ.**
 **Za wyjątkiem ładunków dla NUTRICIA / OPOLE - ładunek musi zostać SPIĘTY PASAMI (w Lestrem - przy rampie 555).**
 **NIE WOLNO zostawiać jakichkolwiek przedmiotów NA ŁADUNKU.**
 **NIE WOLNO CHODZIĆ PO PALETACH!!!**
 ___

 #### <div style=text-align:center>Trasa

 **Postój tylko na PARKINGACH STRZEŻONYCH, dużych, oświetlonych, z kamerą!**
 **PO KAŻDYM POSTOJU na trasie Francja-Polska kierowca ma obowiązek SPRAWDZIĆ STAN NACZEPY.**
 ___

 #### <div style=text-align:center>Uszkodzenia

 **NIE WOLNO podstawić na rozładunek samochodu z uszkodzoną plandeką lub towarem BEZ NASZEJ ZGODY!**
 **NIE WOLNO ZAKLEJAĆ uszkodzonego ładunku BEZ NASZEJ ZGODY!**
 ___

 #### <div style=text-align:center>Rozładunek

 **Rozładunku dokonuje się z plandeką zamkniętą po bokach.**
 **Kierowca ma obowiązek powiadomienia nas , jeśli w trakcie rozładunku stwierdzono uszkodzenie towaru i sporządzono
 protokół czy wpis w CMR - ZAKAZ odjazdu do momentu wyjaśnienia czy uszkodzenie podlega reklamacji!**

 **Numery kontaktowe:**
 {all-forwarders-mobiles}

 _dalszy ciąg na str {trp-conditions-for-carrier-page}_',

'_page: **{trp-page}** of transport order No **{trp-order-no}**_

 ### <div style=text-align:center>FAILURE TO OBSERVE the below instrucitions will result in REJECTION OF YOUR INVOICE<br/> and CHARGING YOU WITH ALL ADDITIONAL COSTS resulting from that.

 ___

 #### <div style=text-align:center><font size=1>Documents

 **AT THE LOADING PLACE the driver GIVES ONLY THE DETAILS OF RUDNICCY-MAGETRA.**
 **The CMR will be issued by the LOADING COMPANY - only RUDNICCY-MAGETRA is to be put IN FIELD 16 !!!**
 **The driver adds his company details to CMR AFTER THE LOADING AND LEAVING the loadingplace.**
 ___

 #### <div style=text-align:center>Trailor

 **Trailor type: XL TRAILOR ONLY, NOT COILMULDE.**
 **It is strictly FORBIDDEN to use a trailor USED BEFORE FOR RUBBER PRODUCTS, SKIN PRODUCTS or any other cargo leaving
 ANY DETECTABLE SMELL.**
 **The trailor must be CLEAN, WATERTIGHT, DRY inside, with NO ODOUR inside.**
 **The trailor must be THOROUGHLY CLEANED BEFORE ARRIVAL AT THE LOADINGPLACE - the floor swept, the walls and boards
 wiped clean inside!**
 **In case the trailor has been rejected by the loading company due to it being not clean enough you will be charged
 penalty and obliged to supply another truck the same day.**
 ___

 #### <div style=text-align:center>Late arrival

 **In case of RISK OF LATE ARRIVAL we must be informed immediately.**
 **If the driver arrives BEFORE THE ORDERED LOADING TIME and is waiting for weighting or registration he MUST INFORM US
 IMMEDIATELY about it.**
 **LACK OF SUCH INFORMATION will be treated as LATE ARRIVAL.**
 ___

 #### <div style=text-align:center>Protection clothes

 **The trailor will be loaded only if the driver wears full protection outfit: HELMET, GLOVES, PROTECTION BOOTS,
 PROTECTION GOGLES and LIGHT-REFLECTING JACKET.**
 ___

 #### <div style=text-align:center>Weight

 **There is gross weight of the cargo on our order. If, due to the truck being too heavy, the amount of cargo is reduced
 the carriage charge will be reduced by**
 **200 EUR if the difference is lower then 1000 kG, 400 EUR if difference is equal or grater then 1000 kG.**
 ___

 #### <div style=text-align:center>Loading

 **The trailor must be COMPLETELY EMPTY at the loading. All belts, cases, etc. must be taken out from the trailor BEFORE
 the truck is PARKED AT THE LOADING RAMP.**
 **Apart from shipments to NUTRICIA / OPOLE - the cargo must be fixed with FASTENING BELTS (in Lestrem - at the ramp 555)
 .**
 **It is FORBIDDEN to leave any objects at all ON THE CARGO.**
 **It is FORBIDDEN TO WALK ON THE PALLETS !!!**
 ___

 #### <div style=text-align:center>Route

 **Paring only on GUARDED PARKINGS, large, lighted, with monitoring cameras!**
 **AFTER EACH PARKING on the route from France go Poland the driver is obliged to CHECK THE CONDITION OF THE TRAILOR.**
 **ANY DAMAGE of the tilt, the cargo and any break-in attempt must be REPORTED TO US IMMEDIATELY.**
 ___

 #### <div style=text-align:center>Damage

 **It is FORBIDDEN to arrive at the loading place with damaged tilt WITHOUT OUR CONSENT!**
 **It is FORBIDDEN TO TAPE-REPAIR damaged cargo WITHOUT OUR CONSENT!**
 ___

 #### <div style=text-align:center>Unloading

 **The unloading is done with the tilt down and fixed at the sides.**
 **The driver is obliged to inform us if during the unloading any damage of the cargo is discovered and a damage protocol
 or CMR damage entry is made.**
 **It is FORBIDDEN to leave the unloading place until the decision is made whether the damage will result in claims.**

 **Contact:**
 {all-forwarders-mobiles}

 _continued on page {trp-conditions-for-carrier-page}_'
);


---- RELATION TABLE FOR EXTRA PAGES ----------------------
--INSERT INTO dictionary_ordertrp_extra_page (dictionary_text_id,customer_id,formprint_field_ingredient_id) VALUES
--(48,4101,12),
--(49,2043,13),
--(50,2043,14),
--(51,2958,12);



-- ========= PLACEHOLDERS FOR PROD TEXTS =============================================================================
INSERT INTO dictionary_text (text_pl,text_en) VALUES

('(miejsce dla prod. tekstu stałego: 001)','(placeholder for prod fixed text: 001)'),
('(miejsce dla prod. tekstu stałego: 002)','(placeholder for prod fixed text: 002)'),
('(miejsce dla prod. tekstu stałego: 003)','(placeholder for prod fixed text: 003)'),
('(miejsce dla prod. tekstu stałego: 004)','(placeholder for prod fixed text: 004)'),
('(miejsce dla prod. tekstu stałego: 005)','(placeholder for prod fixed text: 005)'),
('(miejsce dla prod. tekstu stałego: 006)','(placeholder for prod fixed text: 006)'),
('(miejsce dla prod. tekstu stałego: 007)','(placeholder for prod fixed text: 007)'),
('(miejsce dla prod. tekstu stałego: 008)','(placeholder for prod fixed text: 008)'),
('(miejsce dla prod. tekstu stałego: 009)','(placeholder for prod fixed text: 009)'),
('(miejsce dla prod. tekstu stałego: 010)','(placeholder for prod fixed text: 010)'),
('(miejsce dla prod. tekstu stałego: 011)','(placeholder for prod fixed text: 011)'),
('(miejsce dla prod. tekstu stałego: 012)','(placeholder for prod fixed text: 012)'),
('(miejsce dla prod. tekstu stałego: 013)','(placeholder for prod fixed text: 013)'),
('(miejsce dla prod. tekstu stałego: 014)','(placeholder for prod fixed text: 014)'),
('(miejsce dla prod. tekstu stałego: 015)','(placeholder for prod fixed text: 015)'),
('(miejsce dla prod. tekstu stałego: 016)','(placeholder for prod fixed text: 016)'),
('(miejsce dla prod. tekstu stałego: 017)','(placeholder for prod fixed text: 017)'),
('(miejsce dla prod. tekstu stałego: 018)','(placeholder for prod fixed text: 018)'),
('(miejsce dla prod. tekstu stałego: 019)','(placeholder for prod fixed text: 019)'),
('(miejsce dla prod. tekstu stałego: 020)','(placeholder for prod fixed text: 020)'),
('(miejsce dla prod. tekstu stałego: 021)','(placeholder for prod fixed text: 021)'),
('(miejsce dla prod. tekstu stałego: 022)','(placeholder for prod fixed text: 022)'),
('(miejsce dla prod. tekstu stałego: 023)','(placeholder for prod fixed text: 023)'),
('(miejsce dla prod. tekstu stałego: 024)','(placeholder for prod fixed text: 024)'),
('(miejsce dla prod. tekstu stałego: 025)','(placeholder for prod fixed text: 025)'),
('(miejsce dla prod. tekstu stałego: 026)','(placeholder for prod fixed text: 026)'),
('(miejsce dla prod. tekstu stałego: 027)','(placeholder for prod fixed text: 027)'),
('(miejsce dla prod. tekstu stałego: 028)','(placeholder for prod fixed text: 028)'),
('(miejsce dla prod. tekstu stałego: 029)','(placeholder for prod fixed text: 029)'),
('(miejsce dla prod. tekstu stałego: 030)','(placeholder for prod fixed text: 030)'),
('(miejsce dla prod. tekstu stałego: 031)','(placeholder for prod fixed text: 031)'),
('(miejsce dla prod. tekstu stałego: 032)','(placeholder for prod fixed text: 032)'),
('(miejsce dla prod. tekstu stałego: 033)','(placeholder for prod fixed text: 033)'),
('(miejsce dla prod. tekstu stałego: 034)','(placeholder for prod fixed text: 034)'),
('(miejsce dla prod. tekstu stałego: 035)','(placeholder for prod fixed text: 035)'),
('(miejsce dla prod. tekstu stałego: 036)','(placeholder for prod fixed text: 036)'),
('(miejsce dla prod. tekstu stałego: 037)','(placeholder for prod fixed text: 037)'),
('(miejsce dla prod. tekstu stałego: 038)','(placeholder for prod fixed text: 038)'),
('(miejsce dla prod. tekstu stałego: 039)','(placeholder for prod fixed text: 039)'),
('(miejsce dla prod. tekstu stałego: 040)','(placeholder for prod fixed text: 040)'),
('(miejsce dla prod. tekstu stałego: 041)','(placeholder for prod fixed text: 041)'),
('(miejsce dla prod. tekstu stałego: 042)','(placeholder for prod fixed text: 042)'),
('(miejsce dla prod. tekstu stałego: 043)','(placeholder for prod fixed text: 043)'),
('(miejsce dla prod. tekstu stałego: 044)','(placeholder for prod fixed text: 044)'),
('(miejsce dla prod. tekstu stałego: 045)','(placeholder for prod fixed text: 045)'),
('(miejsce dla prod. tekstu stałego: 046)','(placeholder for prod fixed text: 046)'),
('(miejsce dla prod. tekstu stałego: 047)','(placeholder for prod fixed text: 047)'),
('(miejsce dla prod. tekstu stałego: 048)','(placeholder for prod fixed text: 048)'),
('(miejsce dla prod. tekstu stałego: 049)','(placeholder for prod fixed text: 049)'),
('(miejsce dla prod. tekstu stałego: 050)','(placeholder for prod fixed text: 050)'),
('(miejsce dla prod. tekstu stałego: 051)','(placeholder for prod fixed text: 051)'),
('(miejsce dla prod. tekstu stałego: 052)','(placeholder for prod fixed text: 052)'),
('(miejsce dla prod. tekstu stałego: 053)','(placeholder for prod fixed text: 053)'),
('(miejsce dla prod. tekstu stałego: 054)','(placeholder for prod fixed text: 054)'),
('(miejsce dla prod. tekstu stałego: 055)','(placeholder for prod fixed text: 055)'),
('(miejsce dla prod. tekstu stałego: 056)','(placeholder for prod fixed text: 056)'),
('(miejsce dla prod. tekstu stałego: 057)','(placeholder for prod fixed text: 057)'),
('(miejsce dla prod. tekstu stałego: 058)','(placeholder for prod fixed text: 058)'),
('(miejsce dla prod. tekstu stałego: 059)','(placeholder for prod fixed text: 059)'),
('(miejsce dla prod. tekstu stałego: 060)','(placeholder for prod fixed text: 060)'),
('(miejsce dla prod. tekstu stałego: 061)','(placeholder for prod fixed text: 061)'),
('(miejsce dla prod. tekstu stałego: 062)','(placeholder for prod fixed text: 062)'),
('(miejsce dla prod. tekstu stałego: 063)','(placeholder for prod fixed text: 063)'),
('(miejsce dla prod. tekstu stałego: 064)','(placeholder for prod fixed text: 064)'),
('(miejsce dla prod. tekstu stałego: 065)','(placeholder for prod fixed text: 065)'),
('(miejsce dla prod. tekstu stałego: 066)','(placeholder for prod fixed text: 066)'),
('(miejsce dla prod. tekstu stałego: 067)','(placeholder for prod fixed text: 067)'),
('(miejsce dla prod. tekstu stałego: 068)','(placeholder for prod fixed text: 068)'),
('(miejsce dla prod. tekstu stałego: 069)','(placeholder for prod fixed text: 069)'),
('(miejsce dla prod. tekstu stałego: 070)','(placeholder for prod fixed text: 070)'),
('(miejsce dla prod. tekstu stałego: 071)','(placeholder for prod fixed text: 071)'),
('(miejsce dla prod. tekstu stałego: 072)','(placeholder for prod fixed text: 072)'),
('(miejsce dla prod. tekstu stałego: 073)','(placeholder for prod fixed text: 073)'),
('(miejsce dla prod. tekstu stałego: 074)','(placeholder for prod fixed text: 074)'),
('(miejsce dla prod. tekstu stałego: 075)','(placeholder for prod fixed text: 075)'),
('(miejsce dla prod. tekstu stałego: 076)','(placeholder for prod fixed text: 076)'),
('(miejsce dla prod. tekstu stałego: 077)','(placeholder for prod fixed text: 077)'),
('(miejsce dla prod. tekstu stałego: 078)','(placeholder for prod fixed text: 078)'),
('(miejsce dla prod. tekstu stałego: 079)','(placeholder for prod fixed text: 079)'),
('(miejsce dla prod. tekstu stałego: 080)','(placeholder for prod fixed text: 080)'),
('(miejsce dla prod. tekstu stałego: 081)','(placeholder for prod fixed text: 081)'),
('(miejsce dla prod. tekstu stałego: 082)','(placeholder for prod fixed text: 082)'),
('(miejsce dla prod. tekstu stałego: 083)','(placeholder for prod fixed text: 083)'),
('(miejsce dla prod. tekstu stałego: 084)','(placeholder for prod fixed text: 084)'),
('(miejsce dla prod. tekstu stałego: 085)','(placeholder for prod fixed text: 085)'),
('(miejsce dla prod. tekstu stałego: 086)','(placeholder for prod fixed text: 086)'),
('(miejsce dla prod. tekstu stałego: 087)','(placeholder for prod fixed text: 087)'),
('(miejsce dla prod. tekstu stałego: 088)','(placeholder for prod fixed text: 088)'),
('(miejsce dla prod. tekstu stałego: 089)','(placeholder for prod fixed text: 089)'),
('(miejsce dla prod. tekstu stałego: 090)','(placeholder for prod fixed text: 090)'),
('(miejsce dla prod. tekstu stałego: 091)','(placeholder for prod fixed text: 091)'),
('(miejsce dla prod. tekstu stałego: 092)','(placeholder for prod fixed text: 092)'),
('(miejsce dla prod. tekstu stałego: 093)','(placeholder for prod fixed text: 093)'),
('(miejsce dla prod. tekstu stałego: 094)','(placeholder for prod fixed text: 094)'),
('(miejsce dla prod. tekstu stałego: 095)','(placeholder for prod fixed text: 095)'),
('(miejsce dla prod. tekstu stałego: 096)','(placeholder for prod fixed text: 096)');


