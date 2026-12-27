"""İç ses satırlarını seslendirme listesine döker: dosya adı, metin. Olayların sonunu da içerir.
Kullanım: python araclar/dublaj_metni.py cikti.csv
Kayıtlar sesler/icses/<dosya>.ogg (ya da mp3, wav) olarak konur; oyun kendisi bulur."""
import csv, json, os, sys
KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
n = 0
with open(sys.argv[1], "w", encoding="utf-8-sig", newline="") as f:
    y = csv.writer(f, delimiter=";")
    y.writerow(["dosya", "kaynak", "metin", "kayit"])
    for ad in ("bolum1", "daire", "bolme", "komsu"):
        with open(f"{KOK}/veri/{ad}.json", encoding="utf-8") as g:
            v = json.load(g)
        for i, d in v.get("dugumler", v).items():
            if i == "d_cevap": # metni gelen mektuba göre değişir, kaydı olamaz
                continue
            for no, s in enumerate(d.get("satir", []) if isinstance(d, dict) else []):
                if s[0] == "ic":
                    dosya = f"{i}_{no}"
                    var = any(os.path.exists(f"{KOK}/sesler/icses/{dosya}.{u}") for u in ("ogg", "mp3", "wav"))
                    y.writerow([dosya, ad, s[1].replace("{ad}", "Deniz"), "var" if var else ""])
                    n += 1
print(n, "satır")
