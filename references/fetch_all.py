"""Fetch public store screenshots for private reference study. Python 3, no dependencies."""
import json, urllib.request, pathlib, concurrent.futures
root=pathlib.Path(__file__).resolve().parent
apps={'vampy':4287040,'cult_of_the_lamb':1313140,'nobody_saves_the_world':1432050}
def get(url):
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Mozilla/5.0'}),timeout=25) as r: return r.read()
def save(folder,name,url):
    try:
        data=get(url)
        if not (data.startswith(b'\xff\xd8') or data.startswith(b'\x89PNG') or (data.startswith(b'RIFF') and data[8:12]==b'WEBP')): raise ValueError('Not an image')
        ext='.jpg' if data.startswith(b'\xff\xd8') else '.png' if data.startswith(b'\x89PNG') else '.webp'
        p=root/folder/(name+ext); p.parent.mkdir(exist_ok=True); p.write_bytes(data); print('Saved',p.name); return True
    except Exception as e: print('FAILED',folder,name,e); return False
jobs=[]
for folder,appid in apps.items():
    try:
        d=json.loads(get(f'https://store.steampowered.com/api/appdetails?appids={appid}'))[str(appid)]['data']
        for i,s in enumerate(d.get('screenshots',[]),1): jobs.append((folder,f'official_{i:02}',s['path_full']))
    except Exception as e: print('Store lookup failed:',folder,e)
for x in json.loads((root/'image_sources.json').read_text()): jobs.append((x['folder'],x['name'],x['url']))
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool: results=list(pool.map(lambda j:save(*j),jobs))
(root/'download_report.json').write_text(json.dumps([{'folder':j[0],'name':j[1],'url':j[2],'downloaded':r} for j,r in zip(jobs,results)],indent=2))
print(f'{sum(results)}/{len(results)} images downloaded. Inspect actual images before use.')
