package pl.shipping.server.feature.transport.model

import jakarta.persistence.*
import java.util.stream.Stream

@Entity
@Table(name = "enm_typ_zlecenia")
data class ShipmentType(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Short? = null,

    @Column(name = "nazwa", unique = true)
    val name: String

) {
    companion object {
        const val trp = "trp"
        const val prm = "prm"
        const val tmp_trp = "tmp_trp"
        const val tmp_prm = "tmp_prm"
        const val anlw_trp = "anlw-trp"
        const val anlw_prm = "anlw-prm"

        fun getAll(): Stream<String> {
            return Stream.of(trp, prm, tmp_trp, tmp_prm, anlw_prm, anlw_trp)
        }
    }
}