
#import "../components.typ": *

= Benchmark design

== Uhhh name this please <sec-old-tests>






#link("https://bioturing.com/blog/sesame-peanuts-a-transcript-to-cell-assignment-method-for-overlapping-cells/", "The blog") proposed four tests, but they all come with limitations that either does not scale to multiple datasets, or favours sesame-peanuts unfairly:

#figure(
  table(
    columns: (1fr, 2fr, 2fr),
    align: left+horizon,
    table.header([*Test*], [*Goal*], [*Limitations*]),

    [Cell-type prediction.],
    [Check whether specific marker genes are expressed strictly within their cell type (e.g. CD3D expresses only in T-cells). The rationale is that cleaner signal leads to cleaner prediction.],
    [The check is done visually, either by interacting with t-SNE/UMAP or by zooming in into individual cells. This does not scale.],

    [Gene expression.],
    [Check the purity of cell expression. For instance: tumour markers (MALL, EPCAM, CAPN8,...) should be nearly absent from macrophages.],
    [The method which the blog measures purity with relies on cell-type prediction, which is the result of gene expression itself and thus has high confirmation bias.],

    [False discoveries.],
    [An example reward for having a clean expression matrix in downstream analyses.],
    [The definition for flagging false discoveries---which was taken from ProSeg---is not biologically-grounded: it calls a macrophage up-regulation "spurious" whenever tumour cells make more of the gene, yet a macrophage near a tumour can genuinely up-regulate such a gene.],

    [Gene stripping.],
    [Measure the trade-off of tests \#2 and \#3: if the method is removing leaked transcripts from a cell, would it remove genuine transcripts by accident?],
    [The test is synthetic.],
  )
)

Thus, we propose adjustments to the metrics, that achieve the same goals while being more robust. The test now would have two layers:
+ Gene expression: measure the correctness of gene expression without relying on cell-type prediction, using Talk2Data's single cell data as reference groudtruth.
+ Downstream analyses, which are example rewards or trade-offs:
  - Cell-type prediction, check against Talk2Data markers.
  - False discoveries, also cross-check with Talk2Data references.

Interestingly, the \#4 test can now be skipped; because with the references from Talk2Data, gene expression tests can already cover its goal.

== Gene expression test

=== Get the genes

There are genes that usually co-express in a cell (e.g. CD3D, CD3E, CD3G) and there are genes that no real cell should co-express. The quality of a CELL#sym.times;GENE expression matrix, therefore, can be scored by checking this co-expression of individual cells. No need for cell-type prediction or anything.

The only thing needed is known pairs of co-expression. To find the pairs, we use Talk2Data MCP single-cell v6. It has an atlas holds about 299 million cells in 30.3 million metacells, over 42438 genes; and a detection share table, which show fraction of a cell-type's cells that have a specific gene. This atlas covers:
- Different cohorts. Here we use lung or breast cancer for the four datasets.
- 9 broad types: Epithelial (epithelial and neoplastic cells), Fibroblast, Endothelial, Smooth muscle/pericyte, T/NK, B, Plasma, Macrophage/monocyte, Mast.
- 23 fine types. Some lie outside the broad types (pDC, DC, neutrophil, ILC, myofibroblast, perivascular, adipocyte, basal). Others are parts of one (NK, CD8 T, Tfh, Treg, germinal centre B, plasmablast, monocyte, lymphatic endothelium, pericyte, smooth muscle, AT1, AT2, ciliated, myoepithelial, neoplastic).

TODO: send the selection process to appendix.

=== Get the markers

A gene marks a broad type when at least 25% of that type's cells have it and at most 10% of the cells of every other broad type do. Among those, the 5 with the largest gap (own detection minus the highest other) are kept, so no single type makes most of the pairs.

=== Get the exclusive pairs

Of the selected markers, get exclusive pairs by:
1. Pair up thsoe from different broad types.
2. Check any fine types. If any of them express both then discard the pair.
3. Survived pairs are kept $=>$ now no real cell in the atlas should express both.

Additionally, in order for a fine-type to be considered "expresses" a gene, it need:
+ >10% of its cells have the gene;
+ that share is at least one third of the gene's share in the broad type it marks.

Rule 2 stops contamination (either by doublet or ambient RNA) from dropping good pairs.

=== Get the same-type pairs

Every two markers that mark a same broad type make a same-type pair, with no further filtering.

