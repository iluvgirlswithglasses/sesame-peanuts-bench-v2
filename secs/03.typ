
#import "../components.typ": *

= Results

Each dataset has one figure shown after this section. Each figure has three panels, from top to bottom:
+ *Gene expression* (@sec-coexpr).
  - Left: each gene pair's rate in the original matrix (x-axis) against its rate in the sesame-peanuts matrix (y-axis), at equal depth. Exclusive pairs should fall below the diagonal, and same-type pairs above it.
  - Right: the change of each pair, as $log_2$(sesame-peanuts / original). The black bar is median change.
+ *Cell-type prediction* (@sec-celltype). The dot plots of the original matrix (top) and the sesame-peanuts matrix (bottom).
  - Rows: the predicted types, with their cell counts.
  - Columns: the most specific genes of each type from the Talk2Data atlas.
  - Dot size and colour: coverage, and mean expression scaled per gene.
  A reliable prediction lights up its own box on the diagonal and little elsewhere.
+ *Differential expression* (@sec-de). Volcano plots of near against far macrophages: original on the left, sesame-peanuts on the right. Positives are only available for Xenium Lung because the atlas cannot provide up-regulation markers.

Remarks:
- For *gene expression*, sesame-peanuts does well except on CosMx @cosmx_nsclc2022 @he2022. We have not test whether the performance on CosMx would improve if we used a better segmentation (the vendored segmentation is heavily under-segmented, thus it may hurt sesame-peanuts' cell simulation process.)
- For *cell type prediction*, sesame-peanuts shows both gains and trade-offs.
  - Gains: cleaner markers, and it finds new types that are undetected by the original matrix. Those types are alveolar type 1 on any datasets with alveolar type 2, and club/secretory cells on MERSCOPE.
  - Trade-offs: some types are lost or mislabelled with sesame-peanuts, mostly on MERSCOPE.
  - We cannot yet tell how much of these trade-offs comes from the matrix, and how much from the prediction pipeline. Still, the dot plots show that on MERSCOPE, the sesame-peanuts matrix gives a less reliable prediction than the original under SpatialX's standard pipeline, and we acknowledge this as a limitation of the current version.
- For *differential expression*, sesame-peanuts consistently does well. However, manual review is needed because we---with the data curation method stated in #ref(<sec-de>)---lack groundtruth for positive genes and misses a lot of negatives.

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

