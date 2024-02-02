package pl.shipping.server.feature.assorted

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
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
