"""NEBULA: minimal read-only pipeline status, no credentials or user data."""
import json, os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
class Handler(BaseHTTPRequestHandler):
 def do_GET(self):
  if self.path not in ('/','/health','/status'):
   self.send_error(404);return
  data={'project':'NEBULA','phase':'0','pipeline':'Python + trimesh + GitHub Actions','blender':False,'artistic_validation':'pending','github_workflow':'omega-mesh-no-blender.yml','status':'online','render_is_not_a_build_runner':True}
  payload=json.dumps(data,ensure_ascii=False).encode()
  self.send_response(200)
  self.send_header('Content-Type','application/json; charset=utf-8')
  self.send_header('Cache-Control','no-store')
  self.send_header('X-Content-Type-Options','nosniff')
  self.send_header('Content-Length',str(len(payload)))
  self.end_headers();self.wfile.write(payload)
ThreadingHTTPServer(('0.0.0.0',int(os.environ.get('PORT','10000'))),Handler).serve_forever()
