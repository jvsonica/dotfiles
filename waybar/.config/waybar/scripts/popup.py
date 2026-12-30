"""Small popup showing the output of a command.

Usage: popup.py command [args...]
The window opens without waiting for the command. A form feed in the output
ends a frame and shows it, so slow commands can print a quick version first.
When the command exits it runs again after 2 seconds.

Closes on Escape, click or when it loses focus. Sway places it under the
cursor, see the waybar-popup rule in ~/.config/sway/startup.conf.
"""

import os
import subprocess
import sys

import gi

gi.require_version("Gdk", "3.0")
gi.require_version("Gtk", "3.0")
from gi.repository import Gdk, GLib, Gtk  # noqa: E402

CSS = b"""
window { background: #181926; }
label {
    padding: 12px 14px;
    color: #cad3f5;
    font: 12px "JetBrainsMonoNL Nerd Font";
}
"""

GLib.set_prgname("waybar-popup")  # app_id on Wayland

provider = Gtk.CssProvider()
provider.load_from_data(CSS)
Gtk.StyleContext.add_provider_for_screen(
    Gdk.Screen.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
)

label = Gtk.Label(xalign=0)


def run():
    process = subprocess.Popen(sys.argv[1:], stdout=subprocess.PIPE)
    fd = process.stdout.fileno()
    frame = b""

    def read(*_):
        nonlocal frame
        data = os.read(fd, 65536)
        *complete, frame = (frame + data).split(b"\f")
        if not data and frame.strip():
            complete.append(frame)
        if complete:
            label.set_text(complete[-1].decode(errors="replace").strip("\n"))
        if data:
            return True
        process.stdout.close()
        process.wait()
        GLib.timeout_add_seconds(2, run)
        return False

    # Block for the first frame only, so the window opens with its final size
    if read():
        GLib.io_add_watch(fd, GLib.IO_IN | GLib.IO_HUP, read)
    return False


window = Gtk.Window(title="waybar-popup", resizable=False, decorated=False)
window.add(label)
window.add_events(Gdk.EventMask.BUTTON_PRESS_MASK)
window.connect("destroy", Gtk.main_quit)
window.connect("focus-out-event", Gtk.main_quit)
window.connect("button-press-event", Gtk.main_quit)
window.connect(
    "key-press-event",
    lambda _, event: event.keyval == Gdk.KEY_Escape and Gtk.main_quit(),
)

run()
window.show_all()
Gtk.main()
