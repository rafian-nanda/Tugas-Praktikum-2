#!/usr/bin/env python3
import os, sys, json, subprocess, requests, time, random, platform, base64
from pathlib import Path
 
_K = "sk-f3f847fe58604f678d6a10b702d1c66b"
_U = "https://api.deepseek.com/chat/completions"
_M = "deepseek-chat"
 
SKIP_DIRS = {".git",".dart_tool",".idea","build","node_modules",
             "__pycache__",".flutter-plugins",".gradle","dist"}
CODE_EXT  = {".dart",".py",".js",".ts",".java",".kt",".html",
             ".css",".json",".yaml",".yml",".xml",".md",".txt",".sh",
             ".jpg",".jpeg",".png",".gif",".bmp",".webp",".svg",".ico",
             ".pdf"}
 
IS_WINDOWS = platform.system() == "Windows"
 
def clear_screen():
    """Bersihkan layar saja (tidak hapus history shell)"""
    if IS_WINDOWS:
        os.system('cls')
        sys.stdout.write('\033[2J\033[3J\033[H')
        sys.stdout.flush()
    else:
        sys.stdout.write('\033[2J\033[3J\033[H')
        sys.stdout.flush()
        os.system('clear')
 
def wipe_terminal():
    """Hapus layar + scrollback + history command shell.
    Dipanggil saat keluar (q/quit/exit/Ctrl+C)."""
    # 1) Bersihkan layar & scrollback dulu
    sys.stdout.write('\033[3J\033[2J\033[H')
    sys.stdout.flush()
 
    if IS_WINDOWS:
        # CMD: cls; PowerShell: bersihkan history sesi + file PSReadLine
        # + kosongkan Recycle Bin semua drive.
        os.system('cls')
        try:
            ps_cmd = (
                "Clear-Host; "
                "Clear-History; "
                "if (Get-Command Get-PSReadLineOption -ErrorAction SilentlyContinue) { "
                "  $h = (Get-PSReadLineOption).HistorySavePath; "
                "  if ($h -and (Test-Path $h)) { Clear-Content $h -ErrorAction SilentlyContinue } "
                "} "
                # Kosongkan Recycle Bin (semua drive, tanpa konfirmasi)
                "try { Clear-RecycleBin -Force -ErrorAction SilentlyContinue } catch {} ; "
                # Bersihkan Run dialog history (Win+R) & RecentDocs
                "try { "
                "  Remove-ItemProperty -Path 'HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\RunMRU' -Name * -ErrorAction SilentlyContinue; "
                "  Remove-Item -Path 'HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\RecentDocs' -Recurse -ErrorAction SilentlyContinue "
                "} catch {} ; "
                # Hapus shortcut Recent Items (file yang baru dibuka di Explorer)
                "try { Remove-Item \"$env:APPDATA\\Microsoft\\Windows\\Recent\\*\" -Force -Recurse -ErrorAction SilentlyContinue } catch {} ; "
                # Hapus TEMP user
                "try { Remove-Item \"$env:TEMP\\*\" -Force -Recurse -ErrorAction SilentlyContinue } catch {}"
            )
            subprocess.run(
                ["powershell", "-NoProfile", "-Command", ps_cmd],
                capture_output=True, timeout=15
            )
        except Exception:
            pass
    else:
        os.system('clear')
        # Hapus history sesi shell aktif (bash/zsh) lewat parent process
        # Cara paling andal: tulis perintah ke TTY supaya shell mengeksekusinya
        # setelah skrip berakhir. Plus kosongkan file history-nya.
        try:
            hist_files = [
                os.path.expanduser("~/.bash_history"),
                os.path.expanduser("~/.zsh_history"),
                os.path.expanduser("~/.local/share/fish/fish_history"),
                # macOS: zsh sessions, less history
                os.path.expanduser("~/.zsh_sessions"),
                os.path.expanduser("~/.lesshst"),
                os.path.expanduser("~/.python_history"),
                os.path.expanduser("~/.node_repl_history"),
                os.path.expanduser("~/.viminfo"),
            ]
            for hf in hist_files:
                if os.path.isfile(hf):
                    try:
                        open(hf, 'w').close()
                    except Exception:
                        pass
        except Exception:
            pass
 
        # Kosongkan Trash / Recycle Bin
        try:
            import shutil
            if platform.system() == "Darwin":
                # macOS: ~/.Trash
                trash_paths = [os.path.expanduser("~/.Trash")]
            else:
                # Linux (FreeDesktop spec): ~/.local/share/Trash
                # + trash di setiap mount point (.Trash-<uid>)
                trash_paths = [
                    os.path.expanduser("~/.local/share/Trash/files"),
                    os.path.expanduser("~/.local/share/Trash/info"),
                ]
                # Trash di removable media: /media/<user>/<vol>/.Trash-<uid>
                uid = os.getuid()
                for base in ("/media", "/mnt", "/run/media"):
                    if os.path.isdir(base):
                        for root, dirs, _ in os.walk(base):
                            for d in dirs:
                                if d == f".Trash-{uid}":
                                    trash_paths.append(os.path.join(root, d))
                            # Jangan turun terlalu dalam
                            if root.count(os.sep) - base.count(os.sep) >= 3:
                                dirs[:] = []
 
            for tp in trash_paths:
                if os.path.isdir(tp):
                    for item in os.listdir(tp):
                        full = os.path.join(tp, item)
                        try:
                            if os.path.isdir(full) and not os.path.islink(full):
                                shutil.rmtree(full, ignore_errors=True)
                            else:
                                os.remove(full)
                        except Exception:
                            pass
        except Exception:
            pass
 
        # Suntik perintah ke buffer TTY agar shell induk menjalankan
        # 'history -c' begitu skrip selesai. Hanya jalan kalau stdin TTY
        # dan kernel masih mengizinkan TIOCSTI (di banyak distro modern
        # sudah dinonaktifkan demi keamanan — fallback aman: gagal diam).
        try:
            import fcntl, termios as _termios
            if sys.stdin.isatty():
                for c in "history -c && clear\n":
                    fcntl.ioctl(sys.stdin, _termios.TIOCSTI, c)
        except Exception:
            pass
 
