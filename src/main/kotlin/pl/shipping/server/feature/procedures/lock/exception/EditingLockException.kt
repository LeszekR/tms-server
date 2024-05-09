package pl.shipping.server.feature.procedures.lock.exception

import pl.shipping.server.config.exception.throwables.ClientException

class EditingLockException(message: String): ClientException(message)