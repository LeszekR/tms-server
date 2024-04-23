package pl.shipping.server.feature.finances.money.model

import jakarta.persistence.*

@Entity
@Table(name = "enm_nasz_bank_konto")
data class CompanyBank(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Short? = null,
    @Column(name = "nazwa")
    val name: String,
)
