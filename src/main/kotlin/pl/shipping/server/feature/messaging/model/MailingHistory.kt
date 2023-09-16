package pl.shipping.server.feature.messaging.model

import jakarta.persistence.*
import java.time.LocalDateTime

@Entity
@Table(name = "email_wysl")
data class MailingHistory(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,
    @Column(name = "czas_wysl")
    val sentAt: LocalDateTime = LocalDateTime.now(),
    @Column(name = "nadawca_mail")
    val from: String,
    @Column(name = "odbiorca_mail")
    val to: String,
    @Column(name = "mail_folder")
    val folder: String,
)
