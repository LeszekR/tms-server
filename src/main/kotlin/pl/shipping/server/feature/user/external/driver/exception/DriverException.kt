package pl.shipping.server.feature.user.external.driver.exception

import pl.shipping.server.config.exception.throwables.ClientException

class DriverException(message: String): ClientException(message)