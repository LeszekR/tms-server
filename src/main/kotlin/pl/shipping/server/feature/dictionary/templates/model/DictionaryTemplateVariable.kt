package pl.shipping.server.feature.dictionary.templates.model

import jakarta.persistence.*
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryGroup
import pl.shipping.server.feature.dictionary.text.model.DictionaryText

@Entity
@Table(name = "dictionary_formprint_text_variable")
data class DictionaryTemplateVariable(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @ManyToOne(fetch = FetchType.LAZY, optional = false, cascade = [CascadeType.ALL])
    @JoinColumn(name = "dictionary_text_id", nullable = false)
    val dictionaryText: DictionaryText,

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "formprint_field_id", nullable = false)
    val formPrintField: DictionaryGroup,

    @Column(name = "formprint_field_ingredient_id")
    val formprintFieldIngredientId: Int?,

    @Column(name = "customer_id")
    val customerId: Int?
)
