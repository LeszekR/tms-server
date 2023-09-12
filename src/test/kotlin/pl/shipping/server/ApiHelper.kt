package pl.shipping.server

import com.fasterxml.jackson.databind.ObjectMapper
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.HttpHeaders
import org.springframework.http.MediaType
import org.springframework.stereotype.Component
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActions
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.user.employee.model.Employee

@Component
class ApiHelper {

    @Autowired
    private lateinit var mockMvc: MockMvc

    @Autowired
    private lateinit var objectMapper: ObjectMapper

    @Autowired
    private lateinit var tokenService: TokenService

    fun getRequest(path: String, employeeThatMakesRequest: Employee? = null): ResultActions {
        return makeCall(MockMvcRequestBuilders.get(path), employeeThatMakesRequest)
    }

    fun postRequest(path: String, content: Any? = null, employeeThatMakesRequest: Employee? = null): ResultActions {
        val call = MockMvcRequestBuilders.post(path)
        content?.let {
            val requestBody = if (content is String) content else objectMapper.writeValueAsString(content)
            call.content(requestBody)
        }

        return makeCall(call, employeeThatMakesRequest)
    }

    private fun makeCall(request: MockHttpServletRequestBuilder, employee: Employee?): ResultActions {
        request.contentType(MediaType.APPLICATION_JSON)
        employee?.let { emp -> request.header(HttpHeaders.AUTHORIZATION, "Bearer ${tokenService.createToken(emp)}") }
        return mockMvc.perform(request)
    }
}