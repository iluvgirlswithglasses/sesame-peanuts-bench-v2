
[The blog of sesame-peanuts](https://bioturing.com/blog/sesame-peanuts-a-transcript-to-cell-assignment-method-for-overlapping-cells/) already did a good job at explaining the method and how to judge its output, using one example dataset. This document extends that benchmark in two ways:
- More data: four datasets from three technologies.
- Better metrics: the blog's main tests were either visual, which is hard to scale, or relied on cell types predicted from the very matrix being judged, which biases them towards sesame-peanuts. Here we leverage an independent, established reference -- the Talk2Data single-cell atlas -- to address those limitations at once.

With this, we hope not just to benchmark sesame-peanuts, but also to contribute a systematic way to benchmark anything that produces a CELLxGENE expression matrix in general, including cell segmentation methods.

The compiled PDF version is in [release tag](https://github.com/iluvgirlswithglasses/sesame-peanuts-bench-v2/releases/download/v1/main.pdf)

