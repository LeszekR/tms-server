package pl.shipping.server.feature.ferry.model

import jakarta.persistence.*
import pl.shipping.server.feature.location.model.ZipCode
import pl.shipping.server.feature.user.external.contractor.model.Contractor

@Entity
@Table(name = "prom_trasa")
data class FerryRoute(
    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "prom_trasa_id_seq")
    @SequenceGenerator(name = "prom_trasa_id_seq", sequenceName = "prom_trasa_id_seq", allocationSize = 1)
    val id: Short,

    @Column(name = "usunieta")
    val deleted: Boolean = false,

    @ManyToOne
    @JoinColumn(name = "posrednik_armat", referencedColumnName = "id")
    val intermediary: Contractor,

    @Column(name = "armator")
    val shipOwner: String,

    @Column(name = "kod_wyplyniecia")
    val departureCode: String,

    @Column(name = "port_wyplyniecia")
    val departurePort: String,

    @ManyToOne
    @JoinColumn(name = "kod_docelowy", referencedColumnName = "id")
    val destinationZipCode: ZipCode,

    @Column(name = "port_docelowy")
    val destinationPort: String
)

