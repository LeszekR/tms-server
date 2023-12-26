package pl.shipping.server.feature.location.model

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table

@Entity
@Table(name = "kraj")
data class Country(
    @Id
    val id: String,
    @Column(name = "nazwa")
    val name: String,
    @Column(name = "kraj_id")
    val countryCode: String,
    @Column(name = "vat_nr_format")
    val vatFormatting: String? = null,
)
