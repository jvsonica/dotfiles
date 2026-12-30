#!/usr/bin/python3
"""Run a flameshot command, copying with wl-copy when it asks to copy.

Flameshot sends what it copies to its background process over D-Bus, but on sway that
process can't set the clipboard. This takes its place while the command runs.
"""

import subprocess
import sys

import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

NAME = "org.flameshot.Flameshot"


def notify(text):
    subprocess.Popen(["notify-send", "Flameshot", text])


class Clipboard(dbus.service.Object):
    @dbus.service.method(NAME, in_signature="ay", byte_arrays=True)
    def attachScreenshotToClipboard(self, data):
        # a serialized QPixmap is a short header followed by the PNG
        png = data[data.index(b"\x89PNG") :]
        subprocess.run(["wl-copy", "--type", "image/png"], input=png)
        notify("Screenshot copied")

    @dbus.service.method(NAME, in_signature="ss")
    def attachTextToClipboard(self, text, _notification):
        subprocess.run(["wl-copy"], input=text.encode())


DBusGMainLoop(set_as_default=True)
try:
    name = dbus.service.BusName(NAME, dbus.SessionBus(), do_not_queue=True)
except dbus.exceptions.NameExistsException:
    notify("Already running, close it first")
    sys.exit(1)
clipboard = Clipboard(name, "/")

loop = GLib.MainLoop()
process = subprocess.Popen(sys.argv[1:])
GLib.child_watch_add(GLib.PRIORITY_DEFAULT, process.pid, lambda *_: loop.quit())
loop.run()
