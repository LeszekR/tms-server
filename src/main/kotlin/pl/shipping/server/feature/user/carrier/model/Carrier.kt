package pl.shipping.server.feature.user.carrier.model

import jakarta.persistence.*

@Entity
@Table(name = "przewoznik")
data class Carrier(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int?
)