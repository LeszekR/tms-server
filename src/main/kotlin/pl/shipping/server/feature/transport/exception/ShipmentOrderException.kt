package pl.shipping.server.feature.transport.exception

import java.rmi.ServerException

class ShipmentOrderException(message: String): ServerException(message)