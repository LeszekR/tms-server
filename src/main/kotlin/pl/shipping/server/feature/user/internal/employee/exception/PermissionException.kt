package pl.shipping.server.feature.user.internal.employee.exception

import pl.shipping.server.config.exception.ClientException

class PermissionException(message: String): ClientException(message)