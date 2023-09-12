package pl.shipping.server.feature.user.employee.model

import com.fasterxml.jackson.annotation.JsonIgnore
import jakarta.persistence.*
import lombok.Data
import org.springframework.security.core.GrantedAuthority
import org.springframework.security.core.authority.SimpleGrantedAuthority
import org.springframework.security.core.userdetails.UserDetails
import pl.shipping.server.feature.user.role.model.UserRole

@Entity
@Data
@Table(name = "uzytkownik")
data class Employee(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Column(nullable = false, name = "imie")
    val firstName: String,

    @Column(nullable = false, name = "nazwisko")
    val lastName: String,

    @Column(nullable = false, name = "login")
    val login: String,

    @Column(nullable = false, name = "haslo")
    @JsonIgnore
    private val password: String,

    @Column(nullable = false, name = "spedytor")
    val isShipper: Boolean = true,

    @Column(nullable = false, name = "skasowany")
    val deactivated: Boolean = false, //todo complete entity

    @ManyToOne
    @JoinColumn(name = "grupa_id")
    val userRole: UserRole


    // , gsm_sluzbowy, gsm_prywatny, tel_domowy, email, nied_gsm_od, nied_gsm_do, urzadzenie_id, grupauzytkownikow_id, filtry, konfiguracja)
): UserDetails {
    override fun getAuthorities(): MutableCollection<out GrantedAuthority> {
        return mutableListOf(SimpleGrantedAuthority(userRole.name))
    }

    override fun getPassword(): String {
        return password
    }

    override fun getUsername(): String {
        return login
    }

    override fun isAccountNonExpired(): Boolean {
      return true
    }

    override fun isAccountNonLocked(): Boolean {
        return true
    }

    override fun isCredentialsNonExpired(): Boolean {
        return true
    }

    override fun isEnabled(): Boolean {
      return !deactivated
    }

}



