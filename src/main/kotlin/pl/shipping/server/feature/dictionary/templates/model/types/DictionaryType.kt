package pl.shipping.server.feature.dictionary.templates.model.types

import jakarta.persistence.*

@Entity
@Table(name = "dictionary_enm_formprint")
data class DictionaryType(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int,

    @Column(name = "name")
    val name: DictionaryTypeName
)

