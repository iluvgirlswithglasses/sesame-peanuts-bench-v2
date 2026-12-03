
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

== Cell-type prediction process <app-celltype>

The following cell-type prediction process can be done by asking Sonya to do it on SpatialX. We only document it here for reproducibility.

*Reference types.* All the atlas's cells of the organ---tumour and healthy---are grouped into fine types. Each cell takes the first type in the list below whose Cell Ontology terms (with their descendants) match it:
- *Lung (21):* neoplastic cell, alveolar type 1 cell, alveolar type 2 cell, ciliated cell, airway basal cell, club/secretory cell, mesothelial cell;
- *Breast (19):* neoplastic cell, luminal hormone-sensing cell, luminal secretory cell, basal/myoepithelial cell, adipocyte;
- *both:* mast cell, plasma cell, B cell, NK cell, T cell, neutrophil, dendritic cell, monocyte, macrophage, lymphatic endothelial cell, endothelial cell, pericyte, smooth muscle cell, fibroblast.
For each type $t$ and panel gene $g$, the atlas gives the mean log-normalised expression $mu_(g, t)$ (normalised to 10,000) and the coverage $pi_(g, t)$.

*Specificity.* Among the $K$ types, how much higher a type's mean is than the others':
$ z_(g, t) = (mu_(g, t) - overline(mu)_g) / max(sigma_g, 0.1), quad quad overline(mu)_g = 1 / K sum_(t') mu_(g, t'), quad quad sigma_g = op("sd")_(t') mu_(g, t') $
$ s_(g, t) = cases(
  max(0, z_(g, t)) & "if" pi_(g, t) >= 0.10,
  0 & "otherwise"
) $

*Cluster markers.* Each matrix is clustered with SpatialX's default pipeline: scVI then Louvain clustering (resolution 1). The markers $M_c$ of a cluster $c$ come from SpatialX's marker-gene analysis: a t-test on log-normalised expression, against all other cells, on genes with $>=10%$ coverage. We keep the genes with FDR $< 0.05$ and $log_2 "FC" > 0.5$, at most the top 30, each weighted by
$ w_g = min(log_2 "FC"_(g, c), 3). $

*Score and label.* The score of type $t$ for cluster $c$ is the weighted mean specificity of the cluster's markers:
$ S(c, t) = (sum_(g in M_c) w_g thin s_(g, t)) / (sum_(g in M_c) w_g) $

The cluster takes the best type, unless its score is below 0.5 or fewer than 3 of its markers have $s_(g, t) >= 1$: then it is Unassigned. The confidence comes from the margin to the second-best type,
$ m_c = (S_1 - S_2) / S_1 $

*Why not MetaReference.* The blog annotated cells with MetaReference, but we found it unreliable on many datasets. On the MERSCOPE dataset, for example, it labels 142,130 cells---almost half of them---as T cells, across most of the UMAP (@fig-metaref a). Yet the T-cell markers CD3D, CD3E, CD3G and TRAC are co-expressed in only one small cluster (@fig-metaref b). The labels come from cluster markers that do not fit them (@fig-metaref c). We suspect its reference studies are too few, or too impure, to give reliable markers for every cell type.

#figure(
  grid(
    columns: (1fr, 1fr),
    align: center + horizon,
    column-gutter: 6pt,
    row-gutter: 4pt,
    image("../imgs/meta-reference/umap.png"),
    image("../imgs/meta-reference/co-expr.png"),
    txt_smol[(a) MetaReference's cell types],
    txt_smol[(b) co-expression of CD3D, CD3E, CD3G, TRAC],
    grid.cell(colspan: 2, image("../imgs/meta-reference/markers.png")),
    grid.cell(colspan: 2, txt_smol[(c) MetaReference's prediction for Louvain cluster 15, and the cluster's markers]),
  ),
  caption: [MetaReference on the MERSCOPE dataset. T cells are predicted far beyond the cluster that expresses T-cell markers (a, b), because clusters are labelled from markers that do not belong to the predicted type (c).],
) <fig-metaref>

== Macrophage negatives <app-macrophage-negatives>

@tab-macrophage-negatives lists each panel's negatives for the DE test (@sec-de), grouped by the atlas type that expresses each gene most. @tab-negative-misses lists clearly non-macrophage genes that miss the 3% cut. We leave them unscored rather than loosen the cut, which could admit genes that macrophages do express.

#{
  show table.cell: set text(size: 8pt)
  [#figure(
    table(
      columns: (0.6fr, 1fr, 1.2fr, 1fr),
      inset: 4pt,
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
    caption: [Macrophage negatives per panel, by the atlas type that expresses them most.],
  ) <tab-macrophage-negatives>]
  [#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, left, right, right, right),
    table.header([*Gene*], [*Highest in*], [*Coverage there*], [*Coverage in macrophage lineage*], [*Mean ratio*]),
    [EPCAM], [ciliated cell], [75%], [4.2%], [18.7#sym.times],
    [KRT7], [club/secretory cell], [82%], [6.3%], [18.0#sym.times],
    [MALL], [alveolar type 2 cell], [58%], [3.2%], [18.8#sym.times],
    [MS4A1], [B cell], [87%], [5.2%], [27.5#sym.times],
    [CD3E], [T cell], [80%], [12.9%], [11.3#sym.times],
  ),
  caption: [Clearly non-macrophage genes on the Xenium Lung panel that miss the 3% cut, and so are not scored.],
) <tab-negative-misses>]
}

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

#pagebreak()

