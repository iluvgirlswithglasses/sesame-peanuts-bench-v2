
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

