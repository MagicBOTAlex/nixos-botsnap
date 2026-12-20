from pathlib import Path
from subprocess import Popen
from time import monotonic
from PyQt6.QtCore import QTimer
from PyQt6.QtGui import QIcon
from PyQt6.QtWidgets import QApplication, QMenu, QSystemTrayIcon

app = QApplication(['steam-tray'])
app.setApplicationName('Steam')
app.setQuitOnLastWindowClosed(False)
root = Path.home() / '.local/share/Steam'
tray = QSystemTrayIcon(QIcon(str(root / 'public/steam_tray_mono.png')))
tray.setToolTip('Steam')
menu = QMenu()

def launch(arg):
    Popen(['steam', arg])

for label, arg in [('Library', 'steam://open/games'), ('Store', 'steam://store'),
                   ('Friends', 'steam://open/friends'), ('Exit Steam', '-shutdown')]:
    menu.addAction(label).triggered.connect(lambda checked, a=arg: launch(a))
tray.setContextMenu(menu)
tray.activated.connect(lambda reason: launch('steam://open/games')
                       if reason == QSystemTrayIcon.ActivationReason.Trigger else None)

deadline = monotonic() + 90

def sync():
    global deadline
    try:
        pid = int((Path.home() / '.steam/steam.pid').read_text())
        if Path(f'/proc/{pid}/exe').readlink() == root / 'steamrtarm64/steam':
            deadline = monotonic() + 3
            if not tray.isVisible():
                tray.show()
            return
    except (OSError, ValueError):
        pass
    if monotonic() > deadline:
        app.quit()

timer = QTimer()
timer.timeout.connect(sync)
timer.start(1500)
sync()
app.exec()
