package pl.shipping.server.config.security.annotations;

import org.springframework.security.access.annotation.Secured;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Inherited;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

import static pl.shipping.server.config.security.model.RolesDefinitionKt.ROLE_EMPLOYEE_ASSISTANT;

@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@Inherited
@Documented
@Secured(ROLE_EMPLOYEE_ASSISTANT)
public @interface AuthorizeJuniorEmployee {
}
