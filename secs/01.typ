
#import "../components.typ": *

= Introduction

The #link("https://bioturing.com/blog/sesame-peanuts-a-transcript-to-cell-assignment-method-for-overlapping-cells/", "blog of sesame-peanuts") already did a good job at describing what sesame-peanuts does and what to look at to judge its result, but there's only one example dataset. This document provides a supplementary benchmark for that blog, showing the result on 4 datasets across 3 different technologies, as well as refining the benchmark metrics so that it scales across multiple datasets while fixing the limitations of the old benchmarks.

In this document, we cover 4 datasets:
+ 10x Xenium FFPE Human Lung Cancer Dataset -- which is the one covered in the blog, also included here for comparison. Note that there has been one major update to sesame-peanuts between the blog release and this document, so expect mildly different numbers.
+ 10x Xenium FFPE Human Breast Cancer Dataset.
+ VizGen MERSCOPE Lung 1
+ CosMx Lung 9 Rep 1

Each dataset comes with a $(x, y, "gene")$ transcripts list and a vendored full-cell segmentation. We compare the CELL#sym.times;GENE expression matrices created by:
- the normal pipeline
- sesame-peanuts

#pagebreak()

