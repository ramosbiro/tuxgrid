// Mouse de mentira para a sessao de teste: "m x y" move, "r" clica com o direito, "d" aperta, "u" solta, "t x y" encosta o dedo, "v x y" arrasta o dedo, "l" levanta, "k n" aperta e solta a tecla n (1 = Esc), "s ms" espera
#include "fake.h"
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <wayland-client.h>
static struct org_kde_kwin_fake_input *f;
static void g(void *d, struct wl_registry *r, uint32_t n, const char *i, uint32_t v) { if (!strcmp(i, "org_kde_kwin_fake_input")) f = wl_registry_bind(r, n, &org_kde_kwin_fake_input_interface, 4); }
static void x(void *d, struct wl_registry *r, uint32_t n) {}
int main(void) {
    struct wl_display *w = wl_display_connect(0); if (!w) return 1;
    static const struct wl_registry_listener l = {g, x}; struct wl_registry *r = wl_display_get_registry(w);
    wl_registry_add_listener(r, &l, 0); wl_display_roundtrip(w); if (!f) { puts("sem fake_input"); return 2; }
    org_kde_kwin_fake_input_authenticate(f, "teste", "teste"); wl_display_roundtrip(w);
    char c[8]; double a, b;
    while (scanf("%7s", c) == 1) {
        if (*c == 'm') { scanf("%lf %lf", &a, &b); org_kde_kwin_fake_input_pointer_motion_absolute(f, wl_fixed_from_double(a), wl_fixed_from_double(b)); }
        else if (*c == 'd' || *c == 'u') org_kde_kwin_fake_input_button(f, 0x110, *c == 'd');
        else if (*c == 'r') { org_kde_kwin_fake_input_button(f, 0x111, 1); wl_display_roundtrip(w); usleep(60000); org_kde_kwin_fake_input_button(f, 0x111, 0); }
        else if (*c == 't' || *c == 'v') {
            scanf("%lf %lf", &a, &b); wl_fixed_t p = wl_fixed_from_double(a), q = wl_fixed_from_double(b);
            if (*c == 't') org_kde_kwin_fake_input_touch_down(f, 0, p, q); else org_kde_kwin_fake_input_touch_motion(f, 0, p, q);
            org_kde_kwin_fake_input_touch_frame(f);
        } else if (*c == 'l') { org_kde_kwin_fake_input_touch_up(f, 0); org_kde_kwin_fake_input_touch_frame(f); }
        else if (*c == 'k') { scanf("%lf", &a); org_kde_kwin_fake_input_keyboard_key(f, a, 1); wl_display_roundtrip(w); usleep(60000); org_kde_kwin_fake_input_keyboard_key(f, a, 0); }
        else if (*c == 's') { scanf("%lf", &a); wl_display_roundtrip(w); usleep(a * 1000); }
        wl_display_roundtrip(w);
    }
    return 0;
}
