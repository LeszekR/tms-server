package pl.shipping.server.feature.dictionary

import pl.shipping.server.feature.dictionary.text.model.DictionaryText

class DictionaryTextFixture {

    companion object {

        val textPl = "Twoja stara pije Tyskie"
        fun createText(): DictionaryText {
            val text = DictionaryText(
                textEn = "Be a good chap and fetch me some tea",
                textPl = textPl
            )
            return text
        }
    }
}