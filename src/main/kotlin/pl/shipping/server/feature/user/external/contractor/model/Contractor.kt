package pl.shipping.server.feature.user.external.contractor.model

import jakarta.persistence.*
import pl.shipping.server.feature.user.external.contractor.model.Address
import java.time.LocalDate
import java.time.LocalDateTime

@Entity
@Table(name = "kontrahent")
data class Contractor(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,
    @Column(name = "skasowany")
    val deleted: Boolean,
    @Column(name = "czas_utworz", updatable = false)
    val created: LocalDate = LocalDate.now(),
    @Column(name = "czas_ost_wykorz")
    val lastUsed: LocalDateTime,
    @Column(name = "nazwa_skrocona")
    val shortName: String,
    @Column(name = "jezyk")
    val language: String,
    @Column(name = "rynki")
    val markets: String,
    @Column(name = "uwagi")
    val comments: String? = null,
    @Column(name = "nr_rejestrowy_typ")
    val identificationType: String? = null,
    @Column(name = "nr_rejestrowy")
    val identification: String? = null,
    @Column(name = "vat_nr")
    val vatId: String,
    @Column(name = "vat_aktual")
    val vatUpToDate: Boolean = true,
    @Column(name = "vat_weryf_czas")
    val vatVerificationDate: LocalDateTime,
    @Column(name = "symf_nazwa")
    val symfName: String,
    @Column(name = "symf_konto_rozrach")
    val symfAccount: String? = null,
    @Column(name = "nazwa_lim")
    val limName: String? = null,
    @OneToOne(cascade = [CascadeType.ALL])
    @JoinColumn(name = "id_adres_siedz")
    val office: Address,
    @OneToOne(cascade = [CascadeType.ALL])
    @JoinColumn(name = "id_adres_krsp")
    val contactAddress: Address,
)