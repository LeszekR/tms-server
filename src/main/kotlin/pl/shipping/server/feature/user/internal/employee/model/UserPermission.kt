package pl.shipping.server.feature.user.internal.employee.model

import jakarta.persistence.*
import pl.shipping.server.config.security.model.UserRole

@Entity
@Table(name = "grupa_uprawnienia")
data class UserPermission(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Short? = null,
    @Column(name = "nazwa")
    @Enumerated(EnumType.STRING)
    val role: UserRole,
    @Column( name = "polisa_oc")
    val insurance: Boolean = false,
    @Column( name = "licencja")
    val license: Boolean = false,
    @Column( name = "przew_kj_stala")
    val constantQuality: Boolean = false,
    @Column( name = "przew_kj_tymcz")
    val temporaryQuality: Boolean = false, //todo
    @Column( name = "przew_prior_grozny")
    val dangerousShipper: Boolean = false,
    @Column( name = "limit_staly")
    val constantLimit: Boolean = false,
    @Column( name = "limit_tymcz")
    val temporaryLimit: Boolean = false,
    @Column( name = "kontrola_aut")
    val canCheckVehicles: Boolean = false,
    @Column( name = "term_zal_rozl")
    val canSetLoadingUnloading: Boolean = false,
    @Column( name = "bank_ksieg")
    val bankAccounting: Boolean = false,
    @Column( name = "autoryz_zlecenia")
    val canAuthorise: Boolean = false,
    @Column( name = "kli_chroniony")
    val securedClient: Boolean = false,
    @Column( name = "kli_prior")
    val priorityClient: Boolean = false,
    @Column( name = "biala_lista")
    val whitelisted: Boolean = false,
)