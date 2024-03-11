package pl.shipping.server.feature.user.external.client.controller

import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.feature.user.external.client.model.Client
import pl.shipping.server.feature.user.external.client.service.ClientService

@RestController
@RequestMapping("clients")
class ClientController(private val clientService: ClientService) {

    @GetMapping
    fun getList(): List<Client> {
        return clientService.getList()
    }
}