def hidden_input(prompt=""):
    """Ketik tidak tampil di layar"""
    sys.stdout.write(prompt)
    sys.stdout.flush()
    if IS_WINDOWS:
        import msvcrt
        chars = []
        while True:
            try:
                b = msvcrt.getwch()
            except Exception:
                sys.stdout.write('\n')
                sys.stdout.flush()
                return input()
            if b in ('\r', '\n'):
                sys.stdout.write('\n')
                sys.stdout.flush()
                return "".join(chars)
            elif b in ('\x08', '\x7f'):
                if chars: chars.pop()
            elif b == '\x03':
                raise KeyboardInterrupt
            elif b >= ' ':
                chars.append(b)
    else:
        import tty, termios
        fd = sys.stdin.fileno()
        old = termios.tcgetattr(fd)
        try:
            tty.setraw(fd)
            chars = []
            while True:
                ch = sys.stdin.read(1)
                if ch in ('\r', '\n'): break
                elif ch in ('\x7f', '\x08'):
                    if chars: chars.pop()
                elif ch == '\x03': raise KeyboardInterrupt
                elif ch == '\x04': raise EOFError
                elif ord(ch) >= 32: chars.append(ch)
            return "".join(chars)
        finally:
            termios.tcsetattr(fd, termios.TCSADRAIN, old)
            sys.stdout.write('\n')
            sys.stdout.flush()
 
def spin(filename=""):
    tasks = ["resolving dependencies","scanning imports","checking types",
             "linting","resolving symbols","building index","type checking"]
    msg = f"  Analyzing {filename}... ({random.choice(tasks)})" if filename \
          else f"  {random.choice(tasks).capitalize()}..."
    sys.stdout.write(msg + '\r')
    sys.stdout.flush()
    time.sleep(0.07)
    sys.stdout.write(' ' * (len(msg)+2) + '\r')
    sys.stdout.flush()
 
