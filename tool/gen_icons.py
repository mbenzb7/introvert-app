"""Generates Introverter launcher icon + splash assets (needs Pillow). Run: python tool/gen_icons.py"""
import os
from PIL import Image, ImageDraw
BG=(0x26,0x2B,0x3A,255); CREAM=(0xF1,0xED,0xE3,255); GOLD=(0xEB,0xD9,0xAC,255); BERRY=(0x9C,0x4F,0x63,255)
RES='android/app/src/main/res'
S=4
def mark(size, scale):
    """Transparent canvas with crescent+star. scale = fraction of canvas the crescent diameter takes."""
    n=size*S; im=Image.new('RGBA',(n,n),(0,0,0,0))
    d=ImageDraw.Draw(im); c=n/2; r=n*scale/2
    cx,cy=c-r*0.08,c+r*0.02
    d.ellipse([cx-r,cy-r,cx+r,cy+r],fill=CREAM)
    r2=r*0.82; ox,oy=cx+r*0.42,cy-r*0.20
    cut=Image.new('L',(n,n),0); ImageDraw.Draw(cut).ellipse([ox-r2,oy-r2,ox+r2,oy+r2],fill=255)
    a=im.split()[3]; from PIL import ImageChops
    a=ImageChops.subtract(a,cut); im.putalpha(a)
    d=ImageDraw.Draw(im); sr=r*0.13; sx,sy=cx+r*0.40,cy-r*0.02
    d.ellipse([sx-sr,sy-sr,sx+sr,sy+sr],fill=GOLD)
    return im.resize((size,size),Image.LANCZOS)
def save(im,path):
    os.makedirs(os.path.dirname(path),exist_ok=True); im.save(path)
# legacy icons
for k,px in dict(mdpi=48,hdpi=72,xhdpi=96,xxhdpi=144,xxxhdpi=192).items():
    base=Image.new('RGBA',(px,px),BG); base.alpha_composite(mark(px,0.62))
    m=Image.new('L',(px*S,px*S),0); ImageDraw.Draw(m).rounded_rectangle([0,0,px*S-1,px*S-1],radius=px*S*0.22,fill=255)
    base.putalpha(m.resize((px,px),Image.LANCZOS))
    save(base,f'{RES}/mipmap-{k}/ic_launcher.png')
# adaptive foreground (108dp canvas, crescent ~ 50dp)
for k,px in dict(mdpi=108,hdpi=162,xhdpi=216,xxhdpi=324,xxxhdpi=432).items():
    save(mark(px,0.46),f'{RES}/drawable-{k}/ic_launcher_foreground.png')
os.makedirs(f'{RES}/mipmap-anydpi-v26',exist_ok=True)
open(f'{RES}/mipmap-anydpi-v26/ic_launcher.xml','w').write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
''')
open(f'{RES}/values/ic_launcher_background.xml','w').write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#262B3A</color>
</resources>
''')
# splash logo (no icon background) for pre-12
for k,px in dict(mdpi=120,hdpi=180,xhdpi=240,xxhdpi=360,xxxhdpi=480).items():
    save(mark(px,0.80),f'{RES}/drawable-{k}/splash_logo.png')
open(f'{RES}/drawable/launch_background.xml','w').write('''<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/ic_launcher_background" />
    <item>
        <bitmap android:gravity="center" android:src="@drawable/splash_logo" />
    </item>
</layer-list>
''')
open(f'{RES}/drawable-v21/launch_background.xml','w').write(open(f'{RES}/drawable/launch_background.xml').read())
# Android 12+ splash
v31='''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.DeviceDefault.NoActionBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
        <item name="android:windowSplashScreenBackground">@color/ic_launcher_background</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/ic_launcher_foreground</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.DeviceDefault.NoActionBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
'''
for d in ('values-v31','values-night-v31'):
    os.makedirs(f'{RES}/{d}',exist_ok=True); open(f'{RES}/{d}/styles.xml','w').write(v31)
# preview
big=Image.new('RGBA',(512,512),BG); big.alpha_composite(mark(512,0.62)); big.save('tool/icon_preview.png')
print('ok')
