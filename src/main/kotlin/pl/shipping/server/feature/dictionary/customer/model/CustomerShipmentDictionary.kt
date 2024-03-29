package pl.shipping.server.feature.dictionary.customer.model

import jakarta.persistence.*
import pl.shipping.server.feature.dictionary.text.model.DictionaryText

@Entity
@Table(name = "dictionary_ordertrp_extra_page")
data class CustomerShipmentDictionary(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @ManyToOne(fetch = FetchType.LAZY, optional = false, cascade = [CascadeType.ALL])
    @JoinColumn(name = "dictionary_text_id", nullable = false)
    val dictionaryText: DictionaryText,

    @Column(name = "customer_id")
    val customerId: Int,

    @Column(name = "formprint_field_ingredient_id")
    val fieldIngredientId: Int
)

