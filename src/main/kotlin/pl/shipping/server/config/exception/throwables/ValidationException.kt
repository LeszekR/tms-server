package pl.shipping.server.config.exception.throwables

class ValidationException(val fieldErrors: Map<String, String>): RuntimeException() {
    companion object {
        const val DUPLICATED_VALUE_MESSAGE_PL = "Już istnieje taka wartość"
    }
}
