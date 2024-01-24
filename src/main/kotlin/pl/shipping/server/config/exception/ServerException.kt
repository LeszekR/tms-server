package pl.shipping.server.config.exception

open class ServerException : RuntimeException {
    constructor(message: String) : super(message)
    constructor(message: String, err: Throwable?) : super(message, err)
}