"""NEBULA read-only status page; supports query parameters added by browsers."""
import json, os
from pathlib import Path
from urllib.parse import urlsplit
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

class Handler(BaseHTTPRequestHandler):
 def respond(self, head_only=False):
  path=urlsplit(self.path).path.rstrip('/') or '/'
  if path=='/favicon.ico':
   self.send_response(204);self.end_headers();return
  if path.startswith('/web/'):
   name=path.removeprefix('/web/')
   if name not in ('nebula.html','nebula.js','nebula.wasm','nebula.pck'):
    self.send_error(404);return
   source=Path(__file__).resolve().parents[2]/'web'/name
   if not source.is_file():
    self.send_error(404,'Godot Web export not deployed');return
   mime={'html':'text/html; charset=utf-8','js':'text/javascript; charset=utf-8','wasm':'application/wasm','pck':'application/octet-stream'}[name.rsplit('.',1)[-1]]
   body=source.read_bytes()
   if name=='nebula.html':
    marker=b'<div id="nebula-version" style="position:fixed;z-index:99999;top:8px;left:8px;right:8px;padding:9px 12px;border-radius:8px;background:rgba(9,17,36,.87);color:#fff;font:13px system-ui;pointer-events:none">NEBULA GODOT | diagnostic Web v2 | 27/11 | Si l ile manque, envoyer une capture</div>'
    body=body.replace(b'<body>',b'<body>'+marker,1)
   self.send_response(200)
   self.send_header('Content-Type',mime)
   self.send_header('Cache-Control','no-store')
   self.send_header('Content-Length',str(len(body)))
   self.end_headers()
   if not head_only:self.wfile.write(body)
   return
  if path not in ('/','/health','/status','/preview'):
   self.send_error(404);return
  if path=='/preview':
   body=Path(__file__).with_name('nebula_preview.html').read_bytes()
   mime='text/html; charset=utf-8'
  elif path=='/':
   body='''<!doctype html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>NEBULA - OMEGA</title><style>body{background:#0a1022;color:#eef2ff;font:16px system-ui;margin:0;display:grid;min-height:100vh;place-items:center}main{max-width:550px;padding:32px;border:1px solid #435477;border-radius:20px;background:#141e37}h1{color:#b6c7ff}small{color:#b9c6de}.ok{color:#7cf1b2}</style><main><h1>NEBULA &middot; OMEGA</h1><p class="ok">Serveur de controle en ligne</p><p>Phase 0 : pipeline de generation 3D sans Blender.</p><p><a href='/web/nebula.html' style='color:#9ce4ff'>Ouvrir la vraie ile Godot 3D NEBULA</a></p><p><a href='/preview' style='color:#9ce4ff'>Ancienne maquette technique (archive)</a></p><small>Service de statut uniquement &middot; Offre gratuite &middot; Aucun autre projet modifie</small></main></html>'''.encode('utf-8')
   mime='text/html; charset=utf-8'
  else:
   body=json.dumps({'project':'NEBULA','status':'online','phase':0,'blender':False,'3d_preview':'pending'}).encode()
   mime='application/json; charset=utf-8'
  self.send_response(200)
  self.send_header('Content-Type',mime)
  self.send_header('Cache-Control','no-store')
  self.send_header('X-Content-Type-Options','nosniff')
  self.send_header('Content-Length',str(len(body)))
  self.end_headers()
  if not head_only:self.wfile.write(body)
 def do_GET(self):self.respond()
 def do_HEAD(self):self.respond(True)
ThreadingHTTPServer(('0.0.0.0',int(os.environ.get('PORT','10000'))),Handler).serve_forever()
