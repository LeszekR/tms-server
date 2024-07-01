package pl.shipping.server.feature.company.model


/**
 * In the future it can be used to determine language, currency used by the client
 * */
enum class SupportedCountry(val currency: Currency) {
    PL(Currency.PLN);

    companion object {
        val values: Map<String, SupportedCountry> = values().associateBy { it.name }
    }
}