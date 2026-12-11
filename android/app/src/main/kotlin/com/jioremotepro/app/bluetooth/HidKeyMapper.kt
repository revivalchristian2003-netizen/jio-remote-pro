package com.jioremotepro.app.bluetooth

data class HidReportPayload(
    val reportId: Int,
    val pressBytes: ByteArray,
    val releaseBytes: ByteArray
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is HidReportPayload) return false
        return reportId == other.reportId &&
            pressBytes.contentEquals(other.pressBytes) &&
            releaseBytes.contentEquals(other.releaseBytes)
    }

    override fun hashCode(): Int {
        var result = reportId
        result = 31 * result + pressBytes.contentHashCode()
        result = 31 * result + releaseBytes.contentHashCode()
        return result
    }
}

/**
 * Maps remote commands to standard USB HID Usage IDs recognized by Android TV 11 (JMSD200A / JioOS 2.0).
 * Only standard, verified HID Consumer Control (0x0C) and Keyboard (0x07) usages are mapped here.
 * Unverified vendor-proprietary scancodes are intentionally omitted.
 */
object HidKeyMapper {
    private val RELEASE_CONSUMER = byteArrayOf(0x00, 0x00)
    private val RELEASE_KEYBOARD = ByteArray(8) { 0x00 }

    private fun consumer(usageId: Int): HidReportPayload {
        val low = (usageId and 0xFF).toByte()
        val high = ((usageId shr 8) and 0xFF).toByte()
        return HidReportPayload(
            reportId = HidRemoteDescriptor.REPORT_ID_CONSUMER,
            pressBytes = byteArrayOf(low, high),
            releaseBytes = RELEASE_CONSUMER
        )
    }

    private fun keyboard(hidKeyCode: Int, modifier: Int = 0): HidReportPayload {
        return HidReportPayload(
            reportId = HidRemoteDescriptor.REPORT_ID_KEYBOARD,
            pressBytes = byteArrayOf(
                modifier.toByte(),
                0x00,
                hidKeyCode.toByte(),
                0x00, 0x00, 0x00, 0x00, 0x00
            ),
            releaseBytes = RELEASE_KEYBOARD
        )
    }

    fun mapCommand(command: String): HidReportPayload? {
        return when (command) {
            // D-Pad & Navigation (USB HID Keyboard Usage Page 0x07 -> Android Generic.kl)
            "dpad_up" -> keyboard(0x52)      // KEYCODE_DPAD_UP
            "dpad_down" -> keyboard(0x51)    // KEYCODE_DPAD_DOWN
            "dpad_left" -> keyboard(0x50)    // KEYCODE_DPAD_LEFT
            "dpad_right" -> keyboard(0x4F)   // KEYCODE_DPAD_RIGHT
            "ok" -> keyboard(0x28)           // Enter / Select (KEYCODE_ENTER / DPAD_CENTER action)
            "back" -> consumer(0x0224)       // AC Back -> KEYCODE_BACK
            "home" -> consumer(0x0223)       // AC Home -> KEYCODE_HOME
            "menu" -> keyboard(0x65)         // Application / Context Menu -> KEYCODE_MENU

            // Audio & Channel (USB HID Consumer Page 0x0C)
            "volume_up" -> consumer(0x00E9)    // Volume Increment
            "volume_down" -> consumer(0x00EA)  // Volume Decrement
            "mute" -> consumer(0x00E2)         // Mute
            "channel_up" -> consumer(0x009C)   // Channel Increment
            "channel_down" -> consumer(0x009D) // Channel Decrement

            // Media Playback (USB HID Consumer Page 0x0C)
            "play_pause" -> consumer(0x00CD)   // Play/Pause
            "rewind" -> consumer(0x00B4)       // Rewind
            "fast_forward" -> consumer(0x00B3) // Fast Forward
            "stop" -> consumer(0x00B7)         // Stop
            "next_track" -> consumer(0x00B5)   // Scan Next Track
            "prev_track" -> consumer(0x00B6)   // Scan Previous Track

            // Voice Search Trigger & System Power
            "voice_search" -> consumer(0x0221) // AC Search (opens Android TV Search/Assistant prompt)
            "power" -> consumer(0x0030)        // Consumer Power

            // Numeric Keypad 0-9 (USB HID Keyboard Usage Page 0x07)
            "digit_1" -> keyboard(0x1E)
            "digit_2" -> keyboard(0x1F)
            "digit_3" -> keyboard(0x20)
            "digit_4" -> keyboard(0x21)
            "digit_5" -> keyboard(0x22)
            "digit_6" -> keyboard(0x23)
            "digit_7" -> keyboard(0x24)
            "digit_8" -> keyboard(0x25)
            "digit_9" -> keyboard(0x26)
            "digit_0" -> keyboard(0x27)
            "backspace" -> keyboard(0x2A)
            "info" -> consumer(0x0209) // AC Properties / Info

            else -> if (command.startsWith("key:")) mapChar(command.substring(4)) else null
        }
    }