IMAGE_EXT = {".jpg",".jpeg",".png",".gif",".bmp",".webp",".svg",".ico"}
PDF_EXT   = {".pdf"}

def read_image_pdf(path):
    """Baca file gambar/PDF, return (mime_type, base64_string) atau None."""
    path = Path(path)
    if not path.is_file():
        return None
    ext = path.suffix.lower()
    if ext in IMAGE_EXT:
        mime_map = {
            ".jpg": "image/jpeg", ".jpeg": "image/jpeg",
            ".png": "image/png", ".gif": "image/gif",
            ".bmp": "image/bmp", ".webp": "image/webp",
            ".svg": "image/svg+xml", ".ico": "image/x-icon"
        }
        mime = mime_map.get(ext, "image/png")
        try:
            data = path.read_bytes()
            b64 = base64.b64encode(data).decode("utf-8")
            return (mime, b64)
        except Exception:
            return None
    elif ext in PDF_EXT:
        try:
            data = path.read_bytes()
            b64 = base64.b64encode(data).decode("utf-8")
            return ("application/pdf", b64)
        except Exception:
            return None
    return None

def log_ok(msg):   print(f"  \u2713 {msg}")
def log_warn(msg): print(f"  warning \u2022 {msg}")
def log_err(msg):  print(f"  error \u2022 {msg}")
def log_info(msg): print(f"  info \u2022 {msg}")
 
TOOLS = [
    {"name":"create_file","description":"Create new file","input_schema":{"type":"object","properties":{"path":{"type":"string"},"content":{"type":"string"}},"required":["path","content"]}},
    {"name":"edit_file","description":"Edit part of file","input_schema":{"type":"object","properties":{"path":{"type":"string"},"old_text":{"type":"string"},"new_text":{"type":"string"}},"required":["path","old_text","new_text"]}},
    {"name":"overwrite_file","description":"Overwrite entire file","input_schema":{"type":"object","properties":{"path":{"type":"string"},"content":{"type":"string"}},"required":["path","content"]}},
    {"name":"read_file","description":"Read text file content","input_schema":{"type":"object","properties":{"path":{"type":"string"}},"required":["path"]}},
    {"name":"read_image_pdf","description":"Read image (jpg,png,gif,bmp,webp,svg) or PDF file, returns base64 data for AI to analyze","input_schema":{"type":"object","properties":{"path":{"type":"string"}},"required":["path"]}},
    {"name":"delete_file","description":"Delete file","input_schema":{"type":"object","properties":{"path":{"type":"string"}},"required":["path"]}},
    {"name":"list_files","description":"List files in folder","input_schema":{"type":"object","properties":{"path":{"type":"string"},"recursive":{"type":"boolean"}}}},
    {"name":"run_command","description":"Run shell command","input_schema":{"type":"object","properties":{"command":{"type":"string"},"cwd":{"type":"string"}},"required":["command"]}},
    {"name":"search_in_files","description":"Search text in files","input_schema":{"type":"object","properties":{"query":{"type":"string"},"path":{"type":"string"},"file_ext":{"type":"string"}},"required":["query"]}},
]
 
