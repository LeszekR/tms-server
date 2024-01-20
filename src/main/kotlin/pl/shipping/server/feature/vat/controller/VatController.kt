package pl.shipping.server.feature.vat.controller

import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.feature.vat.service.VatService

@RestController
@RequestMapping("vat")
class VatController(private val vatService: VatService) {

    @GetMapping("{vatId}")
    fun checkContractor(@PathVariable("vatId") vatId: String): Boolean {
        return  vatService.checkVat(vatId)
    }
}
