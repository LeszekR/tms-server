package pl.shipping.server.feature.assorted

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table

@Entity
@Table(name = "dostawca")
data class Supplier(

    @Id
    val id: Int,

    @Column(name = "nazwa_przel", length = 30)
    val carrierName: String?,  // 'przeł' might be short for 'przewoźnik' meaning 'carrier'

    @Column(name = "konto_pln")
    val accountPLN: String?,

    @Column(name = "konto_eur")
    val accountEUR: String?,

    @Column(name = "konto_gbp")
    val accountGBP: String?,

    @Column(name = "konto_sek")
    val accountSEK: String?,

    @Column(name = "konto_usd")
    val accountUSD: String?,

    @Column(name = "bank_bic")
    val bankBIC: String?,

    @Column(name = "bank_syst_przek")
    val bankTransferSystem: String?,  // 'syst_przek' could mean 'system przelewu' or 'transfer system'

    @Column(name = "bank_nazwa")
    val bankName: String?,

    @Column(name = "koszt_typ_walut")
    val costTypeCurrency: String?,  // 'typ_walut' translates to 'type of currencies'

    @Column(name = "koszt_wal_pln", nullable = false)
    val costCurrencyPLN: String,  // 'wal_pln' might stand for 'waluta PLN' or 'PLN currency'

    @Column(name = "dostawca_priorytet", nullable = false)
    val supplierPriority: Short = 2  // Defaulting to 2 as per table definition

    // Define relationships (@ManyToOne or @OneToMany) based on your business logic and other entities

)
