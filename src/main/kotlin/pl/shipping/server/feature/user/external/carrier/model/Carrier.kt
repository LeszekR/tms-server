package pl.shipping.server.feature.user.external.carrier.model

import jakarta.persistence.*
import pl.shipping.server.feature.user.external.contractor.model.Contractor
import java.time.LocalDate

@Entity
@Table(name = "przewoznik")
data class Carrier(
    @Id
    val id: Int?,
    @OneToOne
    @JoinColumn(name = "id")
    val contractor: Contractor,
    @Column(name  = "kj_stala")
    val kjConstant: Int = 2,
    @Column(name  = "grozny")
    val dangerous: Boolean = false,
    @Column(name  = "uwagi")
    val comments: String? = null,
    @Column(name  = "tabor_pos")
    val fleet: String,
    @Column(name  = "kj_tymcz")
    val kjTemporary: Short,
    @Column(name  = "kj_tymcz_term")
    val kjTemporaryDate: LocalDate,
    @Column(name  = "aktywny")
    val active: Boolean = true,
)