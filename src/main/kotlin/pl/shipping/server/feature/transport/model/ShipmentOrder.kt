package pl.shipping.server.feature.transport.model

import jakarta.persistence.*
import pl.shipping.server.feature.user.contractor.Contractor
import pl.shipping.server.feature.user.driver.Driver
import java.time.LocalDateTime

@Entity
@Table(name = "zlecenie")
data class ShipmentOrder (
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int?,

    @Column(name = "nr_kor")
    val correctiveInvoiceNumber: Short,

    @Column(name = "nr_tymcz")
    val temporaryNumber: Int,

    @Column(name = "zlec_typ")
    val type: String,

    @Column(name = "data_wyst")
    val published: LocalDateTime = LocalDateTime.now(),

    @Column(name = "data_utworz")
    val created: LocalDateTime = LocalDateTime.now(),

    @Column(name = "data_anl")
    val cancellationDate: LocalDateTime?,

    @ManyToOne
    @JoinColumn(name = "klient_id")
    val client: Contractor,

    @ManyToOne
    @JoinColumn(name = "przewoznik_id")
    val carrier: Contractor? = null,

    @ManyToOne
    @JoinColumn(name = "podwykon_id")
    val subContractor: Contractor? = null,

    @Column(name = "kli_zlec_nr")
    val shipmentNumber: String? = null,

    @Column(name = "kli_cena")
    val clientPrice: Float? = null,

    @Column(name = "kli_wal")
    val clientCurrency: String? = null,

    @Column(name = "kli_wal_typ")
    val clientWalType: String? = null,

    @Column(name = "kli_vat")
    val clientVat: Float? = null,

    @Column(name = "kli_term_zapl")
    val clientPaymentDays: Short? = null,

    @Column(name = "przew_cena")
    val carrierPrice: Float? = null,

    @Column(name = "przew_wal")
    val carrierCurrency: String? = null,

    @Column(name = "przew_wal_typ")
    val carrierWalType: String? = null,

    @Column(name = "prz_vat")
    val carrierVat: Float? = null,

    @Column(name = "prz_term_zapl")
    val carrierPaymentDays: Short? = null,

    @Column(name = "sam_nr_rej")
    val carRegistration: String? = null,

    @Column(name = "nacz_nr_rej")
    val trailerRegistration: String? = null,

    @Column(name = "uwagi_spec")
    val additionalRemarks: String? = null,

    @Column(name = "sped_kli")
    val spedKli: Int? = null,

    @Column(name = "sped_auto")
    val spedAuto: Int? = null,

    @Column(name = "marza")
    val fee: Float? = null,
    val minus: Boolean = false,


    @OneToOne(mappedBy = "shipmentOrder")
    val driver: Driver,

    @OneToOne(mappedBy = "shipmentOrder")
    val shipmentTrp: ShipmentTrp,

    )

