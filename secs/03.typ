
#import "../components.typ": *

= Results

I'll state my remarks here.

#pagebreak()

#figure(
  stack(
    dir: ttb,
    image("../imgs/co-expr/xenium-lung-cell.png"),
    image("../imgs/type-pred/xenium-lung-dotplot.png"),
    image("../imgs/de-macrophage/xenium-lung.png"),
  ),
  caption: "10x Xenium Human Lung Cancer",
)

#figure(
  stack(
    dir: ttb,
    image("../imgs/co-expr/xenium-breast-cell.png"),
    image("../imgs/type-pred/xenium-breast-dotplot.png"),
    image("../imgs/de-macrophage/xenium-breast.png"),
  ),
  caption: "10x Xenium Human Breast Cancer",
)

#figure(
  stack(
    dir: ttb,
    image("../imgs/co-expr/merscope-lung-cell.png"),
    image("../imgs/type-pred/merscope-lung-dotplot.png"),
    image("../imgs/de-macrophage/merscope-lung.png"),
  ),
  caption: "MERSCOPE VizGen FFPE Lung 1",
)

#figure(
  stack(
    dir: ttb,
    image("../imgs/co-expr/cosmx-lung-cell.png"),
    image("../imgs/type-pred/cosmx-lung-dotplot.png"),
    image("../imgs/de-macrophage/cosmx-lung.png"),
  ),
  caption: "CosMx Lung 9 Rep 1",
)

#pagebreak()

