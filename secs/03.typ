
#import "../components.typ": *

= Results

Results are shown in the next four figures. Each figures have 3 panels:
+ Co-expression:
  - Scatter-plot
  - Violin \#1
  - Violin \#2
+ Cell-type predition dot plot:
  - Columns: Top 3 marker genes for the type by Talk2Data atlas
  - Dot size & color: coverage and mean expression
+ DE:
  - Left: without denoise
  - Right: with denoise

Remarks:

*Gene expression.* Mambo mambo omatsuri mambo.

*Cell-type prediction.* Here sesame-peanuts shows its trade-off, especially in MERSCOPE Lung 1. (Maybe it's partly the clustering?). We acknowledge this problem...

*Downstream analysis: DE.* Mambo mambo.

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
  caption: "Vizgen MERSCOPE Human Lung Cancer, Patient 1",
)

#figure(
  stack(
    dir: ttb,
    image("../imgs/co-expr/cosmx-lung-cell.png"),
    image("../imgs/type-pred/cosmx-lung-dotplot.png"),
    image("../imgs/de-macrophage/cosmx-lung.png"),
  ),
  caption: "NanoString CosMx NSCLC, Lung9_Rep1",
)

#pagebreak()

