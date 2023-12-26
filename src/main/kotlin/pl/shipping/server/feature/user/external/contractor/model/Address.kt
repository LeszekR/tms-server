package pl.shipping.server.feature.user.external.contractor.model

import jakarta.persistence.*
import pl.shipping.server.feature.location.model.CityToZipCode
import java.math.BigDecimal

@Entity
@Table(name = "adres")
data class Address(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,
    @Column(name = "nazwa_firmy_pelna")
    val name: String,
    @ManyToOne
    @JoinColumn(name= "id_miasto_kod1")
    val cityToZipCode: CityToZipCode,
    @Column(name = "kod_2")
    val zipCode2: String,
    @Column(name = "ulica")
    val street: String,
    @Column(name = "nr_domu")
    val building: String,
    @Column(name = "nr_lokalu")
    val apartment: String? = null,
    @Column(name = "x")
    val x: BigDecimal? = null,
    @Column(name = "y")
    val y: BigDecimal? = null,
)