package pl.shipping.server.feature.location.model

import jakarta.persistence.*

@Entity
@Table(name = "kod_poczt_1")
data class ZipCode(
    @Id
    val id: String,

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "kraj_id", referencedColumnName = "kraj_id", nullable = false)
    val country: Country,

    @Column(name = "kp1_kod", nullable = false)
    val zipCode: String
)
