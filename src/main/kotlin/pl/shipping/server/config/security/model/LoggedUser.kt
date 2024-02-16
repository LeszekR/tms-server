//package pl.shipping.server.config.security.model
//
//import org.springframework.security.authentication.AbstractAuthenticationToken
//import org.springframework.security.core.GrantedAuthority
//
//data class LoggedUser(val id: Int, val login: String, val roles: Collection<GrantedAuthority>) : AbstractAuthenticationToken(roles) {
//    override fun getCredentials(): Any {
//       return ""
//    }
//
//    override fun getPrincipal(): Any {
//       return  id
//    }
//} TODO user this instead os UsernameAuthenticationToken
