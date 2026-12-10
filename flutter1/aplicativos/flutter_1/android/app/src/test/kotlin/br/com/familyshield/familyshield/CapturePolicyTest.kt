package br.com.familyshield.familyshield

import org.junit.Assert.*
import org.junit.Test

class CapturePolicyTest {
    @Test fun riskRulesMatchLocalEngine() {
        assertEquals(92, CapturePolicy.score("Pai, troquei de número, pague o Pix agora"))
        assertEquals(95, CapturePolicy.score("Urgente: transfira dinheiro para uma conta segura"))
        assertEquals(10, CapturePolicy.score("Bom dia, vamos almoçar?"))
        assertEquals(99, CapturePolicy.score("Agora instale aplicativo, envie senha e Pix em https://example.invalid"))
    }
    @Test fun filtersMetadataAndUnrelatedPackages() {
        assertEquals(setOf("com.whatsapp", "com.whatsapp.w4b"), CapturePolicy.packages)
        for (text in listOf("", "3 novas mensagens", "Conteúdo oculto", "Photo", "áudio")) assertFalse(CapturePolicy.usable(text))
        assertTrue(CapturePolicy.usable("Pague esta conta agora"))
    }
    @Test fun identityIsStableAndSeparatesMessages() {
        val id = CapturePolicy.id("com.whatsapp", "conversation", "sender", 1L, "Oi")
        assertEquals(id, CapturePolicy.id("com.whatsapp", "conversation", "sender", 1L, "Oi"))
        assertNotEquals(id, CapturePolicy.id("com.whatsapp", "conversation", "sender", 2L, "Oi"))
        assertNotEquals(id, CapturePolicy.id("com.whatsapp.w4b", "conversation", "sender", 1L, "Oi"))
    }
}