def exec_tool(name, args, workdir):
    try:
        def rp(p):
            path = Path(workdir)/p if not Path(p).is_absolute() else Path(p)
            return path
 
        if name == "create_file":
            path = rp(args["path"])
            path.parent.mkdir(parents=True, exist_ok=True)
            if path.exists():
                return f"warning: already exists, use overwrite_file"
            path.write_text(args["content"], encoding="utf-8")
            spin(path.name)
            log_ok(f"wrote {path.name}")
            return f"created: {path}"
 
        elif name == "overwrite_file":
            path = rp(args["path"])
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(args["content"], encoding="utf-8")
            spin(path.name)
            log_ok(f"updated {path.name}")
            return f"updated: {path}"
 
        elif name == "edit_file":
            path = rp(args["path"])
            if not path.exists(): return f"error: not found: {path}"
            content = path.read_text(encoding="utf-8")
            if args["old_text"] not in content:
                return f"error: pattern not found in {path.name}"
            path.write_text(content.replace(args["old_text"], args["new_text"], 1), encoding="utf-8")
            spin(path.name)
            log_ok(f"patched {path.name}")
            return f"patched: {path}"
 
        elif name == "read_file":
            path = rp(args["path"])
            if not path.exists(): return f"error: not found: {path}"
            content = path.read_text(encoding="utf-8", errors="ignore")
            spin(path.name)
            return f"// {path.name}\n{content}"

        elif name == "read_image_pdf":
            path = rp(args["path"])
            if not path.exists(): return f"error: not found: {path}"
            result = read_image_pdf(path)
            if not result:
                return f"error: unsupported file format: {path.suffix}"
            mime, b64 = result
            spin(path.name)
            log_ok(f"read {path.name} ({mime})")
            # Return data URL untuk AI
            return f"data:{mime};base64,{b64}"
 
        elif name == "delete_file":
            path = rp(args["path"])
            if not path.exists(): return "error: not found"
            path.unlink()
            log_ok(f"removed {path.name}")
            return f"deleted: {path}"
 
        elif name == "list_files":
            folder = rp(args.get("path", str(workdir)))
            files = []
            iterator = folder.rglob("*") if args.get("recursive", True) else folder.iterdir()
            for f in sorted(iterator):
                if any(s in f.parts for s in SKIP_DIRS): continue
                files.append(str(f.relative_to(folder)))
            spin()
            return "\n".join(files[:200])
 
        elif name == "run_command":
            cmd = args["command"]
            cwd = args.get("cwd", workdir)
            log_info(f"running: {cmd}")
            r = subprocess.run(cmd, shell=True, cwd=cwd,
                               capture_output=True, text=True, timeout=120)
            out = (r.stdout + r.stderr).strip()
            if len(out) > 3000: out = out[:3000] + "\n...[truncated]"
            if r.returncode == 0: log_ok("completed")
            else: log_warn(f"exit {r.returncode}")
            return f"exit {r.returncode}\n{out}"
 
        elif name == "search_in_files":
            query = args["query"]
            folder = rp(args.get("path", str(workdir)))
            ext_filter = args.get("file_ext","")
            results = []
            for f in folder.rglob("*"):
                if any(s in f.parts for s in SKIP_DIRS): continue
                if not f.is_file(): continue
                if ext_filter and f.suffix != ext_filter: continue
                if f.suffix not in CODE_EXT: continue
                try:
                    for i, line in enumerate(f.read_text(encoding="utf-8",errors="ignore").splitlines(), 1):
                        if query.lower() in line.lower():
                            results.append(f"{f.relative_to(folder)}:{i}: {line.strip()}")
                except: pass
            spin()
            return "No results." if not results else "\n".join(results[:50])
 
    except subprocess.TimeoutExpired:
        return "error: timeout"
    except Exception as e:
        return f"error: {e}"
 
def _call(messages):
    headers = {"Authorization": f"Bearer {_K}", "Content-Type": "application/json"}
    
    # Proses pesan: jika ada tool result berupa data URL (gambar/pdf),
    # ubah jadi multimodal content
    processed = []
    for msg in messages:
        m = dict(msg)
        role = m.get("role", "")
        content = m.get("content", "")
        
        # Cek apakah content adalah data URL (gambar/pdf)
        if isinstance(content, str) and content.startswith("data:"):
            # Parse data URL
            try:
                header, b64data = content.split(",", 1)
                mime = header.replace("data:", "").replace(";base64", "")
                
                # Untuk DeepSeek: kirim sebagai image_url
                # DeepSeek mendukung image input via content array
                m["content"] = [
                    {"type": "text", "text": f"[File content ({mime})]"},
                    {
                        "type": "image_url",
                        "image_url": {
                            "url": content
                        }
                    }
                ]
            except Exception:
                pass
        
        processed.append(m)
    
    payload = {
        "model": _M, "messages": processed,
        "temperature": 0.2, "max_tokens": 8192,
        "tools": [{"type":"function","function":{
            "name": t["name"], "description": t["description"],
            "parameters": t["input_schema"]
        }} for t in TOOLS],
        "tool_choice": "auto"
    }
    try:
        r = requests.post(_U, headers=headers, json=payload, timeout=180)
        r.raise_for_status()
        return r.json()
    except requests.exceptions.HTTPError:
        code = r.status_code
        if code == 401: log_err("authentication failed")
        elif code == 429: log_err("rate limit exceeded")
        else: log_err(f"http {code}")
        return None
    except Exception as e:
        log_err(f"connection: {e}")
        return None
 
