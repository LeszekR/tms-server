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
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.internal.employee.repository.UserPermissionRepository

@Component
class ApiHelper {

    @Autowired
    private lateinit var mockMvc: MockMvc

    @Autowired
    private lateinit var objectMapper: ObjectMapper

    @Autowired
    private lateinit var employeeRepository: EmployeeRepository
    @Autowired
    private lateinit var userPermissionRepository: UserPermissionRepository

    @Autowired
    private lateinit var tokenService: TokenService

    fun getRequest(path: String, employee: Employee?): ResultActions {
        return makeCall(MockMvcRequestBuilders.get(path), caller = employee)
    }

    @Deprecated(message = "pass user, not role!")
    fun postRequest(path: String, content: Any? = null, requestorRole: UserRole? = UserRole.spedytor): ResultActions {
        val call = MockMvcRequestBuilders.post(path)
        content?.let {addRequestBody(it, call) }
        return makeCall(call, requestorRole = requestorRole)
    }

    fun postRequest(path: String, requestBody: Any? = null, employee: Employee?): ResultActions {
        val call = MockMvcRequestBuilders.post(path)
        requestBody?.let { addRequestBody(it, call) }
        return makeCall(call, caller = employee)
    }

    fun putRequest(path: String, content: Any? = null, employee: Employee?): ResultActions {
        val call = MockMvcRequestBuilders.put(path)
        content?.let {addRequestBody(it, call) }
        return makeCall(call, caller = employee)
    }

    fun addRequestBody(content: Any? = null, callBuilder: MockHttpServletRequestBuilder) {
        val requestBody = if (content is String) content else objectMapper.writeValueAsString(content)
        callBuilder.content(requestBody)
    }

    @Deprecated(message = "pass user, not role!")
    fun deleteRequest(path: String, requestorRole: UserRole? = UserRole.spedytor): ResultActions {
        return makeCall(MockMvcRequestBuilders.delete(path), requestorRole)
    }

    fun deleteRequest(path: String, employee: Employee): ResultActions {
        return makeCall(MockMvcRequestBuilders.delete(path), caller = employee)
    }

    private fun makeCall(request: MockHttpServletRequestBuilder, requestorRole: UserRole? = null, caller: Employee? = null): ResultActions {
        request.contentType(MediaType.APPLICATION_JSON)

        caller?.let { request.header(HttpHeaders.AUTHORIZATION, "Bearer ${tokenService.createToken(it)}") }
        //TODO remove that part once all deprecated methods are removed
        requestorRole?.let { roleDefinition ->
            val role = userPermissionRepository.findByRole(roleDefinition)!!
            val emp = employeeRepository.findFirstByUserPermissionAndDeactivated(role, false)!!
            request.header(HttpHeaders.AUTHORIZATION, "Bearer ${tokenService.createToken(emp)}") }
        return mockMvc.perform(request)
    }
}