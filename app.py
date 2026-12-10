# Aerografo (nombre provisorio)
# SPDX-License-Identifier: GPL-3.0-or-later
# Este programa se distribuye SIN NINGUNA GARANTIA. Ver el archivo LICENSE.
"""Arranca el servidor local y abre la ventana (o el navegador con --navegador, o si falta pywebview)."""

import sys
import threading
import webbrowser

import servidor

VERSION = "0.10.0"


def main(argv):
    navegador = "--navegador" in argv
    srv, token, _ = servidor.crear(8793 if "--puerto-fijo" in argv else 0)
    url = "http://127.0.0.1:%d/%s/" % (srv.server_address[1], token)
    hilo = threading.Thread(target=srv.serve_forever, daemon=True)
    hilo.start()
    print(url, flush=True)
    if not navegador:
        try:
            import webview
            webview.create_window("Aerografo", url, width=1380, height=860, min_size=(960, 640), background_color="#141211")
            webview.start()
            srv.shutdown()
            return 0
        except Exception as e:  # sin pywebview o sin WebView2: se sigue en el navegador
            print("Sin ventana propia (%s): abro el navegador." % e.__class__.__name__, flush=True)
    webbrowser.open(url)
    try:
        hilo.join()
    except KeyboardInterrupt:
        srv.shutdown()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
