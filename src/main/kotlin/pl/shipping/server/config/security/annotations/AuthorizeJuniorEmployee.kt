package pl.shipping.server.config.security.annotations

import org.springframework.security.access.annotation.Secured
import pl.shipping.server.config.security.model.ROLE_EMPLOYEE_ASSISTANT
import java.lang.annotation.Inherited

@Target(
    AnnotationTarget.FUNCTION,
    AnnotationTarget.PROPERTY_GETTER,
    AnnotationTarget.PROPERTY_SETTER,
    AnnotationTarget.CLASS
)
@Retention(
    AnnotationRetention.RUNTIME
)
@Inherited
@MustBeDocumented
@Secured(ROLE_EMPLOYEE_ASSISTANT)
annotation class AuthorizeJuniorEmployee
