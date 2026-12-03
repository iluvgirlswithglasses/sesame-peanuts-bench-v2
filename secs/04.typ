
#import "../components.typ": *

= Appendix

== Redesigning the blog's tests <sec-old-tests>

#link("https://bioturing.com/blog/sesame-peanuts-a-transcript-to-cell-assignment-method-for-overlapping-cells/", "The blog") proposed four tests, but each has a limitation: it either does not scale to multiple datasets or unfairly favours sesame-peanuts. The blog's order is also backwards: cell-type prediction is downstream of gene expression, so it should come after. @tab-old-tests lists the four tests in the blog's order, each with its replacement.

#figure(
  table(
    columns: (0.9fr, 1.6fr, 2.2fr, 1.3fr),
    align: left+horizon,
    table.header([*Test*], [*Goal*], [*Limitations*], [*Replaced by*]),

    [\1. Cell-type prediction],
    [Marker genes should be expressed only in their own cell type: cleaner signal gives cleaner predictions.],
    [Checked by eye on t-SNE/UMAP, or by zooming into single cells. This does not scale and is subjective.],
    [Systematically check predicted types with Talk2Data atlas's markers (@sec-celltype).],

    [\2. Gene expression],
    [Cells should be pure: tumour markers (MALL, EPCAM, CAPN8, ...) should be almost absent from macrophages.],
    [Purity is measured within predicted cell types, but the prediction comes from the same expression. This leads to confirmation bias because a matrix that sharpens its own clusters looks purer by construction.],
    [Co-expression of gene pairs that no real cell has. No cell types needed (@sec-coexpr).],

    [\3. False discoveries],
    [A cleaner matrix should give fewer spurious differential expression calls downstream.],
    [The rule, taken from Proseg @proseg2025, calls a macrophage gene "spurious" whenever tumour cells express more of it. But macrophages near a tumour can truly up-regulate such genes, so removing them is rewarded even when they were real.],
    [Find spurious genes with Talk2Data atlas (@sec-de).],

    [\4. Gene stripping],
    [The cost of tests 2 and 3: does removing leaked transcripts also remove genuine ones?],
    [The test is simulated, which may not reflect real tissue.],
    [Co-expression of marker pairs of the same type (@sec-coexpr).],
  ),
  caption: [The blog's four tests and their replacements.]
) <tab-old-tests>

Gene stripping no longer needs its own test, because the gene expression test now also scores whether a cell keeps its own transcripts (@sec-coexpr).

== The Talk2Data atlas <app-atlas>

The reference is Talk2Data's single-cell atlas (v6): 298,675,113 cells summed into 30,307,134 metacells across 42,438 genes.

*Cohort filter.* The MERSCOPE, CosMx, and Xenium Lung datasets use the lung cohort, while Xenium Breast uses the breast cohort.

*Profiles.* For each gene and each cell type, over the cohort's cells:
- *detection*: the share of the cells that have the gene.
- *mean*: each metacell is CP10k-normalised, then their values are averaged on a linear scale, weighted by each metacell's number of cells.

*Broad types.* Each is a set of Cell Ontology terms with their descendants (@tab-atlas-types). Tumour and normal epithelial cells form one type, because studies do not separate them consistently.

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: (left, left, right, right),
    table.header([*Broad type*], [*Cell Ontology terms*], [*Lung*], [*Breast*]),
    [Epithelial], [epithelial cell, neoplastic cell], [494,159], [883,649],
    [Fibroblast], [fibroblast], [120,336], [301,876],
    [Endothelial], [endothelial cell], [69,794], [136,659],
    [Smooth muscle/pericyte], [smooth muscle cell, pericyte], [8,525], [29,137],
    [T/NK], [T cell, natural killer cell], [2,680,759], [826,693],
    [B], [B cell], [553,668], [95,993],
    [Plasma], [plasma cell], [118,239], [69,109],
    [Macrophage/monocyte], [macrophage, monocyte], [489,695], [229,325],
    [Mast], [mast cell], [75,106], [8,018],
    table.hline(),
    [*Total*], [], [*4,610,281*], [*2,580,459*],
  ),
  caption: [The broad types and their cells in the lung and breast cancer cohorts.],
) <tab-atlas-types>

*Fine types.* 23 finer types are used only to drop exclusive pairs that some real cell type co-expresses (@sec-coexpr).
- 8 lie outside the broad types: plasmacytoid dendritic cell, dendritic cell, neutrophil, innate lymphoid cell, myofibroblast, perivascular cell, adipocyte, basal cell.
- 15 are part of a broad type: NK cell, CD8 T cell, T follicular helper cell, regulatory T cell, germinal centre B cell, plasmablast, monocyte, lymphatic endothelial cell, pericyte, smooth muscle cell, alveolar type 1 cell, alveolar type 2 cell, ciliated cell, myoepithelial cell, neoplastic cell.

== Co-expression pairs <app-coexpr>

*Markers.* A gene marks a broad type when its coverage is $>=25%$ there and is $<=10%$ in all other types. Of these genes, the 5 with the largest gap (the coverage in the type, minus the highest coverage in another type) are kept, so as to prevent a single type making most of the pairs.

*Exclusive pairs.* Every two markers of different broad types make a pair. A pair is dropped if any fine type expresses both of its genes, i.e. each gene's coverage in the fine type is $>10%$ and is $>=1 slash 3$ of its coverage in the broad type it marks. The $1 slash 3$ ratio stops ambient RNA and doublets from dropping good pairs.

*Same-type pairs.* Every two markers of the same broad type, with no further filter.

== UMAPs <app-umap>

A UMAP is a visual way to check how discriminative cell types are and how much transcripts leak between cells. We ran the original and the sesame-peanuts matrices of the 10x Xenium Human Lung Cancer dataset through BioTuring's SpatialX, using its standard pipeline (scVI, then UMAP). Each matrix was annotated on its own, as in @sec-celltype, and each UMAP is coloured by its own matrix's cell types (@fig-umap).

#figure(
  grid(
    columns: (1fr, 3.0fr),
    align: horizon,
    stack(
      spacing: 4pt,
      image("../imgs/umap/umap-label.png", width: 132%),
      txt_smol[(a) Cell types],
    ),
    grid(
      columns: (1fr, 1.1fr),
      align: horizon,
      gutter: 4pt,
      image("../imgs/umap/umap-original-1.png", width: 120%),
      image("../imgs/umap/umap-sesame-1.png", width: 125%),
      txt_smol[(b) original],
      txt_smol[(c) sesame-peanuts],
      image("../imgs/umap/umap-original-2.png", width: 120%),
      image("../imgs/umap/umap-sesame-2.png", width: 125%),
      txt_smol[(d) original, marker co-expression],
      txt_smol[(e) sesame-peanuts, marker co-expression],
    ),
  ),
  caption: [UMAPs of the original and sesame-peanuts matrices, coloured by cell type (a--c) and by co-expression of three T-cell markers CD3D, CD3E, TRAC (d--e). With sesame-peanuts, T-cell markers are more concentrated in the T-cell clusters.],
) <fig-umap>