If a method only lowers exclusive pairs because it loses markers, the same-type pairs fall too. A good method would decrease found exclusive pairs while simultaneously increase found same-type pairs, and thus the need for the synthetic test is now gone.

=== Compute

For each pair and each matrix, the rate is the number of cells with both genes divided by the number with either.

Also, if there's a stray transcript of a spurious gene get lost in a cell with 100+ transcripts, it will just be noise and won't affect downstream analyses. If we compute the rate with raw counts, then we're counting this meaningless noise. So as to avoid that, all cells are re-sampled to 50 transcripts.

== Cell-type prediction test

=== Compute (again, send part of this to appendix)

We found that using MetaReference for predicting cell-type is very prone to error (see appendix), so we switch to marker-based prediction. Each matrix goes through standard SpatialX pipeline (scVI then Louvain), then each Louvain cluster gets the major cell type whose atlas specificity best matches the cluster's own marker genes, weighted by fold change.

#figure(
  image("../imgs/tmp/type-anno-pipeline.png"),
  caption: "redraw later",
)

marker weight:

$ w_g = min(log_2 "FC"_(g, c), 3) $

normalized specificity ($pi$ is coverage):

$ z_(g, t) = (mu_(g, t) - overline(mu)_g) / max(sigma_g, 0.1), quad quad overline(mu)_g = 1 / K sum_(t') mu_(g, t'), quad quad sigma_g = op("sd")_(t') mu_(g, t') $

$ s_(g, t) = cases(
  max(0, z_(g, t)) & "if" pi_(g, t) >= 0.10,
  0 & "otherwise"
) $

scoring:

$ S(c, t) = (sum_(g in M_c) w_g thin s_(g, t)) / (sum_(g in M_c) w_g) $

margin:

$ m_c = (S_1 - S_2) / S_1 $

=== Limitations

Annotating cell types based on their cluster, while being the standard on SpatialX, have so many obvious limitations that I don't even need to state here. It might be good if you're using MetaReference and working on unknown cells, but here I have marker genes so idk.

=== Rationale

Getting to know the cell-type proportions and the marker genes is a good quick look for overall characteristics. It also exposes some limitations of sesame-peanuts, especially in the later shown CosMx dataset. We acknowledge these limitations and will issue improvements in the near future.

== False discoveries test

=== Select gene

Same as selecting markers for co-expression test, but with these filter:

#set par(justify: false)
#figure(
  table(
    columns: (1.5fr, 1fr),
    align: horizon+left,
    table.header(
      [*Condition*],
      [*Threshold*],
    ),

    [Silent in the macrophage lineage: macrophages, monocytes and dendritic cells],
    [coverage $<=$ 3% in each],

    [Clearly on in some other major type],
    [coverage $>=$ 30% in at least one],

    [Much higher there than in the lineage],
    [mean ≥ 10× the lineage's highest mean],

  ),
  caption: "condition for choosing macrophage negative markers"
)
#set par(justify: true)

The 3% silence cut is strict: some obvious non-macrophage genes miss it because atlas macrophages show them in a few percent of cells, probably from doublets, ambient RNA or engulfed material in the source studies. These genes are then simply not scored, neither as negatives nor as anything else. Examples on the Xenium lung panel:

