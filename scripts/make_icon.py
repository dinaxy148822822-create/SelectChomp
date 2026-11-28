from pathlib import Path
import math,struct,zlib
size=128;rows=[]
for y in range(size):
 row=bytearray()
 for x in range(size):
  dx=x-59;dy=y-63;r=math.hypot(dx,dy);angle=abs(math.atan2(dy,dx))
  c=(10,17,37,255)
  if r<41 and angle>.55:c=(255,211,48,255)
  if (x-62)**2+(y-41)**2<16:c=(10,17,37,255)
  if (x-110)**2+(y-63)**2<24:c=(255,237,190,255)
  if x in (5,6,121,122) and 12<y<116 or y in (5,6,121,122) and 12<x<116:c=(57,107,248,255)
  row.extend(c)
 rows.append(b'\0'+row)
def chunk(t,data):return struct.pack('>I',len(data))+t+data+struct.pack('>I',zlib.crc32(t+data)&0xffffffff)
png=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',size,size,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(rows),9))+chunk(b'IEND',b'')
p=Path(__file__).resolve().parents[1]/'layout/Library/Application Support/SelectChomp/icon.png';p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(png)
