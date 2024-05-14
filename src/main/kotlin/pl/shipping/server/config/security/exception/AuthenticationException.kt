package pl.shipping.server.config.security.exception

import pl.shipping.server.config.exception.throwables.ServerException

class AuthenticationException(message: String): ServerException(message)