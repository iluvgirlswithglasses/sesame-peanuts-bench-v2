
#import "../components.typ": *

= Appendix

== Redesigning the blog's tests <sec-old-tests>

#link("https://bioturing.com/blog/sesame-peanuts-a-transcript-to-cell-assignment-method-for-overlapping-cells/", "The blog") proposed four tests, but each has a limitation: it either does not scale to multiple datasets or unfairly favours sesame-peanuts. The blog's order is also backwards: cell-type prediction is downstream of gene expression, so it should come after. @tab-old-tests lists the four tests in the blog's order, each with its replacement.

#set par(justify: false)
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
#set par(justify: true)

Gene stripping no longer needs its own test, because the gene expression test now also scores whether a cell keeps its own transcripts (@sec-coexpr).

== The Talk2Data atlas <app-atlas>

The reference is Talk2Data's single-cell atlas (v6): 298,675,113 cells summed into 30,307,134 metacells across 42,438 genes.

*Cohort filter.* The MERSCOPE, CosMx, and Xenium Lung datasets use the lung cohort, while Xenium Breast uses the breast cohort.

*Profiles.* For each gene and each cell type, over the cohort's cells:
- *detection*: the share of the cells that have the gene.
- *mean*: each metacell is CP10k-normalised, then their values are averaged on a linear scale, weighted by each metacell's number of cells.

*Broad types.* Each is a set of Cell Ontology terms with their descendants (@tab-atlas-types). Tumour and normal epithelial cells form one type, because studies do not separate them consistently.

#set par(justify: false)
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
#set par(justify: true)

*Fine types.* 23 finer types are used only to drop exclusive pairs that some real cell type co-expresses (@sec-coexpr).
- 8 lie outside the broad types: plasmacytoid dendritic cell, dendritic cell, neutrophil, innate lymphoid cell, myofibroblast, perivascular cell, adipocyte, basal cell.
- 15 are part of a broad type: NK cell, CD8 T cell, T follicular helper cell, regulatory T cell, germinal centre B cell, plasmablast, monocyte, lymphatic endothelial cell, pericyte, smooth muscle cell, alveolar type 1 cell, alveolar type 2 cell, ciliated cell, myoepithelial cell, neoplastic cell.

