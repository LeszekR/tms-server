package pl.shipping.server.feature.location.model

import jakarta.persistence.*

@Entity
@Table(name = "kod_poczt_1")
data class ZipCode(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: String? = null,
    @ManyToOne(cascade = [CascadeType.PERSIST])
    @JoinColumn(name = "kraj_id", referencedColumnName = "kraj_id")
    val country: Country,
    @Column(name = "kp1_kod")
    val zipCode1: String,
)
