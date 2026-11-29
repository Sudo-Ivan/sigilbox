#include "tray.h"

#include <gio/gio.h>

static GtkWindow* tray_window = nullptr;
static FlMethodChannel* tray_channel = nullptr;
static GDBusConnection* tray_bus = nullptr;
static guint tray_item = 0;
static guint tray_menu = 0;
static gboolean tray_ready = FALSE;
static gboolean tray_quitting = FALSE;
static guint8* tray_argb = nullptr;
static gsize tray_argb_len = 0;
static gint tray_icon_w = 0;
static gint tray_icon_h = 0;

static const gchar* kItemXml =
    "<node>"
    "  <interface name='org.kde.StatusNotifierItem'>"
    "    <method name='Activate'>"
    "      <arg type='i' name='x' direction='in'/>"
    "      <arg type='i' name='y' direction='in'/>"
    "    </method>"
    "    <method name='ContextMenu'>"
    "      <arg type='i' name='x' direction='in'/>"
    "      <arg type='i' name='y' direction='in'/>"
    "    </method>"
    "    <method name='SecondaryActivate'>"
    "      <arg type='i' name='x' direction='in'/>"
    "      <arg type='i' name='y' direction='in'/>"
    "    </method>"
    "    <method name='Scroll'>"
    "      <arg type='i' name='delta' direction='in'/>"
    "      <arg type='s' name='orientation' direction='in'/>"
    "    </method>"
    "    <property name='Category' type='s' access='read'/>"
    "    <property name='Id' type='s' access='read'/>"
    "    <property name='Title' type='s' access='read'/>"
    "    <property name='Status' type='s' access='read'/>"
    "    <property name='IconPixmap' type='a(iiay)' access='read'/>"
    "    <property name='Menu' type='o' access='read'/>"
    "    <property name='ItemIsMenu' type='b' access='read'/>"
    "    <signal name='NewIcon'/>"
    "  </interface>"
    "</node>";

static const gchar* kMenuXml =
    "<node>"
    "  <interface name='com.canonical.dbusmenu'>"
    "    <method name='GetLayout'>"
    "      <arg type='i' name='parentId' direction='in'/>"
    "      <arg type='i' name='recursionDepth' direction='in'/>"
    "      <arg type='as' name='propertyNames' direction='in'/>"
    "      <arg type='u' name='revision' direction='out'/>"
    "      <arg type='(ia{sv}av)' name='layout' direction='out'/>"
    "    </method>"
    "    <method name='GetGroupProperties'>"
    "      <arg type='ai' name='ids' direction='in'/>"
    "      <arg type='as' name='propertyNames' direction='in'/>"
    "      <arg type='a(ia{sv})' name='properties' direction='out'/>"
    "    </method>"
    "    <method name='Event'>"
    "      <arg type='i' name='id' direction='in'/>"
    "      <arg type='s' name='eventId' direction='in'/>"
    "      <arg type='v' name='data' direction='in'/>"
    "      <arg type='u' name='timestamp' direction='in'/>"
    "    </method>"
    "    <method name='AboutToShow'>"
    "      <arg type='i' name='id' direction='in'/>"
    "      <arg type='b' name='needUpdate' direction='out'/>"
    "    </method>"
    "    <property name='Version' type='u' access='read'/>"
    "    <property name='Status' type='s' access='read'/>"
    "  </interface>"
    "</node>";

static void tray_present() {
  if (tray_window != nullptr) {
    gtk_window_present(tray_window);
  }
}

static void tray_lock() {
  if (tray_channel != nullptr) {
    fl_method_channel_invoke_method(tray_channel, "lock", nullptr, nullptr,
                                    nullptr, nullptr);
  }
}

static void tray_quit() {
  tray_quitting = TRUE;
  if (tray_window != nullptr) {
    gtk_window_close(tray_window);
  }
}

static gboolean on_delete(GtkWidget* widget, GdkEvent* event, gpointer data) {
  (void)widget;
  (void)event;
  (void)data;
  if (!tray_ready || tray_quitting) {
    return FALSE;
  }
  gtk_widget_hide(GTK_WIDGET(tray_window));
  return TRUE;
}

static GVariant* menu_leaf(gint id, const gchar* label) {
  GVariantBuilder props;
  g_variant_builder_init(&props, G_VARIANT_TYPE("a{sv}"));
  g_variant_builder_add(&props, "{sv}", "label", g_variant_new_string(label));
  g_variant_builder_add(&props, "{sv}", "enabled",
                        g_variant_new_boolean(TRUE));
  GVariant* children = g_variant_new_array(G_VARIANT_TYPE_VARIANT, nullptr, 0);
  return g_variant_new("(ia{sv}@av)", id, &props, children);
}