#set par(justify: false)
#figure(
  table(
    columns: (1fr, 1fr, 1fr, 1fr, 1fr),
    align: horizon,
    [Gene],
    [Highest in],
    [Coverage there],
    [Cov. in macrophage lineage],
    [Mean ratio],

    [EPCAM],
    [ciliated cell],
    [75%],
    [4.2%],
    [18.7#sym.times],

    [KRT7],
    [club/secretory cell],
    [82%],
    [6.3%],
    [18.0#sym.times],

    [MALL],
    [alveolar type 2 cell],
    [58%],
    [3.2%],
    [18.8#sym.times],

    [MS4A1],
    [B cell],
    [87%],
    [5.2%],
    [27.5#sym.times],

    [CD3E],
    [T cell],
    [80%],
    [12.9%],
    [11.3#sym.times],
  ),
  caption: "weird exceptions in xenium lung, but raising the bar is too risky so i leave them as-is",
)
#set par(justify: true)


#set par(justify: false)
#figure(
  table(
    columns: (0.5fr, 1fr, 1fr, 1fr),
    align: horizon+left,
    table.header(
      [*Source type*],
      [*Xenium lung (90)*],
      [*CosMx lung (95)*],
      [*MERSCOPE lung (68)*],
    ),

    [airway basal cell],
    [CLCA2, COL17A1, EGFR, FHL2, GPC1, GPX2, TNC],
    [COL17A1, EGFR, FGFR3, FZD6, IGFBP3, IGFBP6, ITGA2, ITGB4, KRT14, KRT15, KRT17, KRT6A],
    [EGFR, FGFR3, LAMC2, TNC, TP63],

    [alveolar type 1 cell],
    [RTKN2],
    [COL12A1],
    [],

    [alveolar type 2 cell],
    [ARFGEF3, CAPN8, DMBT1, NTN4],
    [ADGRV1, DMBT1, EFNA1, WIF1],
    [LRP6, ROS1],

    [ciliated cell],
    [C20orf85, C6orf118, CCDC39, CCDC78, CFAP276, CFAP53, CLIC6, CYP4B1, FOXA1, FOXJ1, SCGB2A1, SNTN, SOX2, TSPAN19],
    [CCL15, DDR1, IGFBP5, IL20RA, PSCA, SAA2, SOX2, TNFRSF19],
    [MUC4, SOX2],

    [club/secretory cell],
    [CFB, CFTR, CXCL6, CYP2F1, EHF, ERBB2, KLK11, SERPINB3],
    [CX3CL1, CXCL6, ERBB2, ERBB3, FGFR2, LTF],
    [CX3CL1, ERBB2, ERBB3, FGFR2, LRP5],

    [mesothelial cell],
    [ALDH1A3, BAMBI, GPC3, MEDAG, MEST, OGN, PDPN, PRG4, UPK3B],
    [ADGRA3, COL8A1, EFNA5, OSMR, PTGIS, RARRES2, ROR1],
    [AMOTL2, PDPN, PLA2G2A, PLOD2, ROR1, SMOC2],

    [fibroblast],
    [C7, COL5A2, FBLN1, FBN1, LTBP2, PCOLCE, PDGFRA, SFRP2, SRPX, THBS2, THY1],
    [CDH11, COL16A1, COL1A1, COL1A2, COL3A1, COL5A1, COL5A2, COL6A3, CXCL12, DDR2, FGF2, LUM, MEG3, MXRA8, PDGFRA, SNAI2, THBS2],
    [CD248, COL1A1, COL5A1, COL6A3, CXCL12, FAP, FBLN1, FGF2, LOX, PDGFRA, SFRP2, SNAI2],

    [smooth muscle cell],
    [ACTG2, ADAMTS1, CNN1, DES, MYH11, MYLK, TBX3],
    [ACTG2, ANGPT1, BGN, COL14A1, COL27A1, FOXF1, MYH11],
    [ANGPT1, DES, ELN, IRS1, MYH11, TBX3],

    [pericyte],
    [HIGD1B, KCNK3, PDGFRB, PTN],
    [COL4A1, COL4A2, NOTCH3, PDGFRB, RGS5],
    [ADAMTS4, COL4A1, NDUFA4L2, PDGFRB],

    [endothelial cell],
    [ACKR1, ADGRL4, BTNL9, CD34, CLEC14A, MMRN2, SOX18, TMEM100, VWF],
    [ACKR1, ADGRL4, CD34, CDH5, CLEC14A, EFNB2, ESAM, IL33, LIFR, TEK, VWF],
    [CDH5, CLEC14A, MMRN2, PREX2, TEK, VWF],

    [lymphatic endothelial cell],
    [ERG, MMRN1, PROX1, RAMP2, TM4SF18],
    [CCL21, EPHB4, ITGA9, KDR, RAMP2, TIE1, TSHZ2],
    [CLDN5, EPHB4, FLT4, KDR, MMRN1, PROX1, TGFBR3],

    [B cell],
    [CD19, TNFRSF13B],
    [CD19, CXCR5, TNFRSF13B, VPREB3],
    [BLK, CD19, CXCR5, TNFRSF13B, TNFRSF13C],

    [plasma cell],
    [TNFRSF17],
    [TNFRSF17],
    [FCRL5, POU2AF1, TNFRSF17],

    [T cell],
    [],
    [],
    [TRAT1],

    [NK cell],
    [FGFBP2, KLRC1],
    [TBX21],
    [FGFBP2, KLRC1, TBX21],

    [mast cell],
    [CPA3, CTSG, GATA2, IL1RL1, LIF, MS4A2],
    [CPA3, CTSG, IL1RL1, LIF],
    [CTSG],
  ),
  caption: "chosen macrophage negatives",
)
#set par(justify: true)

#pagebreak()

