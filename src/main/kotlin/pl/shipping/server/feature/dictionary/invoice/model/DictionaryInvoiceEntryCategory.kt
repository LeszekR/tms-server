package pl.shipping.server.feature.dictionary.invoice.model

import jakarta.persistence.*

@Entity
@Table(name = "dictionary_inv_entry_category")
data class DictionaryInvoiceEntryCategory(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Column(name = "name", nullable = false, unique = true)
    val name: String,

    @Column(name = "is_sale", nullable = false)
    val isSale: Boolean,

    @Column(name = "bookkeeping_account", nullable = false, unique = false)
    val bookkeepingAccount: String
)