// SELECT zlecenie_trp.id_zlec,
    //    zlecenie_trp.nr_zlec_naszego,
    //    zlecenie.zlec_typ,
    //    zlecenie.nr_tymcz,
    //    zlecenie_trp.nr_korekty,
    //    zlecenie.data_wyst,
    //    zlecenie.data_utworz,
    //    zlecenie.data_anl,
    //    zlecenie_trp.spec,
    //    zlecenie_trp.rynek,
    //    NULL::text AS czesc_przerz,
    //    klienci.nazwa_skrocona AS klient,
    //    przewoznicy.nazwa_skrocona AS przewoznik,
    //    ( SELECT kontrahent.nazwa_skrocona
    //           FROM kontrahent
    //          WHERE kontrahent.id = zlecenie.podwykon_id) AS podwyk,
    //    zlecenie_trp.wlasc_samoch,
    //    samochod.sam_nr_rej,
    //    zlecenie.nacz_nr_rej,
    //    zlec_kierowca.kier_nazw,
    //    zlec_kierowca.kier_imie,
    //    zlec_kierowca.kier_dow,
    //    zlec_kierowca.kier_praw_jaz,
    //    zlecenie_trp.kier_id,
    //    COALESCE(zlecenie_trp.rej_zal_kod, zalad_1.kod_1, NULL::character varying) AS zal_kod,
    //    string_to_array(COALESCE(zlecenie_trp.rej_zal_adr, zalad_all_adr.adres_razem::character varying, NULL::character varying)) AS zal_adr,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_start_data, zalad_1.klient_end_data) AS zal_kli_start_data,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_end_data, zalad_1.klient_end_data) AS zal_kli_end_data,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_start_godz, zalad_1.klient_start_godz) AS zal_kli_start_godz,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_end_godz, zalad_1.klient_end_godz) AS zal_kli_end_godz,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_start_data, zalad_1.przew_end_data) AS zal_przew_start_data,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_end_data, zalad_1.przew_end_data) AS zal_przew_end_data,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_start_godz, zalad_1.przew_end_godz) AS zal_przew_start_godz,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_end_godz, zalad_1.przew_end_godz) AS zal_przew_end_godz,
    //    zlecenie_trp.odpr_granica,
    //    zlecenie_trp.granica_przejs,
    //    zlecenie_trp.odpr_ostat,
    //    COALESCE(zlecenie_trp.rej_rozl_kod, rozlad_1.kod_1, NULL::character varying) AS rozl_kod,
    //    string_to_array(COALESCE(zlecenie_trp.rej_rozl_adr, rozlad_all_adr.adres_razem::character varying, NULL::character varying)) AS rozl_adr,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_start_data, rozlad_1.klient_end_data) AS rozl_kli_start_data,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_end_data, kli_end_zlec.date_time::date) AS rozl_kli_end_data,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_start_godz, rozlad_1.klient_start_godz) AS rozl_kli_start_godz,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_end_godz, NULLIF(kli_end_zlec.date_time::time without time zone, '23:59:59'::time without time zone)) AS rozl_kli_end_godz,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_start_data, rozlad_1.przew_end_data) AS rozl_przew_start_data,
    //    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_end_data, rozlad_1.przew_end_data) AS rozl_przew_end_data,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_start_godz, rozlad_1.przew_end_godz) AS rozl_przew_start_godz,
    //    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_end_godz, rozlad_1.przew_end_godz) AS rozl_przew_end_godz,
    //    zlecenie_trp.typ_nacz,
    //    zlecenie_trp.ladunek_wart,
    //    zlecenie_trp.ladunek,
    //    zlecenie_trp.nr_referencyjny,
    //    string_to_array(zlecenie.uwagi_spec) AS uwagi_spec,
    //    zlecenie.kli_cena,
    //    zlecenie.kli_wal,
    //    zlecenie.kli_wal_typ,
    //    zlecenie.kli_vat,
    //    zlecenie.przew_cena,
    //    zlecenie.przew_wal_typ,
    //    zlecenie.przew_wal,
    //    zlecenie.prz_term_zapl,
    //    zlecenie_trp.prom_cena,
    //    zlecenie_trp.prom_wal,
    //    zlecenie.marza,
    //    zlecenie.minus,
    //    sped_klient.login AS sped_kli,
    //    sped_przew.login AS sped_auto,
    //    zlecenie_trp.druk,
    //    zlecenie_trp.druk_przed_anl,
    //    string_to_array(zlec_autoryzacja.autoryz) AS autoryz,
    //    zlecenie_trp.sggl,
    //    zlecenie_trp.metr_zal_start_data,
    //    zlecenie_trp.metr_zal_start_godz,
    //    zlecenie_trp.metr_zal_end_data,
    //    zlecenie_trp.metr_zal_end_godz,
    //    zlecenie_trp.metr_zal_spozn,
    //    zlecenie_trp.metr_rozl_start_data,
    //    zlecenie_trp.metr_rozl_start_godz,
    //    zlecenie_trp.metr_rozl_end_data,
    //    zlecenie_trp.metr_rozl_end_godz,
    //    zlecenie_trp.metr_rozl_spozn,
    //    zlecenie_trp.metr_uch_przew,
    //    zlecenie_trp.metr_uch_kli,
    //    zlecenie_trp.metr_okoliczn,
    //    string_to_array(zlecenie_trp.metr_uch_przew_opis) AS metr_uch_przew_opis
    //   FROM zlecenie
    //     LEFT JOIN zlecenie_trp ON zlecenie_trp.id_zlec = zlecenie.id
    //     LEFT JOIN smartloc.zlecenie_monitorowane ON zlecenie_monitorowane.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego
    //     LEFT JOIN ( SELECT kontrahent.id,
    //            kontrahent.nazwa_skrocona
    //           FROM kontrahent) klienci ON klienci.id = zlecenie.klient_id
    //     LEFT JOIN ( SELECT kontrahent.id,
    //            kontrahent.nazwa_skrocona
    //           FROM kontrahent) przewoznicy ON przewoznicy.id = zlecenie.przewoznik_id
    //     LEFT JOIN ( SELECT adr_all_zaladunek.nr_zlec_naszego,
    //            array_to_string(array_agg(concat(adr_all_zaladunek.nazwa_firmy, ', ', adr_all_zaladunek.kod_1, adr_all_zaladunek.kod_2, ' ', adr_all_zaladunek.miasto, ', ', adr_all_zaladunek.ulica, ' ', adr_all_zaladunek.nr_domu, adr_all_zaladunek.nr_lokalu, ( SELECT
    //                        CASE
    //                            WHEN adr_all_zaladunek.uwagi IS NULL THEN ''::text
    //                            WHEN adr_all_zaladunek.uwagi::text = ''::text THEN ''::text
    //                            ELSE concat(' - UWAGA: ', adr_all_zaladunek.uwagi)
    //                        END AS concat))), 'zzz'::text) AS adres_razem
    //           FROM adr_all_zaladunek
    //          GROUP BY adr_all_zaladunek.nr_zlec_naszego) zalad_all_adr ON zlecenie_trp.nr_zlec_naszego = zalad_all_adr.nr_zlec_naszego
    //     LEFT JOIN ( SELECT adr_all_rozladunek.nr_zlec_naszego,
    //            array_to_string(array_agg(concat(adr_all_rozladunek.nazwa_firmy, ', ', adr_all_rozladunek.kod_1, adr_all_rozladunek.kod_2, ' ', adr_all_rozladunek.miasto, ', ', adr_all_rozladunek.ulica, ' ', adr_all_rozladunek.nr_domu, adr_all_rozladunek.nr_lokalu, ( SELECT
    //                        CASE
    //                            WHEN adr_all_rozladunek.uwagi IS NULL THEN ''::text
    //                            WHEN adr_all_rozladunek.uwagi::text = ''::text THEN ''::text
    //                            ELSE concat(' - UWAGA: ', adr_all_rozladunek.uwagi)
    //                        END AS concat))), 'zzz'::text) AS adres_razem
    //           FROM adr_all_rozladunek
    //          GROUP BY adr_all_rozladunek.nr_zlec_naszego) rozlad_all_adr ON zlecenie_trp.nr_zlec_naszego = rozlad_all_adr.nr_zlec_naszego
    //     LEFT JOIN ( SELECT adr_zaladunek.nr_zlec_naszego,
    //            adr_zaladunek.kolejnosc_dojazdu,
    //            adr_zaladunek.zrealizowane,
    //            adr_zaladunek.klient_start_data,
    //            adr_zaladunek.klient_start_godz,
    //            adr_zaladunek.klient_end_data,
    //            adr_zaladunek.klient_end_godz,
    //            adr_zaladunek.przew_start_data,
    //            adr_zaladunek.przew_start_godz,
    //            adr_zaladunek.przew_end_data,
    //            adr_zaladunek.przew_end_godz,
    //            adr_zaladunek.nazwa_firmy,
    //            adr_zaladunek.kod_1,
    //            adr_zaladunek.miasto
    //           FROM adr_zaladunek
    //          WHERE adr_zaladunek.kolejnosc_dojazdu = 1) zalad_1 ON zalad_1.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego
    //     LEFT JOIN ( SELECT adr_rozladunek.nr_zlec_naszego,
    //            adr_rozladunek.kolejnosc_dojazdu,
    //            adr_rozladunek.zrealizowane,
    //            adr_rozladunek.klient_start_data,
    //            adr_rozladunek.klient_start_godz,
    //            adr_rozladunek.klient_end_data,
    //            adr_rozladunek.klient_end_godz,
    //            adr_rozladunek.przew_start_data,
    //            adr_rozladunek.przew_start_godz,
    //            adr_rozladunek.przew_end_data,
    //            adr_rozladunek.przew_end_godz,
    //            adr_rozladunek.nazwa_firmy,
    //            adr_rozladunek.kod_1,
    //            adr_rozladunek.miasto
    //           FROM adr_rozladunek
    //          WHERE adr_rozladunek.kolejnosc_dojazdu = 1) rozlad_1 ON rozlad_1.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego
    //     LEFT JOIN ( SELECT zlec_adresy.id_zlec,
    //            zlec_adresy.zal_rozl,
    //            zlec_adresy.kolejnosc_dojazdu,
    //            zlec_adresy.klient_end_data,
    //            zlec_adresy.klient_end_godz,
    //            zlec_adresy.przew_end_data,
    //            zlec_adresy.przew_end_godz
    //           FROM zlec_adresy
    //          WHERE zlec_adresy.zrealizowane = false
    //          ORDER BY zlec_adresy.zal_rozl, zlec_adresy.kolejnosc_dojazdu
    //         LIMIT 1) nastepne_miejsce ON nastepne_miejsce.id_zlec = zlecenie_trp.id_zlec
    //     LEFT JOIN samochod ON samochod.sam_nr_rej::text = zlecenie.sam_nr_rej::text
    //     LEFT JOIN ( SELECT uzytkownik.id,
    //            uzytkownik.login
    //           FROM uzytkownik) sped_przew ON zlecenie.sped_auto = sped_przew.id
    //     LEFT JOIN ( SELECT uzytkownik.id,
    //            uzytkownik.login
    //           FROM uzytkownik) sped_klient ON zlecenie.sped_kli = sped_klient.id
    //     LEFT JOIN zlec_autoryzacja ON zlecenie.id = zlec_autoryzacja.id_zlec
    //     LEFT JOIN ( SELECT ke.id_zlec,
    //            max(ke.kli_end) AS date_time
    //           FROM ( SELECT zlec_adresy.id_zlec,
    //                    COALESCE(zlec_adresy.klient_end_data, zlec_adresy.klient_start_data, 'infinity'::date) + COALESCE(zlec_adresy.klient_end_godz, zlec_adresy.klient_start_godz, '23:59:59'::time without time zone) AS kli_end
    //                   FROM zlec_adresy
    //                  WHERE zlec_adresy.zal_rozl::text = 'rozladunek'::text) ke
    //          GROUP BY ke.id_zlec) kli_end_zlec ON zlecenie_trp.id_zlec = kli_end_zlec.id_zlec
    //     LEFT JOIN zlec_kierowca ON zlecenie.id = zlec_kierowca.id_zlec
    //  WHERE NOT zlecenie_trp.nr_zlec_naszego IS NULL
    //  ORDER BY zlecenie_trp.nr_zlec_naszego;
