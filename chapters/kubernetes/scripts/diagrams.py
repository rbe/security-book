"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 430, "Four borders in a cluster", "Two pods, webshop and accounting, call the pod pdf. The network stops webshop, the certificate names the caller, the level of the pod separates it from the node, and the roles protect the API server.")
pic.box(20, 60, 840, 390, [], "gray"); pic.text(40, 88, "Node", 16, bold=True, anchor="start")
pic.box(50, 120, 190, 70, ["webshop", "from the internet"], "yellow"); pic.box(50, 250, 190, 70, ["accounting"], "blue")
pic.box(620, 185, 200, 70, ["pdf", "creates invoices"], "green")
pic.line((240, 155), (400, 155), color="red", dashed=True); pic.cross(420, 155)
pic.line((240, 285), (720, 285), (720, 259), color="green")
pic.text(420, 125, "1 Network: NetworkPolicy", bold=True); pic.text(470, 306, "2 Caller: certificate (mTLS)", bold=True)
pic.box(50, 375, 330, 55, ["Files and kernel of the node"], "white"); pic.box(490, 375, 330, 55, ["API server, port 6443"], "red")
pic.line((100, 320), (100, 345), color="red", dashed=True, arrow=False); pic.cross(100, 352); pic.text(120, 357, "3 Pod: level restricted", bold=True, anchor="start")
pic.line((790, 255), (790, 340), color="red", dashed=True, arrow=False); pic.cross(790, 352); pic.text(772, 357, "4 Rights: roles (RBAC)", bold=True, anchor="end")
pic.save("four-borders.svg")
