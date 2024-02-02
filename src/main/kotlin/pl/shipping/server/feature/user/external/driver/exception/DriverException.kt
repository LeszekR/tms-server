package pl.shipping.server.feature.user.external.driver.exception

import pl.shipping.server.config.exception.ClientException

class DriverException(message: String): ClientException(message)