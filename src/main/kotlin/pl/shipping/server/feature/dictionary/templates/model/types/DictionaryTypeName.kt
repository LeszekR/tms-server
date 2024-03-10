package pl.shipping.server.feature.dictionary.templates.model.types

enum class DictionaryTypeName(val value: String) {
    CUSTOMER("customer"),
    ORDER_TRP("order-trp"),
    ORDER_TRP_FROM_CUSTOMER("order-trp-from-customer"),
    ORDER_TRP_FOR_CARRIER("order-trp-for-carrier"),
    ORDER_TRP_CONFIRMATION("order-trp-confirmation"),
    POI("poi"),
    MAIL("mail"),
    INVOICE_SALE("invoice-sale"),
    INVOICE_COST("invoice-cost"),
    PAYMENT_DEMAND("payment-demand");

    companion object {
        fun fromValue(value: String): DictionaryTypeName? = values().find { it.value == value }
    }
}