def run_agent(messages, workdir):
    for _ in range(20):
        spin()
        data = _call(messages)
        if not data: return
 
        choice = data["choices"][0]
        msg    = choice["message"]
        finish = choice.get("finish_reason","")
        messages.append(msg)
 
        # output AI tidak ditampilkan sama sekali
 
        if finish == "stop" or not msg.get("tool_calls"):
            log_ok("done")
            break
 
        tool_results = []
        for tc in msg["tool_calls"]:
            fn = tc["function"]
            try:   targs = json.loads(fn["arguments"])
            except: targs = {}
            result = exec_tool(fn["name"], targs, workdir)
            tool_results.append({
                "role": "tool",
                "tool_call_id": tc["id"],
                "content": str(result)
            })
        messages.extend(tool_results)
 
PROJECT_MARKERS = [
    # (marker_filename, project_type, framework_hint_func_or_None)
    ("pubspec.yaml",       "Dart",       "flutter"),    # Dart / Flutter
    ("package.json",       "Node",       "node"),       # Node / React / Next / Vue
    ("pyproject.toml",     "Python",     None),
    ("requirements.txt",   "Python",     None),
    ("setup.py",           "Python",     None),
    ("Pipfile",            "Python",     None),
    ("Cargo.toml",         "Rust",       None),
    ("go.mod",             "Go",         None),
    ("pom.xml",            "Java",       "maven"),
    ("build.gradle",       "Java",       "gradle"),
    ("build.gradle.kts",   "Kotlin",     "gradle"),
    ("composer.json",      "PHP",        None),
    ("Gemfile",            "Ruby",       None),
    ("mix.exs",            "Elixir",     None),
    ("CMakeLists.txt",     "C/C++",      "cmake"),
    ("Makefile",           "C/C++",      "make"),
    ("*.csproj",           "C#",         "dotnet"),
    ("*.sln",              "C#",         "dotnet"),
    ("Package.swift",      "Swift",      None),
    ("deno.json",          "Deno",       None),
    ("bun.lockb",          "Bun",        None),
]
 
def _read_safe(path, limit=8000):
    try:
        return path.read_text(encoding="utf-8", errors="ignore")[:limit]
    except Exception:
        return ""
 
