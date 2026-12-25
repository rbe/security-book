"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 430, "Wer kümmert sich worum?", "Beim eigenen Server ist das Büro für alle sieben Schichten zuständig. In der Cloud übernimmt der Anbieter Gebäude, Geräte, Betriebssystem und Programm. Einstellungen, Konten und Daten bleiben beim Büro.")
pic.text(345, 40, "eigener Server", 16, True); pic.text(695, 40, "Cloud-Dienst", 16, True)
layers = [("Daten und ihre Sicherung", 1), ("Konten und Rechte", 1), ("Einstellungen", 1),
          ("Programm und Updates", 0), ("Betriebssystem", 0), ("Geräte und Platten", 0), ("Gebäude und Strom", 0)]
for i, (layer, ours) in enumerate(layers):
    y = 60 + i * 45
    pic.box(200, y, 290, 38, layer, "yellow", bold=0)
    pic.box(550, y, 290, 38, layer, "yellow" if ours else "blue", bold=0)
pic.text(100, 125, "bleibt", 15, True); pic.text(100, 147, "immer bei dir", 15, True)
pic.text(100, 285, "gibst du ab", 15, True)
pic.line((30, 191), (870, 191), arrow=False, dashed=True)
pic.box(255, 388, 26, 22, "", "yellow"); pic.text(290, 405, "Büro", 14, anchor="start")
pic.box(395, 388, 26, 22, "", "blue"); pic.text(430, 405, "Anbieter (cloud provider)", 14, anchor="start")
pic.save("wer-macht-was.svg")
