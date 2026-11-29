#ifndef SIGILBOX_TRAY_H_
#define SIGILBOX_TRAY_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

void sigilbox_tray_attach(GtkWindow* window, FlView* view);

#endif
