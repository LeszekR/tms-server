package pl.shipping.server.feature.company.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.config.security.annotations.AuthorizeOwner
import pl.shipping.server.feature.company.dto.CompanyDetailsDto
import pl.shipping.server.feature.company.service.CompanyDetailsService

@RestController
@RequestMapping("company-details")
class CompanyDetailsController(private val service: CompanyDetailsService) {

    @GetMapping
    fun get(): CompanyDetailsDto? {
        return service.getDetails()
    }

    @AuthorizeOwner
    @PostMapping
    fun save(@RequestBody companyDetails: CompanyDetailsDto) {
        service.saveDetails(companyDetails)
    }
}