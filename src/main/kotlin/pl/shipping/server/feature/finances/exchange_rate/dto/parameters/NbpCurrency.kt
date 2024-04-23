package pl.shipping.server.feature.finances.exchange_rate.dto.parameters

enum class NbpCurrency {
    SEK, GBP, EUR;

    companion object {
        val handledCurrencies: Set<String> = NbpCurrency.values().map { it.name }.toSet()
    }
}