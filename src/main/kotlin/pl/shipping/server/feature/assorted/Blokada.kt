package pl.shipping.server.feature.assorted

import jakarta.persistence.*
import java.time.LocalDateTime

@Entity
@Table(name = "blokada")
data class Blokada(

    @EmbeddedId
    val id: BlokadaKey,

    @Column(name = "procpid", nullable = false)
    val procpid: Int,

    @Column(name = "backend_start", nullable = false)
    val backendStart: LocalDateTime

)
