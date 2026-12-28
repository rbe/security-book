"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 250, "Fünf Abschnitte mit einem Dienstleister", "Aussuchen, vereinbaren, hereinlassen, beaufsichtigen und verabschieden folgen aufeinander. Unter jedem Abschnitt steht, was am Ende vorliegen muss.")
steps = [("Aussuchen", "(select)", "zehn Fragen", "beantwortet"), ("Vereinbaren", "(contract)", "Antworten", "im Vertrag"),
         ("Hereinlassen", "(onboarding)", "eigenes Konto,", "zweiter Faktor"), ("Beaufsichtigen", "(monitoring)", "Anlass, Name,", "Datum notiert"),
         ("Verabschieden", "(offboarding)", "alles gesperrt", "am letzten Tag")]
for i, (name, english, first, second) in enumerate(steps):
    x = 15 + i * 178
    pic.box(x, 30, 158, 70, [name, english], "red" if i == 4 else "blue")
    pic.box(x, 135, 158, 80, [first, second], "yellow", bold=0)
    pic.line((x + 79, 100), (x + 79, 132))
    if i < 4:
        pic.line((x + 158, 65), (x + 176, 65))
pic.save("fuenf-abschnitte.svg")
