"""Üç kat aşağıda kırılan şişe: sesler/efekt/cam_kir.wav. Kullanım (proje klasöründe): python araclar/cop_ses.py"""
import numpy as np, wave
SR = 44100; r = np.random.default_rng(35); t = np.arange(int(SR*1.5))/SR; y = np.zeros_like(t)
g = r.normal(0, 1, t.size); y += np.diff(g, prepend=0)*np.exp(-t*38)*.8 # ilk çatlama
for i in range(46): # saçılan kırıklar: her biri kısa, tiz bir çınlama
    b = .012+.75*r.random()**2.4; f = r.uniform(2300, 9200); k = t-b; m = k > 0
    y[m] += np.sin(2*np.pi*f*k[m]+r.random()*6)*np.exp(-k[m]*r.uniform(18, 60))*r.uniform(.08, .34)*np.exp(-b*2.2)
y[t.size-2000:] *= np.linspace(1, 0, 2000); y = np.tanh(y*1.3); y /= np.abs(y).max()/.8
with wave.open('sesler/efekt/cam_kir.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y*32767).astype('<i2').tobytes())
