package pl.shipping.server.feature.procedures.lock.model

import jakarta.persistence.*
import java.time.LocalDateTime

@Entity
@Table(name = "blokada_spring")
data class EditingLock(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Column(name = "tablica", nullable = false)
    val tableName: String,

    @Column(name = "encja_id", nullable = false)
    val entityId: Int,

    @Column(name = "uzytkownik", nullable = false)
    val userName: String,

    @Column(name = "start_blokady", nullable = false, updatable = false)
    val lockStart: LocalDateTime = LocalDateTime.now(),

    @Column(name = "koniec_blokady", nullable = false)
    val lockEnd: LocalDateTime
)