package pl.shipping.server.feature.assorted

import jakarta.persistence.*
import java.time.LocalDateTime

@Entity
@Table(name = "blokada_excel")
data class BlokadaExcel(

    @Id
    @Column(name = "plik", nullable = false)
    val plik: String,

    @Column(name = "uzytkownik", nullable = false)
    val uzytkownik: String,

    @Column(name = "czas_otwarcia", nullable = false)
    val czasOtwarcia: LocalDateTime

)
