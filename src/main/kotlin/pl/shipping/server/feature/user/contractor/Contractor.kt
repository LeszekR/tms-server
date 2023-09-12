package pl.shipping.server.feature.user.contractor

import jakarta.persistence.*

@Entity
@Table(name = "kontrahent")
data class Contractor(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private val id: Int,
    @Column(name = "nazwa_skrocona")
    private val shortName: String
)