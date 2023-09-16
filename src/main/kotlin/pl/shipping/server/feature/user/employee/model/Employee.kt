package pl.shipping.server.feature.user.employee.model

import com.fasterxml.jackson.annotation.JsonIgnore
import jakarta.persistence.*
import lombok.Data
import pl.shipping.server.feature.device.model.Device
import pl.shipping.server.feature.user.role.model.UserRole
import java.time.LocalDateTime

@Entity
@Data
@Table(name = "uzytkownik")
data class Employee(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Column(name = "imie")
    val firstName: String,

    @Column(name = "nazwisko")
    val lastName: String,

    @Column(name = "login")
    val login: String,

    @Column(name = "haslo")
    @JsonIgnore
    val password: String,

    @Column(name = "spedytor")
    val isShipper: Boolean = true,

    @Column(name = "skasowany")
    val deactivated: Boolean = false,

    @ManyToOne
    @JoinColumn(name = "grupa_id")
    val userRole: UserRole,

    @Column(name = "gsm_sluzbowy")
    val officeCellPhone: String? = null,

    @Column(name = "gsm_prywatny")
    val privateCellPhone: String? = null,

    @Column(name = "tel_domowy")
    val privatePhone: String? = null,

    @Column(name = "email")
    val email: String,

    @Column(name = "nied_gsm_od")
    val noGsmFrom: LocalDateTime? = null,

    @Column(name = "nied_gsm_do")
    val noGsmTo: LocalDateTime? = null,

    @ManyToOne
    @JoinColumn(name = "urzadzenie_id")
    val device: Device? = null,

    //todo field not used...
    // grupauzytkownikow_id,

    @Column(name = "filtry")
    val filters: String? = null,

    @Column(name = "konfiguracja")
    val config: String? = null,
)



