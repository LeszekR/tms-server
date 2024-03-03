package pl.shipping.server.feature.messaging.service

import org.apache.logging.log4j.LogManager
import org.apache.logging.log4j.Logger
import org.springframework.stereotype.Service

@Service
class MailService {

    companion object {
        private val log: Logger = LogManager.getLogger(MailService::class.java)
    }
    fun sendMail(recipientAddress: String, title: String, content: String) {
        val message = " TO: $recipientAddress; TITLE: $title; CONTENT: $content"
        log.debug("Mail service not implemented... printing content:")
        log.debug(message)
    }
}