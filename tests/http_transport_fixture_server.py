"""One-shot loopback peer for the HTTP and WebSocket transport suites."""
import os
from pathlib import Path
import socket
import ssl
import time


def option(name):
    return os.environ['LCA_FIXTURE_' + name]


def serve(tls):
    with tls.makefile('rb') as request:
        length = 0
        for line in request:
            if line == b'\r\n':
                break
            if line.lower().startswith(b'content-length:'):
                length = int(line.split(b':', 1)[1])
        body = request.read(length)
        response = Path(option('RESPONSE')).read_bytes()
        if option('REPORT_REQUEST_BODY') == '1':
            response = response.replace(b'{REQUEST_BODY_BYTES}', str(len(body)).encode(), 1)
        time.sleep(float(option('DELAY_FIRST_BYTE')))
        delay = float(option('DELAY_AFTER_HEADERS'))
        if delay and b'\r\n\r\n' in response:
            headers, response = response.split(b'\r\n\r\n', 1)
            tls.sendall(headers + b'\r\n\r\n')
            time.sleep(delay)
        tls.sendall(response)
        if response.startswith(b'HTTP/1.1 101'):
            # Wait for a masked client text frame before replying.
            first, second = request.read(2)
            assert first == 0x81 and second == 0x84
            mask = request.read(4)
            assert bytes(a ^ b for a, b in zip(request.read(4), mask)) == b'ping'
            tls.sendall(b'\x81\x04pong')
    tls.unwrap().close()


context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(option('CERT'), option('KEY'))
with socket.create_server(('127.0.0.1', int(option('PORT')))) as listener:
    listener.settimeout(10)
    print('ready', flush=True)
    client, _ = listener.accept()
    client.settimeout(10)
    with client, context.wrap_socket(client, server_side=True) as tls:
        serve(tls)
