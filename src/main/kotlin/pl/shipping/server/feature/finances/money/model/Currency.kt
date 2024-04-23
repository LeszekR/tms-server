package pl.shipping.server.feature.finances.money.model

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.math.BigDecimal

@Entity
@Table(name = "waluta")
data class Currency(
    @Id
    @Column(name = "waluta_skrot")
    val name: String,
    @Column(name= "kurs_dzis")
    val fxRate: BigDecimal? = null
)
