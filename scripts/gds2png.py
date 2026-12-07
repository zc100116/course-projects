# KLayout batch script: render a GDS to PNG.
#   klayout -zz -r scripts/gds2png.py -rd gds=X.gds -rd lyp=X.lyp -rd out=X.png [-rd width=2400]
import klayout.db as db
import klayout.lay as lay

gds = globals().get("gds")
out = globals().get("out")
lyp = globals().get("lyp", "")
width = int(globals().get("width", "2400"))

view = lay.LayoutView()
view.set_config("background-color", "#ffffff")
view.set_config("grid-visible", "false")
view.load_layout(gds, True)
if lyp:
    view.load_layer_props(lyp)
view.max_hier()
view.zoom_fit()
box = view.box()
height = int(width * box.height() / box.width()) if box.width() > 0 else width
view.save_image_with_options(out, width, height, 0, 0, 0, db.DBox(), False)
print(f"[gds2png] {out} ({width}x{height})")