    private const val SHIFT = 0x02

    /** Full keyboard: "key:a", "key:A", "key:@", "key:space", "key:enter", "key:tab", "key:esc", "key:delete" */
    private fun mapChar(key: String): HidReportPayload? {
        when (key) {
            "space" -> return keyboard(0x2C)
            "enter" -> return keyboard(0x28)
            "tab" -> return keyboard(0x2B)
            "esc" -> return keyboard(0x29)
            "delete" -> return keyboard(0x2A)
        }
        if (key.length != 1) return null
        val c = key[0]
        return when (c) {
            in 'a'..'z' -> keyboard(0x04 + (c - 'a'))
            in 'A'..'Z' -> keyboard(0x04 + (c - 'A'), SHIFT)
            in '1'..'9' -> keyboard(0x1E + (c - '1'))
            '0' -> keyboard(0x27)
            ' ' -> keyboard(0x2C)
            '\n' -> keyboard(0x28)
            '!' -> keyboard(0x1E, SHIFT)
            '@' -> keyboard(0x1F, SHIFT)
            '#' -> keyboard(0x20, SHIFT)
            '$' -> keyboard(0x21, SHIFT)
            '%' -> keyboard(0x22, SHIFT)
            '^' -> keyboard(0x23, SHIFT)
            '&' -> keyboard(0x24, SHIFT)
            '*' -> keyboard(0x25, SHIFT)
            '(' -> keyboard(0x26, SHIFT)
            ')' -> keyboard(0x27, SHIFT)
            '-' -> keyboard(0x2D)
            '_' -> keyboard(0x2D, SHIFT)
            '=' -> keyboard(0x2E)
            '+' -> keyboard(0x2E, SHIFT)
            '[' -> keyboard(0x2F)
            '{' -> keyboard(0x2F, SHIFT)
            ']' -> keyboard(0x30)
            '}' -> keyboard(0x30, SHIFT)
            '\\' -> keyboard(0x31)
            '|' -> keyboard(0x31, SHIFT)
            ';' -> keyboard(0x33)
            ':' -> keyboard(0x33, SHIFT)
            '\'' -> keyboard(0x34)
            '"' -> keyboard(0x34, SHIFT)
            '`' -> keyboard(0x35)
            '~' -> keyboard(0x35, SHIFT)
            ',' -> keyboard(0x36)
            '<' -> keyboard(0x36, SHIFT)
            '.' -> keyboard(0x37)
            '>' -> keyboard(0x37, SHIFT)
            '/' -> keyboard(0x38)
            '?' -> keyboard(0x38, SHIFT)
            else -> null
        }
    }

    fun isSupportedCommand(command: String): Boolean = mapCommand(command) != null

    fun supportedCommandNames(): List<String> = listOf(
        "dpad_up", "dpad_down", "dpad_left", "dpad_right", "ok",
        "back", "home", "menu",
        "volume_up", "volume_down", "mute",
        "channel_up", "channel_down",
        "play_pause", "rewind", "fast_forward", "stop", "next_track", "prev_track",
        "voice_search", "power",
        "digit_0", "digit_1", "digit_2", "digit_3", "digit_4",
        "digit_5", "digit_6", "digit_7", "digit_8", "digit_9",
        "backspace", "info"
    )
}
