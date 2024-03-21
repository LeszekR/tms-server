package pl.shipping.server.feature.user.external.customer.model

import jakarta.persistence.*
import pl.shipping.server.feature.user.external.contractor.model.Contractor

@Entity
@Table(name = "klient")
data class Customer(
    @Id
    val id: Int? = null,

    @OneToOne(cascade = [CascadeType.MERGE])
    @MapsId
    @JoinColumn(name = "id")
    val contractor: Contractor,

    @Column(name = "klient_priorytet", nullable = false)
    val clientPriority: Short = 2,

    @Column(name = "klient_kj")
    val clientKj: Int? = null,

    @Column(name = "ochrona", nullable = false)
    val protection: Boolean = false,

    @Column(name = "uwagi")
    val comments: String? = null,

    @Column(name = "tabor_wym")
    val fleetRequirement: String? = null,

    @Column(name = "kontr_aut_zmin1", nullable = false)
    val contractAutoDecrease1: Boolean = false,

    @Column(name = "kontr_aut_z0", nullable = false)
    val contractAutoZero: Boolean = false,

    @Column(name = "kontr_aut_zplu1", nullable = false)
    val contractAutoIncrease1: Boolean = false,

    @Column(name = "kontr_aut_rmin1", nullable = false)
    val contractAutoRDecrease1: Boolean = false,

    @Column(name = "kontr_aut_r0", nullable = false)
    val contractAutoRZero: Boolean = false,

    @Column(name = "kontr_aut_rplu1", nullable = false)
    val contractAutoRIncrease1: Boolean = false,

    @Column(name = "klient_pl_zagr", nullable = false)
    val clientForeignExchange: String,

    @Column(name = "sprzed_waluta")
    val saleCurrency: String? = null,

    @Column(name = "sprzed_typ_walut")
    val saleCurrencyType: String? = null,

    @Column(name = "plat_term_typ")
    val paymentTermType: String? = null,

    @Column(name = "plat_term_dni")
    val paymentTermDays: Int? = null,

    @Column(name = "aktywny", nullable = false)
    val active: Boolean = true,

    @Column(name = "wymaga_kierowce", nullable = false)
    val requiresDriver: Boolean = false,

    @Column(name = "wymaga_nr_rej", nullable = false)
    val requiresRegistrationNumber: Boolean? = false,

    @Column(name = "nasz_bank_pln", nullable = false)
    val ourBankPLN: String = "Citi",

    @Column(name = "nasz_bank_eur", nullable = false)
    val ourBankEUR: String = "Citi",

    @Column(name = "nasz_bank_gbp", nullable = false)
    val ourBankGBP: String = "Citi",

    @Column(name = "nasz_bank_sek", nullable = false)
    val ourBankSEK: String = "Citi",

    @Column(name = "term_zal_wymagany", nullable = false)
    val prepaymentTermRequired: Short? = 0,

    @Column(name = "term_rozl_wymagany", nullable = false)
    val settlementTermRequired: Short? = 0,

    @Column(name = "max_spozn_metryki", nullable = false)
    val maxDelayMetrics: Int? = 0,

    @Column(name = "data_wal_transp", nullable = false)
    val transportCurrencyDate: String,

    @Column(name = "data_wal_zwyk", nullable = false)
    val regularCurrencyDate: String
)
