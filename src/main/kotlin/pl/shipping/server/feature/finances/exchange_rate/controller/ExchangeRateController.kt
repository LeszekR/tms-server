package pl.shipping.server.feature.finances.exchange_rate.controller

import org.springframework.web.bind.annotation.*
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
    fun upsert(@RequestBody rate: ExchangeRate): ExchangeRate {
        return exchangeRateService.upsert(rate)
    }

    @PostMapping("refresh")
    fun refreshRates(): List<ExchangeRate> {
        return exchangeRateService.performDataUpdate()
    }
}