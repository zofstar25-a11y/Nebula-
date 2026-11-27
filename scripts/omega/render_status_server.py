"""NEBULA read-only status page; supports query parameters added by browsers."""
import json, os, threading, subprocess, tempfile, urllib.request, zipfile, shutil, time
from pathlib import Path
from urllib.parse import urlsplit
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

def diagnostic():
 try:
  root=Path(__file__).resolve().parents[2]
  with tempfile.TemporaryDirectory() as tmp:
   isolated=Path(tmp)/"project"
   isolated.mkdir()
   for rel in ("scenes/floating_island_prototype.tscn","scripts/world/floating_island.gd","scripts/world/island_diagnostics.gd"):
    dest=isolated/rel
    dest.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(root/rel,dest)
   (isolated/"project.godot").write_text('[application]\nconfig/name="NEBULA isolated"\nrun/main_scene="res://scenes/floating_island_prototype.tscn"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n')
   root=isolated
   scene_script=root/"scripts/world/floating_island.gd"
   original=scene_script.read_text()
   scene_script.write_text(original.replace('    _build_island()\n', '    await RenderingServer.frame_post_draw\n    print("OMEGA first frame rendered")\n    _build_island()\n',1).replace('    print("NEBULA_ISLAND_BUILT children=", get_child_count())', '    print("NEBULA_ISLAND_BUILT children=", get_child_count())\n    await RenderingServer.frame_post_draw\n    print("OMEGA full island frame rendered")\n    get_viewport().get_texture().get_image().save_png("/tmp/nebula-omega-frame.png")\n    get_tree().quit()',1))
   xvfb=shutil.which("Xvfb")
   print("OMEGA graphics tools:",{x:shutil.which(x) for x in ("Xvfb","xvfb-run","xauth","glxinfo","apt-get")},flush=True)
   if not xvfb:
    print("OMEGA OpenGL test blocked: virtual display unavailable",flush=True)
    return
   archive=Path(tmp)/"godot.zip"
   print("OMEGA downloading Godot",flush=True)
   urllib.request.urlretrieve("https://github.com/godotengine/godot-builds/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip",archive)
   with zipfile.ZipFile(archive) as z:z.extractall(tmp)
   exe=Path(tmp)/"Godot_v4.3-stable_linux.x86_64"
   exe.chmod(0o755)
   display=subprocess.Popen([xvfb,":93","-screen","0","640x360x24","-nolisten","tcp","-ac"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
   try:
    time.sleep(2)
    if display.poll() is not None:raise RuntimeError("Xvfb startup failed")
    for args in (["--version"],["--path",str(root),"--rendering-method","gl_compatibility","--resolution","640x360","res://scenes/floating_island_prototype.tscn","--audio-driver","Dummy"]):
     print("OMEGA running",args,flush=True)
     p=subprocess.run([str(exe),*args],timeout=180,capture_output=True,text=True,env={**os.environ,"DISPLAY":":93","LIBGL_ALWAYS_SOFTWARE":"1"})
     print(p.stdout,p.stderr,"OMEGA exit",p.returncode,flush=True)
     if p.returncode or "SCRIPT ERROR" in p.stderr:raise RuntimeError("Godot validation failed")
   finally:
    display.terminate()
    display.wait(timeout=5)
   print("OMEGA OpenGL execution complete; visual pixels not certified",flush=True)
 except subprocess.TimeoutExpired as e:print("OMEGA timeout partial output:",e.stdout,e.stderr,flush=True)
 except Exception as e:print("OMEGA diagnostic failed:",repr(e),flush=True)

class Handler(BaseHTTPRequestHandler):
 def respond(self, head_only=False):
  path=urlsplit(self.path).path.rstrip('/') or '/'
  if path=='/favicon.ico':
   self.send_response(204);self.end_headers();return
  if path.startswith('/web/'):
   name=path.removeprefix('/web/')
   if name not in ('nebula.html','nebula.js','nebula.wasm','nebula.pck','test.html','test.js','test.wasm','test.pck'):
    self.send_error(404);return
   source=Path(__file__).resolve().parents[2]/'web'/name
   if not source.is_file():
    body=('<!doctype html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>NEBULA - export en attente</title><style>body{background:#0c1021;color:white;font:17px system-ui;padding:28px;line-height:1.5}a{color:#92d9ff}</style><h2>Test Godot pas encore exporté</h2><p>Le serveur fonctionne, mais les fichiers Godot du test ne sont pas encore publiés. Ce n’est pas un problème de ton téléphone.</p><p>Le protocole OMEGA bloque ce test tant que les fichiers HTML, JS, WASM et PCK ne sont pas tous présents.</p><p><a href="/status">Vérifier les fichiers disponibles</a></p></html>').encode('utf-8')
    self.send_response(503)
    self.send_header('Content-Type','text/html; charset=utf-8')
    self.send_header('Cache-Control','no-store')
    self.send_header('Content-Length',str(len(body)))
    self.end_headers()
    if not head_only:self.wfile.write(body)
    return
   mime={'html':'text/html; charset=utf-8','js':'text/javascript; charset=utf-8','wasm':'application/wasm','pck':'application/octet-stream'}[name.rsplit('.',1)[-1]]
   body=source.read_bytes()
   if name=='nebula.html':
    marker=b'<div id="nebula-version" style="position:fixed;z-index:99999;top:8px;left:8px;right:8px;padding:9px 12px;border-radius:8px;background:rgba(9,17,36,.87);color:#fff;font:13px system-ui;pointer-events:none">NEBULA GODOT | diagnostic Web v2 | 27/11 | Si l ile manque, envoyer une capture</div>'
    body=body.replace(b'<body>',b'<body>'+marker,1)
    # Standalone WebGL2 triangle probe. This does not alter Godot's canvas or island assets.
    probe_html = r'''<div id="nebula-gpu-probe" style="position:fixed;z-index:99998;left:10px;top:110px;background:#101525e8;color:white;padding:8px;border-radius:8px;font:12px sans-serif;max-width:90vw">Test GPU en cours...<canvas id="nebula-test-canvas" width="90" height="90" style="display:block;margin-top:5px;border:1px solid #ddd"></canvas></div><script>(function(){var label=document.getElementById('nebula-gpu-probe');var canvas=document.getElementById('nebula-test-canvas');try{var gl=canvas.getContext('webgl2',{antialias:false});if(!gl){label.firstChild.textContent='WebGL2 indisponible sur ce navigateur';return;}var vs=gl.createShader(gl.VERTEX_SHADER);gl.shaderSource(vs,'#version 300 es\nin vec2 p;void main(){gl_Position=vec4(p,0.,1.);}');gl.compileShader(vs);var fs=gl.createShader(gl.FRAGMENT_SHADER);gl.shaderSource(fs,'#version 300 es\nprecision mediump float;out vec4 col;void main(){col=vec4(1.,0.,0.,1.);}');gl.compileShader(fs);var program=gl.createProgram();gl.attachShader(program,vs);gl.attachShader(program,fs);gl.linkProgram(program);gl.useProgram(program);var buf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,buf);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-0.9,-0.9,0.9,-0.9,0,0.9]),gl.STATIC_DRAW);var loc=gl.getAttribLocation(program,'p');gl.enableVertexAttribArray(loc);gl.vertexAttribPointer(loc,2,gl.FLOAT,false,0,0);gl.viewport(0,0,90,90);gl.clearColor(0,0,0,1);gl.clear(gl.COLOR_BUFFER_BIT);gl.drawArrays(gl.TRIANGLES,0,3);var pixel=new Uint8Array(4);gl.readPixels(45,45,1,1,gl.RGBA,gl.UNSIGNED_BYTE,pixel);label.firstChild.textContent='WebGL2: '+gl.getParameter(gl.VERSION)+' | pixel '+Array.from(pixel).join(',')+' | erreur '+gl.getError();}catch(e){label.firstChild.textContent='Test GPU erreur: '+e.message;}})();</script>'''
    body=body.replace(b'</body>',probe_html.encode('utf-8')+b'</body>',1)
   self.send_response(200)
   self.send_header('Content-Type',mime)
   self.send_header('Cross-Origin-Opener-Policy','same-origin')
   self.send_header('Cross-Origin-Embedder-Policy','require-corp')
   self.send_header('Cache-Control','no-store')
   self.send_header('Content-Length',str(len(body)))
   self.end_headers()
   if not head_only:self.wfile.write(body)
   return
  if path not in ('/','/health','/status','/audit','/preview'):
   self.send_error(404);return
  if path=='/audit':
   web=Path(__file__).resolve().parents[2]/'web'
   checks={}
   for prefix in ('test','nebula'):
    files={ext:web/(prefix+'.'+ext) for ext in ('html','js','wasm','pck')}
    checks[prefix]={'files':{ext:{'exists':p.is_file(),'bytes':p.stat().st_size if p.is_file() else 0} for ext,p in files.items()}}
    checks[prefix]['valid']=all(p.is_file() and p.stat().st_size>0 for p in files.values())
    if checks[prefix]['valid']:
     html=files['html'].read_text(encoding='utf-8')
     js=files['js'].read_text(encoding='utf-8',errors='replace')
     checks[prefix]['html_links_js']=('src="'+prefix+'.js"' in html)
     checks[prefix]['html_links_wasm']=(prefix+'.wasm' in html)
     checks[prefix]['html_links_pck']=(prefix+'.pck' in html)
     checks[prefix]['wasm_magic']=files['wasm'].open('rb').read(4)==bytes((0,97,115,109))
     checks[prefix]['js_engine']=('Engine' in js)
     checks[prefix]['valid']=all((checks[prefix][key] for key in ('html_links_js','html_links_wasm','html_links_pck','wasm_magic','js_engine')))
   body=json.dumps({'checks':checks,'all_valid':all(x['valid'] for x in checks.values()),'note':'File integrity only; browser GPU rendering not verified'},ensure_ascii=False).encode('utf-8')
   self.send_response(200 if all(x['valid'] for x in checks.values()) else 503)
   self.send_header('Content-Type','application/json; charset=utf-8')
   self.send_header('Cache-Control','no-store')
   self.send_header('Content-Length',str(len(body)))
   self.end_headers()
   if not head_only:self.wfile.write(body)
   return
  if path=='/status':
   web=Path(__file__).resolve().parents[2]/'web'
   packs={prefix:{ext:(web/(prefix+'.'+ext)).is_file() and (web/(prefix+'.'+ext)).stat().st_size>0 for ext in ('html','js','wasm','pck')} for prefix in ('nebula','test')}
   body=json.dumps({'project':'NEBULA','render':'online','exports':packs,'ready':{name:all(values.values()) for name,values in packs.items()}},ensure_ascii=False).encode('utf-8')
   mime='application/json; charset=utf-8'
  elif path=='/preview':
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
if os.environ.get('NEBULA_HEADLESS_DIAGNOSTIC', '1') == '1':
 threading.Thread(target=diagnostic,daemon=True).start()
ThreadingHTTPServer(('0.0.0.0',int(os.environ.get('PORT','10000'))),Handler).serve_forever()
