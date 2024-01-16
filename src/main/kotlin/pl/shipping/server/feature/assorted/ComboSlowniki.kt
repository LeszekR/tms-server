package pl.shipping.server.feature.assorted

import jakarta.persistence.*

@Entity
@Table(name = "combo_slowniki")
data class ComboSlowniki(

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val itemId: Int,

    @Column(name = "combo", nullable = false)
    val combo: String,

    @Column(name = "poz_porz", nullable = false)
    val pozPorz: Short,

    @Column(name = "item_tekst", nullable = false)
    val itemTekst: String

)
