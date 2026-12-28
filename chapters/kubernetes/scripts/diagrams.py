"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 430, "Vier Grenzen in einem Cluster", "Zwei Pods, webshop und buchhaltung, rufen den Pod pdf. Das Netz hält webshop auf, das Zertifikat nennt den Anrufer, die Stufe des Pods trennt ihn vom Knoten, und die Rollen schützen den API-Server.")
pic.box(20, 60, 840, 390, [], "gray"); pic.text(40, 88, "Knoten (node)", 16, bold=True, anchor="start")
pic.box(50, 120, 190, 70, ["webshop", "aus dem Internet"], "yellow"); pic.box(50, 250, 190, 70, ["buchhaltung"], "blue")
pic.box(620, 185, 200, 70, ["pdf", "erzeugt Rechnungen"], "green")
pic.line((240, 155), (400, 155), color="red", dashed=True); pic.cross(420, 155)
pic.line((240, 285), (720, 285), (720, 259), color="green")
pic.text(420, 125, "1 Netz: NetworkPolicy", bold=True); pic.text(470, 306, "2 Anrufer: Zertifikat (mTLS)", bold=True)
pic.box(50, 375, 330, 55, ["Dateien und Kernel des Knotens"], "white"); pic.box(490, 375, 330, 55, ["API-Server (API server), Port 6443"], "red")
pic.line((100, 320), (100, 345), color="red", dashed=True, arrow=False); pic.cross(100, 352); pic.text(120, 357, "3 Pod: Stufe restricted", bold=True, anchor="start")
pic.line((790, 255), (790, 340), color="red", dashed=True, arrow=False); pic.cross(790, 352); pic.text(772, 357, "4 Rechte: Rollen (RBAC)", bold=True, anchor="end")
pic.save("vier-grenzen.svg")
