package pl.shipping.server.feature.ferry.exception

import pl.shipping.server.config.exception.throwables.ClientException

class FerryException(message: String): ClientException(message)