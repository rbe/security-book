"""Draws the diagram of the draft chapter 6. Run with: PYTHONPATH=tools python3 drafts/06-passwort-an-der-pinnwand/scripts/diagrams.py"""
from svg import Drawing

pic = Drawing(760, 400, "Heimnetz und Gastnetz", "Ein Router spannt zwei WLANs auf. Aus dem Heimnetz geht es ins Internet und zu Drucker und Fotos. Aus dem Gastnetz geht es nur ins Internet.")
pic.box(20, 60, 180, 90, ["Dein Telefon", "im Heimnetz", "(home network)"], "blue")
pic.box(20, 260, 180, 90, ["Telefon vom Besuch", "im Gastnetz", "(guest network)"], "yellow", size=14)
pic.box(310, 60, 130, 290, ["Router", "zwei WLANs"], "gray")
pic.box(560, 60, 180, 90, ["Deine Geräte", "Drucker, Fotos,", "Rechner"], "green")
pic.box(560, 260, 180, 90, ["Internet"], "white")
pic.line((200, 105), (306, 105), dashed=True)
pic.line((200, 305), (306, 305), dashed=True)
pic.line((440, 90), (556, 90), color="green")
pic.line((440, 125), (485, 125), (485, 285), (556, 285), color="green")
pic.line((440, 320), (556, 320), color="green")
pic.line((440, 235), (600, 235), (600, 156), color="red", dashed=True)
pic.cross(600, 200)
pic.save("zwei-netze.svg")
