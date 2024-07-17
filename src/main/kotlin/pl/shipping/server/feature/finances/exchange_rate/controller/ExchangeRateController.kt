package pl.shipping.server.feature.finances.exchange_rate.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.finances.exchange_rate.dto.ExchangeRateSaveDto
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.service.ExchangeRateService
import java.time.LocalDate

@RestController
@RequestMapping("exchange-rates")
class ExchangeRateController(private val exchangeRateService: ExchangeRateService) {

    @GetMapping
    fun getList(@RequestParam("from", required = false) from: LocalDate?): List<ExchangeRate> {
        return exchangeRateService.getList(from ?: LocalDate.now().minusYears(1))
    }

    @PostMapping
    fun save(@RequestBody dto: ExchangeRateSaveDto) {
        exchangeRateService.save(dto)
    }

    @PostMapping("refresh")
    fun refreshRates(): Map<Currency, List<ExchangeRate>> {
        return exchangeRateService.getNewDataFromSourceApi()
            .groupBy { it.currency }
    }
}