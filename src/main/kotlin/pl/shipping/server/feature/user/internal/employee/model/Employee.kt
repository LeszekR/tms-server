package pl.shipping.server.feature.user.internal.employee.model

import com.fasterxml.jackson.annotation.JsonIgnore
import jakarta.persistence.*
import java.util.*

@Entity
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
    val password: String = UUID.randomUUID().toString(), //generate random password

    @ManyToOne
    @JoinColumn(name = "grupa_id")
    val userPermission: UserPermission,

    @Column(name = "skasowany")
    val deactivated: Boolean = false,

    @Column(name = "email")
    val email: String,
)



