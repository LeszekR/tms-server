package pl.shipping.server.feature.dictionary.invoice.model

import jakarta.persistence.*

@Entity
@Table(name = "dictionary_enm_formprint_field_ingredient")
data class DictionaryFormPrintFieldIngredient(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int,

    @Column(name = "name", nullable = false)
    val name: String,
)