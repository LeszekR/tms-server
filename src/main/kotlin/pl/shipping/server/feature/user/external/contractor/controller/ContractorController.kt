package pl.shipping.server.feature.user.external.contractor.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.user.external.contractor.model.Contractor
import pl.shipping.server.feature.user.external.contractor.service.ContractorService

@RestController
@RequestMapping("contractors")
class ContractorController(private val contractorService: ContractorService) {

    @GetMapping
    fun getList(@RequestParam(required = false, defaultValue = "true") activeOnly: Boolean): List<Contractor> {
        return contractorService.getList(activeOnly)
    }

    @PostMapping
    fun upsert(@RequestBody contractor: Contractor): Contractor {
        return contractorService.upsert(contractor)
    }

    @DeleteMapping("{id}")
    fun deactivate(@PathVariable id: Int) {
        contractorService.deactivate(id)
    }
}