package pl.shipping.server.feature.transport.exception

import pl.shipping.server.config.exception.ClientException

class ShipmentOrderException(message: String): ClientException(message)