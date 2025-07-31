import http.server
import socketserver
import socket
import pynetbox
import os
import requests
import jinja2

NETBOX_URL = os.environ.get("NETBOX_URL", "http://netbox:8080/")
NETBOX_TOKEN = os.environ.get("NETBOX_TOKEN", "password")
BOOT_TEMPLATES_PATH = os.environ.get("ZTP_BOOT_TEMPLATES_PATH", f"{os.getcwd()}/dhcp-server/templates")
BOOT_TEMPLATE = os.environ.get("ZTP_BOOT_TEMPLATE", "bootscript.j2")

PORT = 5000
ARISTA_SYSTEMMAC_HEADER = "X-Arista-SystemMAC"

class LoggingHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):

    jinja_env = jinja2.Environment(loader=jinja2.FileSystemLoader(BOOT_TEMPLATES_PATH))

    def log_message(self, format, *args):
        print("%s - - [%s] %s" %
              (self.client_address[0],
               self.log_date_time_string(),
               format % args))

    def do_GET(self):
        print(f"\n===== HTTP GET Request from {self.client_address[0]} =====")
        print(f"{self.command} {self.path} {self.request_version}")
        for header, value in self.headers.items():
            print(f"{header}: {value}")
        print("========================================\n")

        nb = pynetbox.api(NETBOX_URL, token=NETBOX_TOKEN)
        interface = next(nb.dcim.interfaces.filter(mac_address=self.headers.get(ARISTA_SYSTEMMAC_HEADER)))
        device = nb.dcim.devices.get(name=interface.device)
        render_config_url = os.path.join(device.url, "render-config/")

        response = requests.post(render_config_url, headers={"Authorization": "Token password"}).json()
        bootscript = self.jinja_env.get_template(BOOT_TEMPLATE).render(netbox_rendered_config=response["content"])

        print(f"\n===== HTTP GET Request from {self.client_address[0]} =====")
        print(f"{self.command} {self.path} {self.request_version}")
        print(f"\nRetrieved the following configuration from {render_config_url}:\n")
        print(bootscript)
        print("========================================\n")

        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Lenght", len(bootscript))
        self.end_headers()

        self.wfile.write(bootscript.encode('utf-8'))

# Start server
if __name__ == '__main__':
    with socketserver.TCPServer(("", PORT), LoggingHTTPRequestHandler) as httpd:
        httpd.socket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        print(f"Serving HTTP on 0.0.0.0 port {PORT} (http://0.0.0.0:{PORT}/) ...")
        httpd.serve_forever()
