package pl.shipping.server.feature.dictionary.text.model

import jakarta.persistence.*

@Entity
@Table(name = "dictionary_text")
data class DictionaryText(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Column(name = "text_pl", nullable = false, unique = true)
    val textPl: String,

    @Column(name = "text_en", nullable = false, unique = true)
    val textEn: String,
)