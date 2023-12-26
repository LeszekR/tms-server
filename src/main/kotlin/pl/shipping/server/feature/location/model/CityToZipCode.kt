package pl.shipping.server.feature.location.model

import jakarta.persistence.*


@Entity
@Table(name = "miasto_kod_poczt_1")
data class CityToZipCode(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,
    @ManyToOne
    @JoinColumn(name = "miasto_id")
    val city: City,
    @ManyToOne
    @JoinColumn(name = "kod_poczt_1_id")
    val zipCode: ZipCode
)