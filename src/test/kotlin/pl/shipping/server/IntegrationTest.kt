package pl.shipping.server

import io.zonky.test.db.AutoConfigureEmbeddedDatabase
import org.junit.jupiter.api.Test
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.context.TestPropertySource

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("test")
@TestPropertySource(locations = ["classpath:application-test.yml"])
@AutoConfigureMockMvc
@AutoConfigureEmbeddedDatabase( provider = AutoConfigureEmbeddedDatabase.DatabaseProvider.ZONKY)
class IntegrationTest {

	@Test
	fun contextLoads() {
		println("test")
	}

}
