package pl.shipping.server.feature.user.external.client.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.external.client.model.Client
import pl.shipping.server.feature.user.external.client.repository.ClientRepository

@Service
class ClientService(private val clientRepository: ClientRepository) {
    fun getList(): List<Client> {
       return clientRepository.findAll()
    }
}