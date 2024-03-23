package pl.shipping.server.feature.transport.model

import jakarta.persistence.*
import java.time.LocalDateTime

@Entity
@Table(name = "zlecenie")
data class ShipmentOrder (
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Column(name = "nr_kor")
    val correctiveInvoiceNumber: Short? = null,

    @Column(name = "nr_tymcz")
    val temporaryNumber: Int? = null,

    @Column(name = "zlec_typ")
    val type: String,

    @Column(name = "data_wyst")
    val published: LocalDateTime = LocalDateTime.now(),

    @Column(name = "data_utworz")
    val created: LocalDateTime = LocalDateTime.now(),

    @Column(name = "data_anl")
    val cancellationDate: LocalDateTime? = null,

    @Column(name = "klient_id")
    val customerId: Int? = null,

    @Column(name = "przewoznik_id")
    val carrierId: Int? = null,

    @Column(name = "podwykon_id")
    val subContractorId: Int? = null,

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

    val minus: Boolean? = false,
)
