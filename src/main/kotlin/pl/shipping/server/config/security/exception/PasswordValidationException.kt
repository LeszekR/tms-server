package pl.shipping.server.config.security.exception

import pl.shipping.server.config.exception.ClientException

class PasswordValidationException(message: String) : ClientException(message)