package pl.shipping.server.feature.user.external.client.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.external.client.model.Client


interface ClientRepository: JpaRepository<Client, Int> {
}
