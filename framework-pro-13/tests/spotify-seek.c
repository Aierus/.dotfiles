// Exercise the real GLib metadata and timer code without a display or D-Bus.
#include <gtk/gtk.h>
#include <playerctl/playerctl.h>

static gboolean enabled, can_seek_track = TRUE;
static gint64 thumb, requested;
static int calls;
static const char *track_id = "/song/one";
static gboolean unsigned_length;
static char elapsed[32], duration[32];

static GVariant *metadata_fixture(void) {
    GVariantBuilder b;
    g_variant_builder_init(&b, G_VARIANT_TYPE_VARDICT);
    g_variant_builder_add(&b, "{sv}", "mpris:trackid", g_variant_is_object_path(track_id)
        ? g_variant_new_object_path(track_id) : g_variant_new_string(track_id));
    g_variant_builder_add(&b, "{sv}", "mpris:length", unsigned_length
        ? g_variant_new_uint64(180000000) : g_variant_new_int64(180000000));
    return g_variant_ref_sink(g_variant_builder_end(&b));
}

#undef g_object_get
#define g_object_get(obj,k,val,k2,v2,end) do { *(val)=metadata_fixture(); *(v2)=can_seek_track; } while(0)
#define gtk_widget_set_sensitive(w,v) (enabled=(v))
#define gtk_widget_is_sensitive(w) enabled
#undef GTK_LABEL
#define GTK_LABEL(x) (x)
#define gtk_label_set_text(w,text) g_strlcpy((char*)w,text,32)
#define playerctl_player_get_position(p,e) 61000000
#define playerctl_player_set_position(p,v,e) do { requested=(v); ++calls; } while(0)
#define playerctl_player_seek(p,v,e) do { requested=61000000+(v); ++calls; } while(0)
#define gtk_range_set_value(r,v) (thumb=(v))
#define gtk_range_set_range(r,a,b) ((void)0)
#define gtk_range_get_value(r) ((void)(r), thumb)
#include "../.config/waybar/spotify-seek.c"

static void test_selection(Seek *s) {
    refresh(s);
    g_assert_true(enabled);
    g_assert_cmpint(thumb, ==, 61000000);
    g_assert_cmpstr(elapsed, ==, "1:01");
    g_assert_cmpstr(duration, ==, "3:00");
    int before = calls;
    thumb = 4000000;
    changed(NULL, s);
    thumb = 5500000;
    changed(NULL, s);
    while (s->pending) g_main_context_iteration(NULL, TRUE);
    g_assert_cmpint(calls, ==, before + 1);
    g_assert_cmpint(requested, ==, 5500000);
}

int main(void) {
    Seek s = { .elapsed=(GtkWidget*)elapsed, .duration=(GtkWidget*)duration,
               .player=(PlayerctlPlayer*)1 };
    test_selection(&s);
    unsigned_length = TRUE;
    test_selection(&s);
    track_id = "spotify:track:example";
    test_selection(&s);
    thumb = 7000000;
    changed(NULL, &s);
    track_id = "/song/two";
    refresh(&s);
    g_assert_cmpint(s.pending, ==, 0);
    g_assert_cmpint(calls, ==, 3);
    can_seek_track = FALSE;
    refresh(&s);
    g_assert_false(enabled);
    g_free(s.track);
}
