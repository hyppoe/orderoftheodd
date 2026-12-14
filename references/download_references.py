# Run with Python 3 on an internet-connected computer.
import json, urllib.request, pathlib
root=pathlib.Path(__file__).resolve().parent
for item in json.loads((root/'image_sources.json').read_text()):
    dest=root/item['folder']/(item['name']+'.jpg')
    try:
        req=urllib.request.Request(item['url'],headers={'User-Agent':'Mozilla/5.0'})
        with urllib.request.urlopen(req,timeout=30) as response:
            data=response.read()
            if not data.startswith(b'\xff\xd8'): raise ValueError('Not a JPEG')
        dest.write_bytes(data)
        print('Saved',dest)
    except Exception as e: print('Failed',dest,e)
