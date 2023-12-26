package pl.shipping.server.feature.location.model

import jakarta.persistence.*

@Entity
@Table(name = "miasto")
data class City(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,
    @Column(name = "nazwa")
    val name: String,
)