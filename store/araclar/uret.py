"""Ham ekran görüntülerinden mağaza görselleri: python uret.py <ham klasör> <phone|tablet|feature> [dil...]"""
import json, os, subprocess, sys, tempfile, io
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import urlencode
raw, kind, only = os.path.abspath(sys.argv[1]).replace('\\', '/'), sys.argv[2], sys.argv[3:]
here = os.path.dirname(os.path.abspath(__file__)); store = os.path.dirname(here)
cap = json.load(io.open(store + '/captions.json', encoding='utf-8'))
APP = {'zh-HK': 'zh-TW', 'id': 'id-ID', 'ur': 'ur-PK', 'vi': 'vi-VN', 'th': 'th-TH'}
CH = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
size = {'phone': (1080, 1920), 'tablet': (1600, 2560), 'feature': (1024, 500)}[kind]
jobs = []
for lang, c in cap.items():
    if only and lang not in only: continue
    out = f'{store}/{lang}/{kind}'; os.makedirs(out, exist_ok=True)
    src = lambda n: f'file:///{raw}/{APP.get(lang, lang)}-{n}.png'
    name = c['title'].replace('：', ':').split(':')[0].strip()
    if kind == 'feature': jobs.append((f'{out}/1.png', dict(k=kind, n=1, l=lang, t=name, s=c['captions'][0], i=src(1))))
    else:
        for n in range(1, 6 if kind == 'phone' else 5):
            jobs.append((f'{out}/{n}.png', dict(k=kind, n=n, l=lang, t=c['captions'][n - 1], i=src(n))))
def run(a):
    i, (out, q) = a
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as t:
        subprocess.run([CH, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files', f'--user-data-dir={t}',
            '--window-size=%d,%d' % size, '--screenshot=' + out, 'file:///' + here.replace('\\', '/') + '/sablon.html?' + urlencode(q)],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    return os.path.exists(out)
with ThreadPoolExecutor(5) as e: r = list(e.map(run, enumerate(jobs)))
print(kind, sum(r), '/', len(jobs))
