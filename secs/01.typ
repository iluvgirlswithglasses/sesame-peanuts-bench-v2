
#import "../components.typ": *

= Introduction

== Motivation

Imagine a few sacks of seeds, some sesame and some peanuts. Someone empties these sacks onto the floor, one here, one there. Each sack spills into a heap, and at many places the heaps overlap and the seeds get mixed.

Spatial transcriptomics has a similar phenomenon where cells are the sacks and transcripts are the seeds. If we let them mix as-is and build the CELL#sym.times;GENE expression matrix by assigning each transcript to the cell whose polygon contains it, the matrix becomes noisy, because each cell picks up many transcripts from its neighbours. Sesame-peanuts is an unsupervised algorithm that resolves this mixing so that each cell keeps its own transcripts and takes fewer of its neighbours', thus denoising the matrix. #link("https://bioturing.com/blog/sesame-peanuts-a-transcript-to-cell-assignment-method-for-overlapping-cells/", "The blog that introduced it") explains the method and how to judge its output, using one example dataset. This document extends that benchmark in two ways:
+ *More data:* four datasets from three technologies.
+ *Better metrics:* the blog's main tests were either visual, which is hard to scale, or relied on cell types predicted from the very matrix being judged, which biases them towards sesame-peanuts. Here we leverage an independent reference -- the Talk2Data single-cell atlas -- to address those limitations at once (@sec-tests-design; details in @sec-old-tests).

With this, we hope not just to benchmark sesame-peanuts, but also to contribute a systematic way to benchmark anything that produces a CELL#sym.times;GENE expression matrix in general, including cell segmentation methods.

== Datasets

Each dataset comes with a list of $(x, y, "gene")$ transcripts and the vendor's full-cell segmentation (@tab-datasets).

#set par(justify: false)
#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, left, right, right, right),
    table.header([*Dataset*], [*Technology*], [*Genes*], [*Transcripts*], [*Cells*]),
    [Human Lung Cancer (FFPE) @xenium_lung2024], [10x Xenium], [377], [12.2M], [152,837],
    [Human Breast Cancer (FFPE) @xenium_breast2023 @janesick2023], [10x Xenium], [313], [42.6M], [163,806],
    [Human Lung Cancer (FFPE), Patient 1 @merscope_io2022], [Vizgen MERSCOPE], [500], [144.4M], [349,133],
    [NSCLC (FFPE), Lung9_Rep1 @cosmx_nsclc2022 @he2022], [NanoString CosMx], [960], [26.3M], [89,752],
  ),
  caption: [The datasets. Gene counts exclude control probes; cell counts include only cells passing a basic quality filter ($>=10$ transcripts and $>=10$ genes).],
) <tab-datasets>
#set par(justify: true)

The Xenium lung dataset is the one used in the blog, and is included here for comparison. Sesame-peanuts has had one major update since then, so its numbers differ slightly from the blog's.

== Comparison subjects

For each dataset, we compare two CELL#sym.times;GENE matrices built from the same transcripts and the same segmentation:
- *original* (the standard pipeline): each transcript is counted in the cell polygon that contains it.
- *sesame-peanuts*: transcripts are assigned to cells using our proposed method.

== Key findings

TODO.

#pagebreak()