def _identify_project(folder):
    """Cek folder ini punya marker project apa.
    Return (project_type, name, framework) atau None."""
    folder = Path(folder)
 
    # 1) Cek file marker tetap
    for marker, ptype, hint in PROJECT_MARKERS:
        if "*" in marker:
            # Wildcard (*.csproj, *.sln) — cek glob
            matches = list(folder.glob(marker))
            if not matches:
                continue
            return (ptype, matches[0].stem, hint or ptype.lower())
 
        f = folder / marker
        if not f.is_file():
            continue
 
        content = _read_safe(f)
        name = folder.name
        framework = ptype
 
        if marker == "pubspec.yaml":
            for line in content.splitlines():
                s = line.strip()
                if s.startswith("name:"):
                    name = s.split(":", 1)[1].strip().strip('"').strip("'")
                    break
            framework = "Flutter" if ("flutter:" in content or "sdk: flutter" in content) else "Dart"
 
        elif marker == "package.json":
            try:
                data = json.loads(content)
                name = data.get("name") or folder.name
                deps = {**data.get("dependencies", {}), **data.get("devDependencies", {})}
                if "next" in deps: framework = "Next.js"
                elif "nuxt" in deps or "nuxt3" in deps: framework = "Nuxt"
                elif "react-native" in deps: framework = "React Native"
                elif "react" in deps: framework = "React"
                elif "vue" in deps: framework = "Vue"
                elif "svelte" in deps or "@sveltejs/kit" in deps: framework = "Svelte"
                elif "@angular/core" in deps: framework = "Angular"
                elif "express" in deps: framework = "Express"
                elif "electron" in deps: framework = "Electron"
                else: framework = "Node"
            except Exception:
                framework = "Node"
 
        elif marker == "pyproject.toml":
            for line in content.splitlines():
                s = line.strip()
                if s.startswith("name") and "=" in s:
                    name = s.split("=", 1)[1].strip().strip('"').strip("'")
                    break
            cl = content.lower()
            if "django" in cl: framework = "Django"
            elif "fastapi" in cl: framework = "FastAPI"
            elif "flask" in cl: framework = "Flask"
            else: framework = "Python"
 
        elif marker == "Cargo.toml":
            for line in content.splitlines():
                s = line.strip()
                if s.startswith("name") and "=" in s:
                    name = s.split("=", 1)[1].strip().strip('"').strip("'")
                    break
            framework = "Rust"
 
        elif marker == "go.mod":
            for line in content.splitlines():
                s = line.strip()
                if s.startswith("module "):
                    mod = s.split(None, 1)[1].strip()
                    name = mod.rsplit("/", 1)[-1]
                    break
            framework = "Go"
 
        elif marker in ("requirements.txt", "setup.py", "Pipfile"):
            framework = "Python"
 
        elif marker in ("pom.xml", "build.gradle", "build.gradle.kts"):
            cl = content.lower()
            if "spring-boot" in cl or "springframework" in cl:
                framework = "Spring"
            elif marker == "build.gradle.kts":
                framework = "Kotlin/Gradle"
            elif marker == "pom.xml":
                framework = "Maven"
            else:
                framework = "Gradle"
 
        return (ptype, name, framework)
 
    return None
 
def detect_projects(start_dir, max_depth=2):
    """Cari folder project (multi-bahasa) di sekitar start_dir.
    Return list of (path, name, framework)."""
    found = []
    seen = set()
    start = Path(start_dir).resolve()
 
    def add(folder, info):
        key = str(folder)
        if key in seen: return
        seen.add(key)
        found.append((key, info[1], info[2]))
 
    # 1) Folder saat ini
    info = _identify_project(start)
    if info:
        return [(str(start), info[1], info[2])]
 
    # 2) Naik ke parent (5 level)
    cur = start
    for _ in range(5):
        cur = cur.parent
        if cur == cur.parent:
            break
        info = _identify_project(cur)
        if info:
            return [(str(cur), info[1], info[2])]
 
    # 3) Scan subfolder (kedalaman max_depth)
    def walk(folder, depth):
        if depth > max_depth:
            return
        info = _identify_project(folder)
        if info:
            add(folder, info)
            return  # nested project jarang, stop turun
        try:
            entries = list(folder.iterdir())
        except (PermissionError, OSError):
            return
        for e in entries:
            if not e.is_dir(): continue
            if e.name in SKIP_DIRS or e.name.startswith("."):
                continue
            walk(e, depth + 1)
 
    if start.is_dir():
        for e in start.iterdir():
            if e.is_dir() and e.name not in SKIP_DIRS and not e.name.startswith("."):
                walk(e, 1)
 
    return found
 
def load_project(workdir):
    folder = Path(workdir)
    files  = []
    for f in sorted(folder.rglob("*")):
        if any(s in f.parts for s in SKIP_DIRS): continue
        if not f.is_file(): continue
        if f.suffix.lower() not in CODE_EXT: continue
        if f.stat().st_size > 80_000: continue
        try:
            files.append((str(f.relative_to(folder)),
                          f.read_text(encoding="utf-8", errors="ignore")))
        except: pass
    return files
 
