package br.com.familyshield.familyshield

import java.security.MessageDigest
import java.text.Normalizer
import java.util.Locale

/** Pure rules, shared behavior with Dart RiskEngine; never opens received links. */
object CapturePolicy {
    val packages = setOf("com.whatsapp", "com.whatsapp.w4b")
    fun normalize(text: String): String = Normalizer.normalize(text.lowercase(Locale.ROOT), Normalizer.Form.NFD)
        .replace(Regex("\\p{M}+"), "")

    fun score(message: String): Int {
        val text = normalize(message)
        var score = 10
        fun add(pattern: String, weight: Int) { if (Regex(pattern).containsMatchIn(text)) score += weight }
        add("troquei de numero|novo numero", 27)
        add("urgente|agora|rapido|minutos|bloquead|suspens", 25)
        add("\\bpix\\b|pague|pagamento|transfira|taxa|dinheiro", 30)
        add("senha|token|codigo|confirme seus dados", 30)
        add("https?://|www\\.", 15)
        add("instal|compartilh.*tela|controle.*celular", 35)
        add("conta segura", 30)
        return score.coerceIn(0, 99)
    }

    fun usable(text: String): Boolean {
        val value = normalize(text.trim())
        if (value.isEmpty()) return false
        return !Regex("^(\\d+ )?(novas? mensagens?|new messages?|mensagens? novas?|conteudo oculto|content hidden|notification content hidden|mensagem|message|foto|photo|video|audio|figurinha|sticker|chamada perdida|missed call)[.!]?$", RegexOption.IGNORE_CASE).matches(value)
    }

    fun id(packageName: String, key: String, sender: String, time: Long, text: String): String {
        val bytes = listOf(packageName, key, sender, time.toString(), text).joinToString("\u0000").toByteArray(Charsets.UTF_8)
        return "wa_" + MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it.toInt() and 255) }
    }
}
