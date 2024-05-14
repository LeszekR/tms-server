package pl.shipping.server.feature.user.internal.employee.exception

import pl.shipping.server.config.exception.throwables.ClientException

class EmployeeException(message: String): ClientException(message)