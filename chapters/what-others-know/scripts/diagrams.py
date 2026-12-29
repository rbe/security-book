"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 300, "Three sources, one picture of you", "What you share yourself, what others share about you and what you leave behind along the way together give a picture of you. Advertisers, companies, fraudsters and acquaintances use it.")
sources = [(["You yourself", "Photos, posts, AI chat"], "blue"), (["Others", "Family, club, friends"], "yellow"),
           (["Along the way", "Cookies, ad ID, location"], "gray")]
for i, (lines, color) in enumerate(sources):
    y = 15 + i * 95
    pic.box(10, y, 240, 76, lines, color)
    pic.line((250, y + 38), (316, 118 + i * 32))
pic.box(320, 95, 150, 110, ["A picture", "of you"], "red")
pic.line((470, 150), (536, 150))
pic.box(540, 75, 210, 150, ["Who uses it", "Ads, companies,", "fraudsters,", "Ms. Brandt"], "white")
pic.save("three-sources.svg")
