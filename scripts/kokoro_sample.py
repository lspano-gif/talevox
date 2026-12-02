# Render a sample scene and a lineup of all English Kokoro voices.
# Usage: python kokoro_sample.py <dir with kokoro-v1.0.onnx + voices-v1.0.bin; writes <dir>/out/>
# Model files: https://github.com/thewh1teagle/kokoro-onnx/releases (model-files-v1.0)
# pip install kokoro-onnx soundfile
import sys, numpy as np, soundfile as sf
from kokoro_onnx import Kokoro
d = sys.argv[1]
k = Kokoro(f'{d}/kokoro-v1.0.onnx', f'{d}/voices-v1.0.bin')
SR = 24000
def say(text, voice, speed=1.0):
    a, sr = k.create(text, voice=voice, speed=speed, lang='en-gb' if voice.startswith('b') else 'en-us')
    return a
def gap(s): return np.zeros(int(SR*s), dtype=np.float32)

# 1) Scene: narrator (Watson, first person) + Holmes
NARR, HOLMES = 'bm_george', 'bm_fable'
scene = [
 (NARR, "To Sherlock Holmes she is always the woman. I have seldom heard him mention her under any other name.", 0.7),
 (HOLMES, "You see, but you do not observe. The distinction is clear. For example, you have frequently seen the steps which lead up from the hall to this room.", 0.45),
 (NARR, "Frequently.", 0.35),
 (HOLMES, "How often?", 0.35),
 (NARR, "Well, some hundreds of times.", 0.35),
 (HOLMES, "Then how many are there?", 0.35),
 (NARR, "How many? I don't know.", 0.35),
 (HOLMES, "Quite so! You have not observed. And yet you have seen. That is just my point.", 0.6),
]
out = []
for v, t, g in scene:
    out += [say(t, v, 1.0 if v == NARR else 1.05), gap(g)]
sf.write(f'{d}/out/scene.wav', np.concatenate(out), SR)

# 2) Voice line-up: every English voice
names = [x for x in k.get_voices() if x[:2] in ('af','am','bf','bm')]
acc = {'af':'American, female','am':'American, male','bf':'British, female','bm':'British, male'}
out = []
for n in names:
    label = n.split('_')[1].capitalize()
    out += [say(f"{label}. {acc[n[:2]]}. It was the best of times, it was the worst of times.", n), gap(0.6)]
sf.write(f'{d}/out/lineup.wav', np.concatenate(out), SR)
print('ok', len(names))
