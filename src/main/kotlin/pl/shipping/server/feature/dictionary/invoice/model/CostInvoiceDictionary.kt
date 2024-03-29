package pl.shipping.server.feature.dictionary.invoice.model

import jakarta.persistence.*
import pl.shipping.server.feature.dictionary.text.model.DictionaryText

@Entity
@Table(name = "dictionary_inv_entry_cost")
data class CostInvoiceDictionary(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @OneToOne(fetch = FetchType.LAZY, optional = false, cascade = [CascadeType.ALL])
    @JoinColumn(name = "dictionary_text_id", nullable = false, unique = true)
    val dictionaryText: DictionaryText,

    @Column(name = "inv_entry_category_id", nullable = false)
    val invoiceEntryCategory: Int
)

