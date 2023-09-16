package pl.shipping.server.utils

import com.fasterxml.jackson.databind.ObjectMapper
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.HttpHeaders
import org.springframework.http.MediaType
import org.springframework.stereotype.Component
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActions
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders
import pl.shipping.server.config.security.model.RolesDefinition
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.role.repository.UserRoleRepository

@Component
class ApiHelper {

    @Autowired
    private lateinit var mockMvc: MockMvc

    @Autowired
    private lateinit var objectMapper: ObjectMapper

    @Autowired
    private lateinit var employeeRepository: EmployeeRepository
    @Autowired
    private lateinit var userRoleRepository: UserRoleRepository

    @Autowired
    private lateinit var tokenService: TokenService

    fun getRequest(path: String, requestorRole: RolesDefinition? = RolesDefinition.Employee): ResultActions {
        return makeCall(MockMvcRequestBuilders.get(path), requestorRole)
    }

    fun postRequest(path: String, content: Any? = null, requestorRole: RolesDefinition? = RolesDefinition.Employee): ResultActions {
        val call = MockMvcRequestBuilders.post(path)
        content?.let {
            val requestBody = if (content is String) content else objectMapper.writeValueAsString(content)
            call.content(requestBody)
        }

        return makeCall(call, requestorRole)
    }

    fun deleteRequest(path: String, requestorRole: RolesDefinition?= RolesDefinition.Employee): ResultActions {
        return makeCall(MockMvcRequestBuilders.delete(path), requestorRole)
    }

    private fun makeCall(request: MockHttpServletRequestBuilder, requestorRole: RolesDefinition? = null): ResultActions {
        request.contentType(MediaType.APPLICATION_JSON)
        requestorRole?.let { roleDefinition ->
            val role = userRoleRepository.findByName(roleDefinition.value)!!
            val emp = employeeRepository.findFirstByUserRoleAndDeactivated(role, false)!!
            request.header(HttpHeaders.AUTHORIZATION, "Bearer ${tokenService.createToken(emp)}") }
        return mockMvc.perform(request)
    }
}