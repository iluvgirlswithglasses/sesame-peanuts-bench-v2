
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

A common question in tumour immunology is how macrophages change next to a tumour. Proseg @proseg2025 uses it as a test: split the macrophages into those near a tumour cell and those far from one, then run differential expression (DE) between the two groups with DESeq2 @deseq2. We run the same test, but score its calls with the atlas, so that it scales beyond Proseg's single dataset (Xenium Lung):
- *Negatives: fewer calls is better.* If the DE call a gene which macrophages do not make, then the call is wrong. It means the transcripts leaked in from the macrophage's neighbours.
- *Positives: more calls is better.* Genes that macrophages up-regulate near a tumour. We know only three, which are also used by Proseg: MARCO, PPARG and MCEMP1. They are scored on Xenium Lung only.

*Setup.*
- *Negatives.* A gene is negative when its coverage is $<=3%$ in each type of the macrophage lineage (macrophages, monocytes, dendritic cells), $>=30%$ in some other type, and its mean there is $>=10 times$ the lineage's highest mean (full list in @tab-macrophage-negatives). The 3% cut is strict, so some clearly non-macrophage genes, such as EPCAM and CD3E, go unscored (@tab-negative-misses).
- *Near and far.* A macrophage is near if it is $<=15 mu$m from a tumour cell, and far if it is $>=30 mu$m from all of them, measured centre to centre.
- *DE.* The counts of near and far macrophages are summed per tile, and DESeq2 tests near against far with the design `~tile + condition`. A gene is called when its adjusted p-value is below 0.05 under DESeq2's thresholded Wald test for $|log_2 "FC"| > 1$ (after TREAT @mccarthy2009).

#pagebreak()

