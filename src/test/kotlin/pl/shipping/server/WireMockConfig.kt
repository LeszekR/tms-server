package pl.shipping.server

import com.fasterxml.jackson.databind.ObjectMapper
import com.github.tomakehurst.wiremock.WireMockServer
import com.github.tomakehurst.wiremock.client.WireMock
import jakarta.annotation.PostConstruct
import jakarta.annotation.PreDestroy
import lombok.SneakyThrows
import org.springframework.stereotype.Component

@Component
class WireMockConfig(private val objectMapper: ObjectMapper) {

    private val wireMockServer: WireMockServer = WireMockServer(8081)

    @PostConstruct
    fun startConnection() {
        wireMockServer.start()
    }

    @PreDestroy
    fun closeConnection() {
        wireMockServer.stop()
    }

    fun resetWiremock() {
        wireMockServer.resetAll()
    }

    fun prepareGet(url: String? = null, response: Any) {
        val path = if (url != null) WireMock.urlEqualTo(url) else WireMock.anyUrl()
        wireMockServer.stubFor(
            WireMock
                .get(path)
                .willReturn(
                    WireMock.aResponse().withBody(parseToJson(response)).withHeader("Content-Type", "application/json")
                )
        )
    }

    fun preparePost(url: String, response: Any) {
        wireMockServer.stubFor(
            WireMock
                .post(WireMock.urlEqualTo(url))
                .willReturn(
                    WireMock.aResponse().withBody(parseToJson(response)).withHeader("Content-Type", "application/json")
                )
        )
    }

    fun verifyGetCalls(callsMade: Int, url: String) {
        wireMockServer.verify(callsMade, WireMock.getRequestedFor(WireMock.urlEqualTo(url)))
    }

    fun verifyPostCalls(callsMade: Int, url: String) {
        wireMockServer.verify(callsMade, WireMock.postRequestedFor(WireMock.urlEqualTo(url)))
    }

    @SneakyThrows
    private fun parseToJson(`object`: Any): String {
        return if (`object` is String) `object` else objectMapper.writeValueAsString(`object`)
    }
}