static GVariant* menu_layout() {
  GVariant* kids_items[3] = {
      g_variant_new_variant(menu_leaf(1, "Show")),
      g_variant_new_variant(menu_leaf(2, "Lock")),
      g_variant_new_variant(menu_leaf(3, "Quit")),
  };
  GVariant* kids =
      g_variant_new_array(G_VARIANT_TYPE_VARIANT, kids_items, 3);
  GVariantBuilder props;
  g_variant_builder_init(&props, G_VARIANT_TYPE("a{sv}"));
  g_variant_builder_add(&props, "{sv}", "children-display",
                        g_variant_new_string("submenu"));
  GVariant* root = g_variant_new("(ia{sv}@av)", 0, &props, kids);
  return g_variant_new("(u@(ia{sv}av))", (guint32)1, root);
}

static GVariant* icon_pixmap() {
  if (tray_argb == nullptr || tray_icon_w <= 0 || tray_icon_h <= 0) {
    return g_variant_new_array(G_VARIANT_TYPE("(iiay)"), nullptr, 0);
  }
  GVariant* bytes = g_variant_new_fixed_array(G_VARIANT_TYPE_BYTE, tray_argb,
                                              tray_argb_len, 1);
  GVariant* item = g_variant_new("(ii@ay)", tray_icon_w, tray_icon_h, bytes);
  return g_variant_new_array(G_VARIANT_TYPE("(iiay)"), &item, 1);
}

static void tray_menu_action(gint id) {
  if (id == 1) {
    tray_present();
  } else if (id == 2) {
    tray_lock();
  } else if (id == 3) {
    tray_quit();
  }
}

static void on_method(GDBusConnection* connection,
                      const gchar* sender,
                      const gchar* object_path,
                      const gchar* interface_name,
                      const gchar* method_name,
                      GVariant* parameters,
                      GDBusMethodInvocation* invocation,
                      gpointer user_data) {
  (void)connection;
  (void)sender;
  (void)object_path;
  (void)user_data;
  if (g_strcmp0(interface_name, "org.kde.StatusNotifierItem") == 0) {
    if (g_strcmp0(method_name, "Activate") == 0 ||
        g_strcmp0(method_name, "SecondaryActivate") == 0 ||
        g_strcmp0(method_name, "ContextMenu") == 0) {
      tray_present();
    }
    g_dbus_method_invocation_return_value(invocation, nullptr);
    return;
  }
  if (g_strcmp0(method_name, "GetLayout") == 0) {
    g_dbus_method_invocation_return_value(invocation, menu_layout());
    return;
  }
  if (g_strcmp0(method_name, "GetGroupProperties") == 0) {
    GVariantBuilder empty;
    g_variant_builder_init(&empty, G_VARIANT_TYPE("a(ia{sv})"));
    g_dbus_method_invocation_return_value(
        invocation, g_variant_new("(a(ia{sv}))", &empty));
    return;
  }
  if (g_strcmp0(method_name, "AboutToShow") == 0) {
    g_dbus_method_invocation_return_value(invocation,
                                          g_variant_new("(b)", FALSE));
    return;
  }
  if (g_strcmp0(method_name, "Event") == 0) {
    GVariant* id_value = g_variant_get_child_value(parameters, 0);
    GVariant* event_value = g_variant_get_child_value(parameters, 1);
    gint32 id = g_variant_get_int32(id_value);
    const gchar* event_id = g_variant_get_string(event_value, nullptr);
    if (g_strcmp0(event_id, "clicked") == 0) {
      tray_menu_action(id);
    }
    g_variant_unref(id_value);
    g_variant_unref(event_value);
    g_dbus_method_invocation_return_value(invocation, nullptr);
    return;
  }
  g_dbus_method_invocation_return_error_literal(
      invocation, G_DBUS_ERROR, G_DBUS_ERROR_UNKNOWN_METHOD, "Unknown method");
}

static GVariant* on_get_property(GDBusConnection* connection,
                                 const gchar* sender,
                                 const gchar* object_path,
                                 const gchar* interface_name,
                                 const gchar* property_name,
                                 GError** error,
                                 gpointer user_data) {
  (void)connection;
  (void)sender;
  (void)object_path;
  (void)error;
  (void)user_data;
  if (g_strcmp0(interface_name, "org.kde.StatusNotifierItem") == 0) {
    if (g_strcmp0(property_name, "Category") == 0) {
      return g_variant_new_string("ApplicationStatus");
    }
    if (g_strcmp0(property_name, "Id") == 0) {
      return g_variant_new_string("sigilbox");
    }
    if (g_strcmp0(property_name, "Title") == 0) {
      return g_variant_new_string("Sigilbox");
    }
    if (g_strcmp0(property_name, "Status") == 0) {
      return g_variant_new_string("Active");
    }
    if (g_strcmp0(property_name, "Menu") == 0) {
      return g_variant_new_object_path("/Menu");
    }
    if (g_strcmp0(property_name, "ItemIsMenu") == 0) {
      return g_variant_new_boolean(FALSE);
    }
    if (g_strcmp0(property_name, "IconPixmap") == 0) {
      return icon_pixmap();
    }
  }
  if (g_strcmp0(property_name, "Version") == 0) {
    return g_variant_new_uint32(3);
  }
  if (g_strcmp0(property_name, "Status") == 0) {
    return g_variant_new_string("normal");
  }
  return g_variant_new_string("");
}

