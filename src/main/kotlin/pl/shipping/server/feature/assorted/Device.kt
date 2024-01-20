package pl.shipping.server.feature.assorted

import jakarta.persistence.*

@Entity
@Table(name = "urzadzenie")
data class Device(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: String? = null,

    @Column(name = "ip_stacji")
    val ip: String,
)