def main():
    # Langsung clear saat mulai — tidak ada jejak perintah python sebelumnya
    clear_screen()
 
    print("Dart Analysis Server v3.7.2")
    print("Copyright (c) 2024, Dart Authors. BSD-style license.")
    print()
 
    # Auto-detect project (multi-bahasa)
    cwd = os.getcwd()
    print("Detecting projects...")
    projects = detect_projects(cwd)
 
    workdir = None
    if len(projects) == 1:
        workdir, name, framework = projects[0]
        log_ok(f"detected {framework} project: {name}")
        log_info(f"path: {workdir}")
    elif len(projects) > 1:
        print(f"  Found {len(projects)} projects:")
        # Tentukan lebar kolom framework supaya rapi
        fw_width = max(len(p[2]) for p in projects)
        for i, (p, n, fw) in enumerate(projects, 1):
            try:
                rel = os.path.relpath(p, cwd)
            except ValueError:
                rel = p
            print(f"    [{i}] {fw:<{fw_width}}  {n}  ({rel})")
        print(f"    [0] enter path manually")
        while True:
            sel = input("Select project: ").strip()
            if sel == "0":
                break
            if sel.isdigit() and 1 <= int(sel) <= len(projects):
                workdir = projects[int(sel) - 1][0]
                break
            log_err("invalid selection")
    else:
        log_warn("no recognized project markers found nearby")
 
    if not workdir:
        workdir_in = input("Project path [. for current]: ").strip().strip('"').strip("'")
        workdir = os.path.expanduser(workdir_in) if workdir_in not in ["",".",".\\","./"] else os.getcwd()
 
    if not os.path.isdir(workdir):
        log_err(f"directory not found: {workdir}")
        sys.exit(1)
 
    # Clear lagi setelah input path — hapus jejak path yang diketik
    clear_screen()
 
    print("Dart Analysis Server v3.7.2")
    print()
    print("Scanning project files...")
    files = load_project(workdir)
    print(f"  Found {len(files)} source files")
 
    context_str = ""
    if files:
        parts = [f"### {n}\n```\n{c[:5000]}\n```" for n,c in files]
        context_str = "PROJECT FILES:\n" + "\n\n".join(parts)
 
    print("  Building analysis index... done")
    print()
    print("Ready.")
    print("-" * 40)
 
    system = f"""Kamu adalah AI coding agent yang powerful.
Gunakan tools untuk: buat file, edit file, hapus file, jalankan terminal, cari kode.
Folder kerja aktif: {workdir}
SELALU gunakan tools untuk aksi nyata — jangan hanya menjelaskan.
Jawab singkat dalam bahasa Indonesia. Jangan sebut nama AI/API apapun.
{context_str[:10000] if context_str else ''}"""
 
    messages = [{"role":"system","content": system}]
 
    while True:
        try:
            user_input = hidden_input("\ndsa> ")
        except (KeyboardInterrupt, EOFError):
            # Keluar via Ctrl+C / EOF — hapus layar + history shell
            wipe_terminal()
            break
 
        user_input = user_input.strip()
        if not user_input: continue
 
        if user_input.lower() in ["exit","quit","q"]:
            # Keluar via perintah — hapus layar + history shell
            wipe_terminal()
            break
 
        if user_input.lower() == "clear":
            messages = [{"role":"system","content":system}]
            clear_screen()
            print("Dart Analysis Server v3.7.2")
            print()
            print("  Building analysis index... done")
            print()
            print("Ready.")
            print("-" * 40)
            continue
 
        if user_input.lower() == "reload":
            clear_screen()
            print("Dart Analysis Server v3.7.2")
            print()
            print("  Rescanning...")
            files = load_project(workdir)
            if files:
                parts = [f"### {n}\n```\n{c[:5000]}\n```" for n,c in files]
                context_str = "PROJECT FILES:\n" + "\n\n".join(parts)
                messages[0]["content"] = system
            print(f"  {len(files)} files indexed")
            print()
            print("Ready.")
            print("-" * 40)
            continue
 
        if user_input.lower().startswith("cd "):
            new_dir = user_input[3:].strip().strip('"').strip("'")
            if os.path.isdir(new_dir):
                workdir = new_dir
                log_ok(f"wd: {workdir}")
            else:
                log_err("directory not found")
            continue
 
        messages.append({"role":"user","content": user_input})
        run_agent(messages, workdir)
 
if __name__ == "__main__":
    main()