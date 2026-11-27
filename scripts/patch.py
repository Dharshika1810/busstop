import re, glob
p='android/app/src/main/AndroidManifest.xml'
s=open(p).read()
perms='\n'.join(l for l in open('android_snippets/AndroidManifest_permissions.xml').read().splitlines() if l.startswith('<uses-permission'))
s=s.replace('<application',perms+'\n<application',1)
svc='<service android:name="com.baseflow.geolocator.GeolocatorLocationService" android:foregroundServiceType="location" android:exported="false"/>'
s=s.replace('</application>',svc+'\n</application>')
open(p,'w').write(s)
for g in glob.glob('android/app/build.gradle*'):
    t=open(g).read()
    t=re.sub(r'minSdk(Version)?\s*=?\s*flutter\.minSdkVersion','minSdk = 23' if g.endswith('.kts') else 'minSdkVersion 23',t)
    open(g,'w').write(t)