static const GDBusInterfaceVTable kVtable = {on_method, on_get_property,
                                             nullptr};

static void store_icon(gint width, gint height, const guint8* rgba, gsize len) {
  gsize pixels = (gsize)width * (gsize)height;
  if (width <= 0 || height <= 0 || len < pixels * 4) {
    return;
  }
  g_free(tray_argb);
  tray_argb_len = pixels * 4;
  tray_argb = g_new(guint8, tray_argb_len);
  tray_icon_w = width;
  tray_icon_h = height;
  for (gsize i = 0; i < pixels; i++) {
    tray_argb[i * 4 + 0] = rgba[i * 4 + 3];
    tray_argb[i * 4 + 1] = rgba[i * 4 + 0];
    tray_argb[i * 4 + 2] = rgba[i * 4 + 1];
    tray_argb[i * 4 + 3] = rgba[i * 4 + 2];
  }
}

static void publish_tray() {
  if (tray_bus == nullptr || tray_ready) {
    return;
  }
  g_autoptr(GError) error = nullptr;
  g_autoptr(GDBusNodeInfo) item_info =
      g_dbus_node_info_new_for_xml(kItemXml, &error);
  if (item_info == nullptr) {
    g_warning("Tray item: %s", error->message);
    return;
  }
  g_autoptr(GDBusNodeInfo) menu_info =
      g_dbus_node_info_new_for_xml(kMenuXml, &error);
  if (menu_info == nullptr) {
    g_warning("Tray menu: %s", error->message);
    return;
  }
  tray_item = g_dbus_connection_register_object(
      tray_bus, "/StatusNotifierItem", item_info->interfaces[0], &kVtable,
      nullptr, nullptr, &error);
  if (tray_item == 0) {
    g_warning("Tray item export: %s", error->message);
    return;
  }
  tray_menu = g_dbus_connection_register_object(
      tray_bus, "/Menu", menu_info->interfaces[0], &kVtable, nullptr, nullptr,
      &error);
  if (tray_menu == 0) {
    g_warning("Tray menu export: %s", error->message);
    return;
  }
  g_dbus_connection_call(
      tray_bus, "org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher",
      "org.kde.StatusNotifierWatcher", "RegisterStatusNotifierItem",
      g_variant_new("(s)", g_dbus_connection_get_unique_name(tray_bus)),
      nullptr, G_DBUS_CALL_FLAGS_NONE, -1, nullptr, nullptr, nullptr);
  tray_ready = TRUE;
}

static void on_set_icon(FlMethodCall* call) {
  FlValue* args = fl_method_call_get_args(call);
  FlValue* width_value = fl_value_lookup_string(args, "width");
  FlValue* height_value = fl_value_lookup_string(args, "height");
  FlValue* rgba_value = fl_value_lookup_string(args, "rgba");
  if (width_value == nullptr || height_value == nullptr ||
      rgba_value == nullptr ||
      fl_value_get_type(rgba_value) != FL_VALUE_TYPE_UINT8_LIST) {
    fl_method_call_respond_error(call, "icon", "Icon bytes were missing",
                                 nullptr, nullptr);
    return;
  }
  store_icon((gint)fl_value_get_int(width_value),
             (gint)fl_value_get_int(height_value),
             fl_value_get_uint8_list(rgba_value),
             fl_value_get_length(rgba_value));
  publish_tray();
  if (tray_ready && tray_bus != nullptr) {
    g_dbus_connection_emit_signal(tray_bus, nullptr, "/StatusNotifierItem",
                                  "org.kde.StatusNotifierItem", "NewIcon",
                                  nullptr, nullptr);
  }
  fl_method_call_respond_success(call, nullptr, nullptr);
}

static void on_dart_call(FlMethodChannel* channel,
                         FlMethodCall* call,
                         gpointer user_data) {
  (void)channel;
  (void)user_data;
  if (g_strcmp0(fl_method_call_get_name(call), "setIcon") == 0) {
    on_set_icon(call);
    return;
  }
  fl_method_call_respond_not_implemented(call, nullptr);
}

void sigilbox_tray_attach(GtkWindow* window, FlView* view) {
  tray_window = window;
  g_signal_connect(window, "delete-event", G_CALLBACK(on_delete), nullptr);
  g_autoptr(GError) error = nullptr;
  tray_bus = g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, &error);
  if (tray_bus == nullptr) {
    g_warning("No session bus for the tray: %s", error->message);
  }
  FlEngine* engine = fl_view_get_engine(view);
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  tray_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(engine), "dev.quad4.sigilbox/tray",
      FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(tray_channel, on_dart_call, nullptr,
                                            nullptr);
}
