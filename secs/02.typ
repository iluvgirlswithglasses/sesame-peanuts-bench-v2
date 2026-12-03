
#import "../components.typ": *

= Benchmark design

== Overview <sec-tests-design>

Our tests have two levels:
+ *Gene expression*, the main test: checks whether each cell in the produced matrix expresses genes the way a real cell would. This check catches the errors introduced by transcript misassignment, because assigning a neighbour's transcripts to a cell creates gene combinations no real cell has (e.g. a T-cell marker alongside an epithelial one), while over-aggressive denoising strips out genes that normally appear together. The Talk2Data atlas tells us which combinations are real.
+ *Downstream analyses*, which show what that expression gains (or costs) in practice. Whether those gains matter depends on our user's own experience with it, so here we give examples rather than a verdict. We demonstrate cell-type prediction and differential expression, each done with and without sesame-peanuts.

Furthermore, @sec-old-tests maps each of the blog's tests to its replacement here and explains why.

== The reference: Talk2Data atlas <sec-atlas>

Talk2Data single-cell atlas contains about 299 million cells from published single-cell studies. For each gene and cell type, the atlas provides the share of the type's cells that have the gene (a.k.a. coverage), and its mean expression. With this, we can query which genes mark a type and which genes a type does not express (details in @app-atlas), and design the tests around it.

The atlas is a fair judge for two reasons:
+ It is completely independent of our test subjects and data,
+ and its cells were dissociated before sequencing, so their transcripts cannot have leaked in from a neighbouring cell through segmentation.

Nevertheless, it is still a reference, not groundtruth. It comes from other samples and technologies, and dissociated cells carry some ambient RNA and doublets. The tests are built to tolerate this.

== Main test: gene expression <sec-coexpr>

A good matrix gives each cell all of its own transcripts and none of its neighbours'. Both halves of that can be checked with pairs of genes.

$
"rate"("pair") = ("number of cells with both genes") / ("number of cells with either gene")
$

There are two kinds of pairs:
- *Exclusive pairs: lower is better.* Two genes that are never expressed together in one real cell, e.g. EPCAM (epithelial cells) and CD3E (T cells). A cell that has both has taken transcripts from a neighbour. The mean rate over these pairs is the mutually exclusive co-expression rate of #text(fill: rgb("#0000FF"), cite(<hartman2024>, form: "prose")).
- *Same-type pairs: higher is better.* Two markers of the same cell type, e.g. CD3D and CD3E, which real cells of that type usually have together. A cell that misses one of them has lost its own transcripts.

A method should simultaneously lower the exclusive rate and raise the same-type rate. The pairs are chosen from Talk2Data atlas, and the selection process is detailed in @app-coexpr.

However, both rates also depend on depth, because the more transcripts a cell has, the more likely it is to contain both genes of a pair by chance. Scoring raw counts would therefore be unfair to methods that assign more transcripts, because a single stray transcript in a cell of hundreds barely shifts its expression profile and does no harm to downstream analyses, yet the exclusive rate penalises it in full. To remove this effect, we downsample each cell in both matrices (original and sesame-peanuts) to the smaller of its two transcript counts, so that both versions of the cell have the same depth.

The following muted text states the history behind this test. It is not imperative to the overall narration, so it can be skipped.

#txt_mute[
  *Why must we propose this test?* We wanted a metric that checks two things about an expression matrix: that no cell takes its neighbours' transcripts (leakage, which lowers precision), and that no cell loses its own (stripping, which lowers recall). Most existing benchmarks only look at the first, and even there, the way they measure it has some limitations.

  *Leakage.* To spot leakage, we need to know which genes a cell shouldn't have. Popular benchmarks like SegBench @segbench2026 and BIDCell @bidcell2024 get this from cell types predicted on each method's own output, which is a bit circular because a matrix that sharpens its own clusters looks cleaner by construction. Proseg @proseg2025 instead calls a gene pair "spurious" when its co-expression jumps at least 1.5-fold from nuclear segmentation to a loose nuclear expansion, and a macrophage DE call "spurious" when tumour cells express more of that gene. The limitation is that real biology can produce both patterns too (a gene sitting in the cytoplasm, or macrophages near a tumour genuinely up-regulating it), so throwing away real expression can get rewarded.

  *Stripping.* This one is mostly measured indirectly, through the share of transcripts that get assigned. But a high share doesn't tell whether the right transcripts stayed in each cell.

  *Our proposal.* The exclusive-pair rate is Hartman's MECR @hartman2024. What we change is where the pairs come from: an atlas that is independent from the methods and the test data. It still catches the same thing the others do (a high exclusive rate means high spurious co-expression in Proseg, and low purity in SegBench), but it also scores stripping through the same-type pairs. And it needs no clustering or cell typing, so a bad score can't be blamed on annotation. On a UMAP, a high exclusive rate shows up as markers spread across clusters of other types (@app-umap).

  *Our limitation.* The test is only as good as the atlas. If the atlas misses a cell type, mislabels a marker, or never saw a cell state that's in our tissue, that pair gets scored wrong for every method.
]

== Example downstream test: cell type prediction <sec-celltype>

The first example downstream task is cell-type prediction. As per SpatialX standard, each matrix is firstly clustered, and every cluster is labelled with a cell type based on their marker genes. The detailed process is documented in @app-celltype.

To judge the reliability of cell type prediction result on each matrix, we can use dot plot. For each matrix, we make a dot plot that has one row per predicted cell type, and the columns show a fixed set of 3 most specific genes per type (taken from the atlas). A reliable prediction lights up on its own specific genes, and wrong one lights up elsewhere; consequently the epithelial genes under "macrophage cell" would stand out at a glance.

*Caveat.* Following SpatialX standard means each cell gets labelled after their unsupervised Louvain cluster, which is made after scVI embedding. This add two layers of uncertainty. However, so as to match our users' experience, the example will still go with this.

== Example downstream test: differential expression <sec-de>

/*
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

Also, if there's a stray transcript of a spurious gene get lost in a cell with 100+ transcripts, it will just be noise and won't affect downstream analyses. If we compute the rate with raw counts, then we're counting this meaningless noise. So as to avoid that, all cells are re-sampled to 50 transcripts, following Proseg @proseg2025.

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

The 3% silence cut is strict: some obvious non-macrophage genes miss it because atlas macrophages show them in a few percent of cells, probably from doublets, ambient RNA or engulfed material in the source studies. These genes are then simply not scored, neither as negatives nor as anything else. Examples on the Xenium lung panel:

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
*/

#pagebreak()

