package pl.shipping.server.feature.user.driver

import com.fasterxml.jackson.annotation.JsonIgnore
import jakarta.persistence.*
import pl.shipping.server.feature.transport.model.ShipmentOrder

@Entity
@Table(name = "zlec_kierowca")
data class Driver (
    @Id
    @Column(name = "kier_id")
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private val id: Int,

    @Column(name = "kier_imie")
    private val firstName: String,

    @Column(name = "kier_nazw")
    private val lastName: String,

    @Column(name = "kier_dow")
    private val document: String,

    @Column(name = "kier_praw_jaz")
    private val drivingLicence: String,

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_zlec")
    @MapsId
    @JsonIgnore
    private val shipmentOrder: ShipmentOrder,
)