package pl.shipping.server.feature.user.external.client.model

import jakarta.persistence.*
import pl.shipping.server.feature.money.model.CompanyBank
import pl.shipping.server.feature.money.model.InvoiceExchangeType
import pl.shipping.server.feature.user.external.contractor.model.Contractor

@Entity
@Table(name = "klient")
data class Client(
    @Id
    val id: Int? = null,
    @OneToOne(cascade = [CascadeType.PERSIST])
    @JoinColumn(name = "id")
    val contractor: Contractor,
    @Column(name = "klient_priorytet")
    val priority: Short = 2,
    @Column(name = "klient_kj")
    val clientKj: Int? = null,
    @Column(name = "ochrona")
    val secured: Boolean = false,
    @Column(name = "uwagi")
    val comments: String? = null,
    @Column(name = "tabor_wym")
    val taborWym: String? = null,
    @Column(name = "kontr_aut_zmin1")
    val vehicleControllZmin1: Boolean = false,
    @Column(name = "kontr_aut_z0")
    val vehicleControllZ0: Boolean = false,
    @Column(name = "kontr_aut_zplu1")
    val vehicleControllZplus1: Boolean = false,
    @Column(name = "kontr_aut_rmin1")
    val vehicleControllRminus1: Boolean = false,
    @Column(name = "kontr_aut_r0")
    val vehicleControllR0: Boolean = false,
    @Column(name = "kontr_aut_rplu1")
    val vehicleControllRplus1: Boolean = false,
    @Column(name = "klient_pl_zagr")
    val origin: String,
    @Column(name = "sprzed_waluta")
    val usedCurrency: String? = null,
    @ManyToOne
    @JoinColumn(name = "sprzed_typ_walut")
    val usedCurrencyType: InvoiceExchangeType? = null,
    @Column(name = "plat_term_typ")
    val paymentType: String? = null,
    @Column(name = "plat_term_dni")
    val paymentDays: Int? = null,
    @Column(name = "aktywny")
    val active: Boolean = true,
    @Column(name = "wymaga_kierowce")
    val requiresDriver: Boolean = false,
    @Column(name = "wymaga_nr_rej")
    val requiresVehicleRegistration: Boolean = true,
    @ManyToOne(optional = false)
    @JoinColumn(name = "nasz_bank_pln", referencedColumnName = "nazwa")
    val bankPln: CompanyBank,
    @ManyToOne(optional = false)
    @JoinColumn(name = "nasz_bank_eur", referencedColumnName = "nazwa")
    val bankEur: CompanyBank,
    @ManyToOne(optional = false)
    @JoinColumn(name = "nasz_bank_gbp", referencedColumnName = "nazwa")
    val bankGbp: CompanyBank,
    @ManyToOne(optional = false)
    @JoinColumn(name = "nasz_bank_sek", referencedColumnName = "nazwa")
    val bankSek: CompanyBank,
    @Column(name = "term_zal_wymagany")
    val requiredLoad: Short = 0,
    @Column(name = "term_rozl_wymagany")
    val requiredUnload: Short = 0,
    @Column(name = "max_spozn_metryki")
    val maxDelay: Int = 0,
    @Column(name = "data_wal_transp")
    val dateForTransport: String,
    @Column(name = "data_wal_zwyk")
    val dateForZwyk: String,
)
