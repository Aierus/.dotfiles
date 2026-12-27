// Waybar CFFI v2. The native MPRIS module owns the title and transport.
// This widget only tracks position while the hover drawer is open.
#include <gtk/gtk.h>
#include <playerctl/playerctl.h>

typedef struct {
    void *module;
    const char *version;
    GtkContainer *(*root)(void *);
    void (*update)(void *);
} WaybarInit;
typedef struct { const char *key, *value; } WaybarOption;
const size_t wbcffi_version = 2;

typedef struct {
    GtkWidget *box, *scale, *elapsed, *duration;
    PlayerctlPlayer *player;
    guint timer, pending;
    gboolean updating;
    gint64 length;
    char *track;
} Seek;

static void clock_text(GtkWidget *label, gint64 usec) {
    gint64 s = MAX(usec, 0) / G_USEC_PER_SEC;
    char text[32];
    g_snprintf(text, sizeof text, "%" G_GINT64_FORMAT ":%02d", s / 60, (int)(s % 60));
    gtk_label_set_text(GTK_LABEL(label), text);
}

// Spotify can publish uint64 microseconds instead of the MPRIS int64.
static gint64 duration_us(GVariant *meta) {
    gint64 length;
    guint64 unsigned_length;
    if (g_variant_lookup(meta, "mpris:length", "x", &length))
        return MAX(length, 0);
    if (g_variant_lookup(meta, "mpris:length", "t", &unsigned_length) &&
        unsigned_length <= G_MAXINT64)
        return (gint64)unsigned_length;
    return 0;
}

static gboolean track_changed(Seek *s) {
    g_autoptr(GVariant) meta = NULL;
    gboolean can_seek = FALSE;
    g_object_get(s->player, "metadata", &meta, "can-seek", &can_seek, NULL);
    gint64 length = 0;
    const char *id = NULL;
    if (meta) {
        length = duration_us(meta);
        if (!g_variant_lookup(meta, "mpris:trackid", "&o", &id))
            g_variant_lookup(meta, "mpris:trackid", "&s", &id);
    }
    gtk_widget_set_sensitive(s->scale, can_seek && length > 0);
    if (g_strcmp0(id, s->track) != 0 || length != s->length) {
        g_free(s->track);
        s->track = g_strdup(id);
        s->length = length;
        return TRUE;
    }
    return FALSE;
}

static gboolean refresh(gpointer data) {
    Seek *s = data;
    if (!s->player) {
        s->player = playerctl_player_new("spotify", NULL);
        if (!s->player) {
            gtk_widget_set_sensitive(s->scale, FALSE);
            return G_SOURCE_CONTINUE;
        }
    }
    if (track_changed(s)) g_clear_handle_id(&s->pending, g_source_remove);
    if (!s->pending) {
        gint64 length = s->length;
        gint64 pos = playerctl_player_get_position(s->player, NULL);
        s->updating = TRUE;
        gtk_range_set_range(GTK_RANGE(s->scale), 0, MAX(length, 1));
        gtk_range_set_value(GTK_RANGE(s->scale), CLAMP(pos, 0, MAX(length, 0)));
        s->updating = FALSE;
        clock_text(s->elapsed, pos);
        if (length > 0) clock_text(s->duration, length);
        else gtk_label_set_text(GTK_LABEL(s->duration), "–:––");
    }
    return G_SOURCE_CONTINUE;
}

static gboolean commit_seek(gpointer data) {
    Seek *s = data;
    // Refresh metadata first so a drag cannot jump into the next song.
    s->pending = 0;
    if (!track_changed(s) && gtk_widget_is_sensitive(s->scale)) {
        gint64 pos = (gint64)gtk_range_get_value(GTK_RANGE(s->scale));
        g_autoptr(GError) error = NULL;
        // SetPosition requires an object path. Some clients send a Spotify URI.
        if (s->track && g_variant_is_object_path(s->track)) {
            playerctl_player_set_position(s->player, pos, &error);
        } else {
            gint64 current = playerctl_player_get_position(s->player, &error);
            if (!error) playerctl_player_seek(s->player, pos - current, &error);
        }
        if (error) g_warning("Spotify seek: %s", error->message);
    }
    return G_SOURCE_REMOVE;
}

static void changed(GtkRange *range, gpointer data) {
    Seek *s = data;
    if (s->updating || !s->player || s->length <= 0) return;
    clock_text(s->elapsed, (gint64)gtk_range_get_value(range));
    g_clear_handle_id(&s->pending, g_source_remove);
    s->pending = g_timeout_add(130, commit_seek, s);
}

static void opened(GtkWidget *widget, gpointer data) {
    (void)widget;
    Seek *s = data;
    if (s->timer) return;
    refresh(s);
    s->timer = g_timeout_add_seconds(1, refresh, s);
}

static void closed(GtkWidget *widget, gpointer data) {
    (void)widget;
    Seek *s = data;
    g_clear_handle_id(&s->timer, g_source_remove);
    if (s->pending) {
        g_clear_handle_id(&s->pending, g_source_remove);
        commit_seek(s);
    }
    g_clear_object(&s->player);
}

void *wbcffi_init(const WaybarInit *api, const WaybarOption *options, size_t count) {
    (void)options;
    (void)count;
    Seek *s = g_new0(Seek, 1);
    s->box = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 6);
    gtk_widget_set_name(s->box, "spotify-seek");
    s->elapsed = gtk_label_new("0:00");
    s->duration = gtk_label_new("0:00");
    s->scale = gtk_scale_new_with_range(GTK_ORIENTATION_HORIZONTAL, 0, 1, 1);
    gtk_scale_set_draw_value(GTK_SCALE(s->scale), FALSE);
    gtk_range_set_increments(GTK_RANGE(s->scale), 5000000, 10000000);
    gtk_widget_set_can_focus(s->scale, FALSE);
    gtk_widget_set_sensitive(s->scale, FALSE);
    gtk_box_pack_start(GTK_BOX(s->box), s->elapsed, FALSE, FALSE, 0);
    gtk_box_pack_start(GTK_BOX(s->box), s->scale, FALSE, FALSE, 0);
    gtk_box_pack_start(GTK_BOX(s->box), s->duration, FALSE, FALSE, 0);
    g_signal_connect(s->scale, "value-changed", G_CALLBACK(changed), s);
    g_signal_connect(s->box, "map", G_CALLBACK(opened), s);
    g_signal_connect(s->box, "unmap", G_CALLBACK(closed), s);
    g_object_ref_sink(s->box);
    g_object_ref(s->scale);
    gtk_container_add(api->root(api->module), s->box);
    gtk_widget_show_all(s->box);
    return s;
}

void wbcffi_deinit(void *data) {
    Seek *s = data;
    g_signal_handlers_disconnect_by_data(s->box, s);
    g_signal_handlers_disconnect_by_data(s->scale, s);
    g_clear_handle_id(&s->pending, g_source_remove);
    closed(NULL, s);
    g_object_unref(s->scale);
    g_object_unref(s->box);
    g_free(s->track);
    g_free(s);
}
