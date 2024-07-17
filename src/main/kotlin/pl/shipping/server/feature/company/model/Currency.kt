package pl.shipping.server.feature.company.model


enum class Currency {
    PLN, GBP, SEK, EUR;

    companion object {
        val handledCurrencies: Set<Currency> = Currency.values().toSet()
    }
}