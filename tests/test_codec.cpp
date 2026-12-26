// Offline tests for the report codecs; no device required.

#include "rossat/rossat.h"

#include <cstdio>
#include <cstring>

static int failures = 0;

#define CHECK(cond)                                                                 \
    do {                                                                            \
        if (!(cond)) {                                                              \
            std::fprintf(stderr, "%s:%d: CHECK failed: %s\n", __FILE__, __LINE__, #cond); \
            ++failures;                                                             \
        }                                                                           \
    } while (0)

// Factory profile 1 of the original Kone AIMO (report 0x06, 0x69 bytes), as
// stored in the Swarm module's default.dat. Used to validate the checksum.
static const uint8_t KONE_AIMO_DEFAULT[0x69] = {
    0x06, 0x69, 0x00, 0x06, 0x1f, 0x08, 0x10, 0x18, 0x20, 0x40, 0x01, 0x03, 0x00, 0x00, 0x08, 0xff,
    0x07, 0x00, 0x09, 0x06, 0xff, 0x1d, 0x13, 0xff, 0x00, 0xff, 0x59, 0xff, 0x00, 0x00, 0xff, 0xfd,
    0xfd, 0x00, 0x00, 0xff, 0xf4, 0x64, 0x00, 0x00, 0xff, 0xf4, 0x00, 0x00, 0x00, 0xff, 0xff, 0xff,
    0x00, 0x00, 0x00, 0xff, 0xff, 0x00, 0x00, 0x00, 0xff, 0xff, 0x50, 0x00, 0x00, 0xff, 0xff, 0x50,
    0x00, 0x00, 0xff, 0xe6, 0x8c, 0x00, 0x00, 0xff, 0xff, 0x00, 0x00, 0x00, 0xff, 0xff, 0x50, 0x00,
    0x00, 0xff, 0xff, 0x50, 0x00, 0x00, 0xff, 0xe6, 0x8c, 0x00, 0x00, 0xff, 0xe6, 0x8c, 0x00, 0x00,
    0xff, 0xe6, 0x8c, 0x00, 0x00, 0x80, 0x01, 0x83, 0x28,
};

int main()
{
    CHECK(rossat_checksum(KONE_AIMO_DEFAULT, sizeof KONE_AIMO_DEFAULT - 2) == 0x2883);

    rossat_settings s;
    std::memset(&s, 0, sizeof s);
    s.profile = 2;
    s.raw[0x03] = 6; // unused by the firmware, must be preserved
    s.dpi_enabled_mask = 0x1f;
    s.dpi_active = 1;
    const uint16_t dpi[5] = {400, 800, 1200, 1600, 16000};
    for (int i = 0; i < 5; ++i) {
        s.dpi_x[i] = dpi[i];
        s.dpi_y[i] = static_cast<uint16_t>(dpi[i] / 2 / 50 * 50 + 100);
    }
    s.polling_rate = ROSSAT_POLLING_1000HZ;
    s.debounce_ms = 8;
    s.led_enable_mask = 0x7ff;
    s.effect = ROSSAT_EFFECT_AIMO;
    s.effect_speed = 6;
    s.brightness = 0xff;
    for (int i = 0; i < ROSSAT_LED_COUNT; ++i)
        s.leds[i] = rossat_color{0xff, static_cast<uint8_t>(i), 0x50, 0x00};
    s.color_theme = 0x86;
    s.raw[0x7a] = 0x5a; // an unknown byte that must survive encoding

    uint8_t raw[ROSSAT_SETTINGS_SIZE];
    rossat_settings_encode(&s, raw);
    CHECK(raw[0] == 0x06 && raw[1] == 0x7e && raw[2] == 2);
    CHECK(raw[0x03] == 6 && raw[0x05] == 1);
    CHECK(raw[0x06] == 8 && raw[0x07] == 0);      // 400 / 50
    CHECK(raw[0x0e] == 0x40 && raw[0x0f] == 0x01); // 16000 / 50 = 320
    CHECK(raw[0x1a] == 3 && raw[0x1d] == 8);
    CHECK(raw[0x1e] == 0xff && raw[0x1f] == 0x07);
    CHECK(raw[0x21] == 9 && raw[0x22] == 6 && raw[0x23] == 0xff);
    CHECK(raw[0x3d] == 0xff && raw[0x3e] == 0 && raw[0x3f] == 0x50);
    CHECK(raw[0x74] == 0x86 && raw[0x7a] == 0x5a);
    uint16_t sum = rossat_checksum(raw, ROSSAT_SETTINGS_SIZE - 2);
    CHECK(raw[0x7c] == (sum & 0xff) && raw[0x7d] == (sum >> 8));

    rossat_settings back;
    rossat_settings_decode(raw, &back);
    CHECK(back.profile == 2 && back.dpi_active == 1);
    for (int i = 0; i < 5; ++i)
        CHECK(back.dpi_x[i] == s.dpi_x[i] && back.dpi_y[i] == s.dpi_y[i]);
    CHECK(back.effect == 9 && back.led_enable_mask == 0x7ff);
    CHECK(back.leds[10].r == 10 && back.leds[10].g == 0x50);

    rossat_buttons b;
    rossat_buttons_default(0, &b);
    CHECK(b.buttons[ROSSAT_BTN_LEFT].type == ROSSAT_BT_CLICK);
    CHECK(b.buttons[ROSSAT_BTN_THUMB_EASYSHIFT].type == ROSSAT_BT_EASYSHIFT);
    CHECK(b.buttons[ROSSAT_BTN_SHIFT_BASE + 2].type == ROSSAT_BT_PLAY_PAUSE);

    CHECK(rossat_button_type_from_string("dpi-up") == ROSSAT_BT_DPI_UP);
    CHECK(rossat_button_type_from_string("DPI_UP") == ROSSAT_BT_DPI_UP);
    CHECK(rossat_button_type_from_string("0x30") == ROSSAT_BT_MACRO);
    CHECK(rossat_button_type_from_string("nonsense") == -1);
    CHECK(rossat_polling_rate_hz(ROSSAT_POLLING_500HZ) == 500);

    // shortcuts: text -> modifier mask + HID usage and back
    struct { const char *text; int ok; uint8_t mods, key; const char *back; } shortcuts[] = {
        {"ctrl+c", 1, ROSSAT_MOD_CTRL, 0x06, "ctrl+c"},
        {"Shift+Win+S", 1, ROSSAT_MOD_SHIFT | ROSSAT_MOD_WIN, 0x16, "shift+win+s"},
        {"alt+f4", 1, ROSSAT_MOD_ALT, 0x3d, "alt+f4"},
        {"f13", 1, 0, 0x68, "f13"},
        {"ctrl++", 1, ROSSAT_MOD_CTRL, 0x2e, "ctrl+equal"}, // the plus key
        {"+", 1, 0, 0x2e, "equal"},
        {"kp1", 1, 0, 0x59, "kp1"},
        {"kp0", 1, 0, 0x62, "kp0"},
        {"0x64", 1, 0, 0x64, "0x64"},
        {"ctrl+", 0, 0, 0, ""},   // separator without a key
        {"++", 0, 0, 0, ""},
        {"+c", 0, 0, 0, ""},
        {"ctrl", 0, 0, 0, ""},    // modifiers only
        {"a+b", 0, 0, 0, ""},     // two keys
        {"", 0, 0, 0, ""},
        {"nonsense", 0, 0, 0, ""},
    };
    for (const auto &sc : shortcuts) {
        uint8_t mods = 0xee, key = 0xee;
        int r = rossat_parse_shortcut(sc.text, &mods, &key);
        CHECK((r == ROSSAT_OK) == (sc.ok != 0));
        if (r != ROSSAT_OK || !sc.ok) {
            if (r == ROSSAT_OK || sc.ok)
                std::fprintf(stderr, "  shortcut '%s'\n", sc.text);
            continue;
        }
        char text[32];
        rossat_format_shortcut(mods, key, text, sizeof text);
        CHECK(mods == sc.mods && key == sc.key && std::strcmp(text, sc.back) == 0);
        if (mods != sc.mods || key != sc.key || std::strcmp(text, sc.back) != 0)
            std::fprintf(stderr, "  shortcut '%s' -> %02x %02x '%s'\n", sc.text, mods, key, text);
    }

    // text macros
    static rossat_macro m;
    std::memset(&m, 0, sizeof m);
    m.profile = 3;
    size_t bad = 99;
    CHECK(rossat_macro_from_text("aB!", 20, &m, &bad) == ROSSAT_OK);
    CHECK(m.count == 2 + 4 + 4 && m.profile == 3);
    CHECK(m.keys[0].key == 0x04 && m.keys[0].action == ROSSAT_KEY_PRESS && m.keys[0].delay_ms == 20);
    CHECK(m.keys[1].key == 0x04 && m.keys[1].action == ROSSAT_KEY_RELEASE);
    CHECK(m.keys[2].key == 0xe1 && m.keys[3].key == 0x05 && m.keys[5].key == 0xe1 &&
          m.keys[5].action == ROSSAT_KEY_RELEASE);
    CHECK(m.keys[7].key == 0x1e); // '!' = shift + 1
    CHECK(rossat_macro_from_text("", 0, &m, nullptr) == ROSSAT_OK && m.count == 0);
    CHECK(rossat_macro_from_text("ab\x01" "c", 0, &m, &bad) == ROSSAT_ERR_ARGUMENT && bad == 2 && m.count == 0);
    char longtext[ROSSAT_MACRO_KEYSTROKES / 2 + 2];
    std::memset(longtext, 'x', sizeof longtext);
    longtext[sizeof longtext - 1] = '\0'; // one character more than fits
    CHECK(rossat_macro_from_text(longtext, 0, &m, &bad) == ROSSAT_ERR_ARGUMENT && bad == ROSSAT_MACRO_KEYSTROKES / 2);
    longtext[ROSSAT_MACRO_KEYSTROKES / 2] = '\0';
    CHECK(rossat_macro_from_text(longtext, 0, &m, nullptr) == ROSSAT_OK && m.count == ROSSAT_MACRO_KEYSTROKES);

    // renderers: disabled LEDs stay dark, brightness 0 is dark, effect ids out of range do not crash
    rossat_color frame[ROSSAT_LED_COUNT];
    back.led_enable_mask = 0x7fe; // wheel off
    for (int effect = 0; effect < 256; ++effect) {
        rossat_render_frame(&back, static_cast<uint8_t>(effect), 1.234 * effect, 0.5, frame);
        CHECK(frame[0].r == 0 && frame[0].g == 0 && frame[0].b == 0);
    }
    rossat_render_frame(&back, ROSSAT_EFFECT_FULLY_LIT, 0, 0, frame);
    CHECK(frame[10].r == 10 && frame[10].g == 0x50 && frame[10].b == 0);
    back.brightness = 0;
    rossat_render_frame(&back, ROSSAT_EFFECT_AIMO, 3.0, 1.0, frame);
    for (const auto &c : frame)
        CHECK(c.r == 0 && c.g == 0 && c.b == 0);
    rossat_color theme[3];
    rossat_aimo_theme(99, theme); // out of range -> theme 1
    CHECK(theme[0].r == 0xff && theme[0].g == 0x00 && theme[2].r == 0xe6);

    if (failures)
        std::fprintf(stderr, "%d check(s) failed\n", failures);
    else
        std::printf("all codec checks passed\n");
    return failures ? 1 : 0;
}
