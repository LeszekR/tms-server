package pl.shipping.server.feature.dictionary.templates.model

import jakarta.persistence.*
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryGroup
import pl.shipping.server.feature.dictionary.text.model.DictionaryText
import pl.shipping.server.feature.user.external.client.model.Client

@Entity
@Table(name = "dictionary_formprint_text_variable")
data class DictionaryTemplateVariable(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int,

    @ManyToOne(fetch = FetchType.LAZY, optional = false, cascade = [CascadeType.ALL])
    @JoinColumn(name = "dictionary_text_id", nullable = false)
    val dictionaryText: DictionaryText?,

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "formprint_field_id", nullable = false)
    val formPrintField: DictionaryGroup,

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    val customer: Client
)
