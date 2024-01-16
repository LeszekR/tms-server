package pl.shipping.server.feature.assorted

import jakarta.persistence.Embeddable
import java.io.Serializable

@Embeddable
data class BlokadaKey(
    val tablica: String,
    val kluczRek: String
) : Serializable
