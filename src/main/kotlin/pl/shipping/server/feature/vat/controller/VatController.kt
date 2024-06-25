package pl.shipping.server.feature.vat.controller

import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.feature.vat.dto.BusinessEntityDto
import pl.shipping.server.feature.vat.dto.vatinfo.ViesResponseDto
import pl.shipping.server.feature.vat.service.VatInfoService

@RestController
@RequestMapping("vat-info")
class VatController(private val vatInfoService: VatInfoService) {

    @PostMapping("/vies")
    fun checkInVies(@RequestBody businessEntityDto: BusinessEntityDto): ViesResponseDto? {
        return vatInfoService.getDataFromVies(businessEntityDto)
    }
}
