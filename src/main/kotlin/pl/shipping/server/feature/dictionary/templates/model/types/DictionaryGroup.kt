package pl.shipping.server.feature.dictionary.templates.model.types

import jakarta.persistence.*

@Entity
@Table(name = "dictionary_enm_formprint_field")
data class DictionaryGroup(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int,

    @Column(name = "name", nullable = false)
    val name: String,

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "formprint_id", nullable = false)
    val formPrint: DictionaryType
)