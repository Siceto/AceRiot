"""Offline .love / Windows build. Assumes a LÖVE 11.5 x64 distribution."""
from zipfile import ZipFile,ZIP_DEFLATED
from pathlib import Path
import shutil
import sys
base=Path(__file__).resolve().parent
game=base/'game'
version='AceRiot-v2.0.0'
dlls=['love.dll','lua51.dll','mpg123.dll','msvcp120.dll','msvcr120.dll','OpenAL32.dll','SDL2.dll']
def pack(path,folder,top=''):
    with ZipFile(path,'w',compression=ZIP_DEFLATED,compresslevel=7) as z:
        for f in sorted(folder.rglob('*')):
            if f.is_file():
                z.write(f,top+f.relative_to(folder).as_posix())
    with ZipFile(path) as z:
        assert z.testzip() is None
def build(out,runtime=None,pe=None,docs=None):
    out.mkdir(exist_ok=True)
    love=out/(version+'.love')
    pack(love,game)
    assert 'main.lua' in ZipFile(love).namelist()
    if not runtime:return
    d=out/'AceRiot-2.0'
    d.mkdir(exist_ok=True)
    if pe is None:pe=(runtime/'love.exe').read_bytes()
    assert pe.startswith(b'MZ')
    exe=d/'AceRiot.exe'
    exe.write_bytes(pe+love.read_bytes())
    with ZipFile(exe) as z,ZipFile(love) as src:
        assert z.testzip() is None and z.namelist()==src.namelist()
        for n in z.namelist():assert z.read(n)==(game/n).read_bytes()
    for n in dlls:shutil.copyfile(runtime/n,d/n)
    licenses=d/'licenses'
    licenses.mkdir(exist_ok=True)
    shutil.copyfile(runtime/'license.txt',licenses/'LOVE.txt')
    for name in ['fonts','foley']:
        for f in (game/name).rglob('*.txt'):
            t=licenses/f.relative_to(game)
            t.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(f,t)
    guide=(docs or base/'docs')/'PLAY.txt'
    (d/'游戏说明.txt').write_text(guide.read_text('utf-8-sig'),encoding='utf-8-sig')
    pack(out/(version+'-Win64.zip'),d,'AceRiot-2.0/')
if __name__=='__main__':
    build(base/'dist',Path(sys.argv[1]).resolve() if len(sys.argv)>1 else None)
