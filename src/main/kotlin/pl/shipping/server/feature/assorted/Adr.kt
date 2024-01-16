package pl.shipping.server.feature.assorted

import jakarta.persistence.*

@Entity
@Table(name = "adr")
data class Adr(

    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "adr_id_seq")
    @SequenceGenerator(name = "adr_id_seq", sequenceName = "public.adr_id_seq", allocationSize = 1)
    val id: Int,

    @Column(name = "poz_porz", nullable = false, unique = true)
    val orderPosition: Int,

    @Column(name = "adr_nazw", nullable = false, unique = true, length = 16)
    val name: String,

    @Column(name = "adr_opis", nullable = false, unique = true, length = 100)
    val description: String

)