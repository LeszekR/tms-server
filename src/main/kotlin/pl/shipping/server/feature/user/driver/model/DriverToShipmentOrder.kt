package pl.shipping.server.feature.user.driver.model

import jakarta.persistence.*
import pl.shipping.server.feature.transport.model.ShipmentOrder

@Entity
@Table(name = "zlec_kierowca")
data class DriverToShipmentOrder(
    @Id
    @Column(name = "kier_id")
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Column(name = "kier_imie")
    val firstName: String,

    @Column(name = "kier_nazw")
    val lastName: String,

    @Column(name = "kier_dow")
    val document: String,

    @Column(name = "kier_praw_jaz")
    val drivingLicence: String,

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_zlec")
    @MapsId
    val shipmentOrder: ShipmentOrder,
)