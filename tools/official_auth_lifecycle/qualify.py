from hashlib import file_digest
import json
from pathlib import Path
import subprocess

R=Path(__file__).resolve().parent
from argparse import ArgumentParser
APP=R.parent.parent
parser=ArgumentParser(description='Compile the real official adapter against the existing local_auth_android runtime')
parser.add_argument('mode',choices=('baseline','corrected'))
for name in ('jdk','plugin-jar','embedding-jar','android-jar','kotlin-stdlib','output'):
    parser.add_argument('--'+name,type=Path,required=True)
options=parser.parse_args()
JAVA=options.jdk/'bin'
PLUGIN,EMBEDDING,ANDROID,KOTLIN=options.plugin_jar,options.embedding_jar,options.android_jar,options.kotlin_stdlib
DEST=options.output.resolve()
VERSIONED='android/app/src/officialLocalCandidate/java/io/flutter/plugins/localauth/OfficialLifecycleLocalAuthPlugin.java'
STUBS={
    'android/content/Context.java':'package android.content; public class Context { public Object getSystemService(String key) { return null; } }',
    'android/app/Activity.java':'package android.app; public class Activity extends android.content.Context { public boolean isFinishing() { return false; } public android.content.Context getBaseContext() { return this; } }',
    'androidx/fragment/app/FragmentActivity.java':'package androidx.fragment.app; public class FragmentActivity extends android.app.Activity {}',
    'androidx/lifecycle/Lifecycle.java':'package androidx.lifecycle; public abstract class Lifecycle {}',
    'androidx/lifecycle/DefaultLifecycleObserver.java':'package androidx.lifecycle; public interface DefaultLifecycleObserver {}',
    'androidx/biometric/BiometricManager.java':'package androidx.biometric; public class BiometricManager { public static BiometricManager from(android.content.Context context) { return new BiometricManager(); } public int canAuthenticate(int requested) { return 0; } }',
    'androidx/biometric/BiometricPrompt.java':'package androidx.biometric; public class BiometricPrompt { public abstract static class AuthenticationCallback {} }',
}


def sha(path):
    with path.open('rb') as stream:
        return file_digest(stream,'sha256').hexdigest()


def run(args, file):
    result=subprocess.run(args,capture_output=True,encoding='utf-8',errors='replace')
    file.write_text(result.stdout+result.stderr,encoding='utf-8')
    print(result.stdout+result.stderr,end='')
    if result.returncode:
        raise SystemExit(result.returncode)


mode=options.mode
work=DEST/mode
classes=work/'classes'
classes.mkdir(parents=True,exist_ok=True)
stubs=[]
for name,source in STUBS.items():
    path=work/'stubs'/name
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(source+'\n',encoding='utf-8')
    stubs.append(path)
cp=';'.join(map(str, (classes, PLUGIN, EMBEDDING, KOTLIN,ANDROID)))
proof={'pluginBinarySha256':sha(PLUGIN),'flutterEmbeddingSha256':sha(EMBEDDING),
       'platform': 'JVM · classes reais compiladas do local_auth_android 2.0.9 · Android e dispatch do prompt substituídos'}
if mode=='corrected':
    production=APP/VERSIONED
    proof['productionAdapterSha256']=sha(production)
    stubs += [production,R/'CorrectedAuthLifecycle.java']
run([JAVA/'javac.exe','-encoding','UTF-8','-cp',cp,'-d',classes,*stubs,R/'OriginalAuthLifecycle.java'],
    DEST/f'auth-{mode}-compile.log')
case='OriginalAuthLifecycle' if mode=='baseline' else 'CorrectedAuthLifecycle'
run([JAVA/'java.exe','-cp',cp,'io.flutter.plugins.localauth.'+case],DEST/f'auth-{mode}.log')
(DEST/f'auth-{mode}-provenance.json').write_text(json.dumps(proof,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
(DEST/f'auth-{mode}.exit').write_text('0\n',encoding='utf-8')
