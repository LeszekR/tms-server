package pl.shipping.server.feature.transport.model

import com.fasterxml.jackson.annotation.JsonIgnore
import jakarta.persistence.*
import org.hibernate.annotations.LazyToOne
import org.hibernate.annotations.LazyToOneOption
import java.time.LocalDate
import java.time.LocalTime

@Entity
@Table(name = "zlecenie_trp")
data class ShipmentTrp(
    //todo what is trp?
    @Id
    @Column(name = "nr_zlec_naszego")
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @OneToOne(fetch = FetchType.LAZY)
    @MapsId
    @JoinColumn(name = "id_zlec")
    @LazyToOne(LazyToOneOption.NO_PROXY)
    @JsonIgnore
    val shipmentOrder: ShipmentOrder? = null,

    @Column(name = "rynek")
    val market: String? = null,

    @Column(name = "wlasc_samoch")
    val vehicleOwner: String? = null,

    @Column(name = "typ_nacz")
    val trailerType: String? = null,

    @Column(name = "ladunek")
    val cargo: String? = null,

    @Column(name = "nr_referencyjny")
    val referenceNumber: String? = null,

    @Column(name = "rej_zal_kod")
    val loadPostalCode: String? = null,

    @Column(name = "rej_zal_adr")
    val loadAddress: String? = null,

    @Column(name = "rej_zal_kli_end_data")
    val loadClientEndDate: LocalDate? = null,

    @Column(name = "rej_zal_kli_end_godz")
    val loadClientEndTime: LocalTime? = null,

    @Column(name = "rej_zal_przew_end_data")
    val loadCarrierEndDate: LocalDate? = null,

    @Column(name = "rej_zal_przew_end_godz")
    val loadCarrierEndTime: LocalTime? = null,

    @Column(name = "rej_rozl_kod")
    val unloadPostalCode: String? = null,

    @Column(name = "rej_rozl_adr")
    val unloadAddress: String? = null,

    @Column(name = "rej_rozl_kli_end_data")
    val unloadClientEndDate: LocalDate? = null,

    @Column(name = "rej_rozl_kli_end_godz")
    val unloadClientEndTime: LocalTime? = null,

    @Column(name = "rej_rozl_przew_end_data")
    val unloadCarrierEndDate: LocalDate? = null,

    @Column(name = "rej_rozl_przew_end_godz")
    val unloadCarrierEndTime: LocalTime? = null,
)