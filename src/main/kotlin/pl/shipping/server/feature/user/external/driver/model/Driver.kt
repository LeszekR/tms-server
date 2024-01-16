package pl.shipping.server.feature.user.external.driver.model

import jakarta.persistence.*
import pl.shipping.server.feature.messaging.model.MailingHistory
import java.time.LocalDateTime

@Entity
@Table(name = "kierowca")
data class Driver(
    @Id
    @Column(name = "id")
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,
    @Column(name = "skasowany")
    val deleted: Boolean = false,
    @Column(name = "czas_ost_wykorz")
    val lastUsed: LocalDateTime? = null,
    @Column(name = "uwagi")
    val comments: String? = null,
    @Column(name = "imie")
    val firstName: String,
    @Column(name = "nazwisko")
    val lastName: String,
    @Column(name = "dow_os")
    val document: String,
    @Column(name = "prawo_jaz")
    val drivingLicence: String,
    @ManyToOne(cascade = [CascadeType.ALL])
    @JoinColumn(name = "rodo_email_id")
    val mailingHistory: MailingHistory? = null
)
